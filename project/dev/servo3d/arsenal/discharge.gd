extends RefCounted
## A hitscan round lights the complete path on the damage frame. The trailing
## plasma, pressure rings, muzzle flash and brass each decay on their own clock.
const CORE := Color(3.43, 2.77, 1.67)
const HEAT := Color(3.42, .421, .034)
const BLUE := Color(.061, .32, 1.73)
var _fx: DuelFx3D
var _start: Vector3
var _end: Vector3
var _axis: Vector3
var _normal: Vector3
var _across: Vector3
var _tone: Color
var _phase: float
var _heavy: bool
var _pierce: bool
var _clang: bool


func release(d: DuelState3D, g: ServoGrip3D, point: Vector3, tint: Color) -> void:
	_start = g.sight(point)
	_end = point
	_axis = _start.direction_to(_end)
	_across = _axis.cross(Vector3.UP).normalized()
	_normal = _across.cross(_axis)
	_phase = fmod(d.tick * 1.632, TAU)
	_heavy = d.gear.id == &"machine_gun"
	_pierce = &"pierce" in d.cues
	_clang = &"clang" in d.cues
	_tone = tint


func draw(brush: DuelFx3D, g: ServoGrip3D, age: int) -> void:
	if age < 0 or age > 9:
		return
	_fx = brush
	_flash(g, age)
	if _start.distance_squared_to(_end) < .204:
		return
	var duration := 4.6 if _heavy else 8.3
	var gain := 1. - smoothstep(.0, duration, age)
	if gain <= .002:
		return
	var radius: float = .026 if _heavy else (.068 if _pierce else .043)
	var base := _start.lerp(_end, smoothstep(-.35, duration + .44, age))
	var hue := HEAT if _heavy else BLUE
	brush.beam(base, _end, radius * 3.69, Color(hue, .203 * gain))
	brush.beam(base, _end, radius * 1.86, Color(_tone, .648 * gain))
	brush.beam(base, _end, radius * gain, Color(CORE, .98 * gain))
	_comet(base, age, gain, radius)
	if not _heavy:
		_waves(age, gain)
	if _clang:
		_skip(age, gain)


func _comet(base: Vector3, age: int, gain: float, radius: float) -> void:
	var u := smoothstep(-2., 4. if _heavy else 7., age)
	var head := base.lerp(_end, u)
	var broad := _normal * radius * 3.47 * gain
	_fx.wedge(head - broad, head + broad, base, Color(_tone, gain), Color(_tone, 0))
	_fx.wedge(head - broad, head + broad, _end, Color(CORE, gain), Color(_tone, .016 * gain))
	_fx.beam(head - _axis * .086, head + _axis * .043, radius * 1.76 * gain, CORE)


func _waves(age: int, gain: float) -> void:
	for ring: int in 2:
		var step := .126 + ring * .24 + age * .068
		var point := _start.lerp(_end, step)
		var r: float = (.314 + age * .047) * (1. if ring == 0 else .67)
		var last := point + _normal * r
		for i: int in range(1, 17):
			var dir := _normal * cos(i * TAU / 16.) + _across * sin(i * TAU / 16.)
			var next := point + dir * r
			var crest := pow(absf(sin(i * TAU / 16. + _phase + ring * .8)), 2.)
			var weight := .004 + .023 * crest
			if crest > .09:
				_fx.beam(last, next, weight * gain, Color(_tone, .612 * gain))
			last = next


func _skip(age: int, gain: float) -> void:
	var turn := (_across * signf(sin(_phase)) - _axis * .323 + _normal * .41).normalized()
	var tip := _end + turn * (1.12 + .46 * age)
	var spread := _normal * .075 * gain
	_fx.wedge(_end - spread, _end + spread, tip, Color(HEAT, gain), Color(CORE, .21 * gain))
	_fx.beam(_end, tip, .018 * gain, Color(CORE, gain))


func _flash(g: ServoGrip3D, age: int) -> void:
	if age >= 6:
		return
	var gain := 1. - smoothstep(0., 4.3 if _heavy else 5.7, age)
	var luminous: float = .59 if _heavy else (.83 if _pierce else .612)
	var size := luminous * gain * (.96 + .12 * sin(_phase))
	var axis := g.frame.global_basis.z
	var source := g.muzzle
	var base := source + axis * size * .321
	for i: int in 9:
		var angle := _phase + i * TAU / 9.
		var dir := _normal * sin(angle) + _across * cos(angle)
		var h := .413 + .272 * absf(sin(i * 3.16 + angle))
		var tip := base + (dir * h + axis * (.041 if i % 2 else .682)) * size
		var span := axis.cross(dir) * size * (.126 if i % 2 else .261)
		_fx.wedge(source - span, source + span, tip, Color(_tone, gain), Color(_tone, .52 * gain))
		_fx.wedge(
			base - span * .49, base + span * .49, tip, Color(CORE, gain), Color(_tone, .41 * gain)
		)
	var tip := source + axis * size * 1.47
	var wing := _normal * size * .231
	_fx.wedge(source - wing, source + wing, tip, Color(CORE, gain), Color(_tone, .23 * gain))
	_fx.beam(source, base, size * .18, Color(CORE, gain))
