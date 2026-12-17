class_name RelayCurrent02
extends MeshInstance3D
## The actual tag resolves immediately. A two-tick travelling bolt meets the
## carrier just before its parts break apart. Misses have no contact bloom.

const CONTACT := 2
const LIFT := Color(.15, 1., .303)
const RUPTURE := Color(1., .148, .006)
const TETHER := Color(.073, 1., .642)

var _brush := RelayWake02.new()
var _calm: bool
var _width: float
var _tone: Color
var _heat: Color


func _ready() -> void:
	mesh = _brush.mesh
	var mat := ShaderMaterial.new()
	mat.shader = preload("pulse.gdshader")
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func update(d: RelayRun02, cam: Camera3D, muzzle: Vector3, calm: bool) -> void:
	var age := RelayRun02.PULSE - d.cooldown
	visible = (d.pulses + d.opened > 0 and age < 12) or d.link.drawing
	if not visible:
		return
	_calm = calm
	_brush.begin(cam)
	if d.link.drawing and age >= 6:
		_link(d, muzzle)
	else:
		_cast(d, muzzle, age)
	visible = _brush.finish()


func _cast(d: RelayRun02, start: Vector3, age: int) -> void:
	var powered := d.rewind.amplified or d.moved
	_width = (1.34 if powered else 1.) * (.72 if _calm else 1.)
	_tone = RelayWake02.GOLD if powered else RelayWake02.ICE
	_heat = RelayWake02.AMBER if powered else RelayWake02.SKY
	if d.moved:
		_tone = LIFT
	elif d.struck and d.struck.kind == &"boost":
		_tone = TETHER
	var goal := d.beam_end
	if d.struck:
		goal += d.struck.impact.relative
		goal += goal.direction_to(d.eye) * .649
	if _brush.depth(goal) < .117:
		return
	var tagged := d.struck != null or d.moved
	var end := _brush.path(start, goal, transit(age))
	_trail(start, end, age, tagged)
	if age < CONTACT:
		_bolt(end, .047, age)
	if age < 7:
		_release(start, age / 7., powered)
	if tagged and age >= CONTACT:
		_contact(d, goal, (age - CONTACT) * .1)


static func in_flight(d: RelayRun02) -> bool:
	return d.struck != null and RelayRun02.PULSE - d.cooldown < CONTACT and d.outcome == &""


static func transit(age: int) -> float:
	return clampf(.286 + .714 * age / CONTACT, .0, 1.)


func _trail(a: Vector3, b: Vector3, age: int, tagged: bool) -> void:
	var t := age / (10. if tagged else 8.)
	if t >= 1.:
		return
	var thick := Vector2(.018, .013) * _width * (1. - t * .893)
	var end := _brush.path(a, b, 1. - .18 * smoothstep(.74, 1., t))
	var start := a
	_brush.streak(start, end, thick * 2.39, Color(_tone, .23))
	_brush.streak(start, end, thick * 1.35, RelayWake02.DARK)
	_brush.streak(start, end, thick * 1.15, _heat)
	_brush.streak(start, end, thick * .908, _tone)
	_brush.streak(start, end, thick * .51, RelayWake02.WHITE)
	if not _calm:
		_braid(start, end, thick.x, age)


func _braid(a: Vector3, b: Vector3, r: float, age: int) -> void:
	var normal := (b - a).cross(_brush.eye - a).normalized()
	for side: float in [-1., 1.]:
		var last := a
		for i: int in 17:
			var u := (i + 1) / 17.
			var p := _brush.path(a, b, u)
			var theta := u * 15.3 + age * .72
			var wave := sin(theta) + sin(theta * 2.731) * .28
			p += normal * side * wave * r * 3.1 * _brush.depth(p) * sin(PI * u)
			var size := Vector2(.26, .136) * r
			_brush.streak(last, p, size * 1.28, RelayWake02.DARK)
			_brush.streak(last, p, size, RelayWake02.WHITE if i % 3 else _tone)
			last = p


func _bolt(p: Vector3, r: float, age: int) -> void:
	var radius := r * _width
	_brush.star(p, radius * 2.6, radius * .46, _heat, .32 + age * .41)
	_brush.star(p, radius * 2.21, radius * .26, RelayWake02.WHITE, .32 + age * .41)
	_brush.bead(p, radius, _tone)


func _release(p: Vector3, t: float, powered: bool) -> void:
	var size := (.051 + .068 * t) * _width
	var force := .011 * (1. - t) * _width
	_brush.ring(p, size, force * 1.39, RelayWake02.DARK, .17 + t * .91)
	_brush.ring(p, size, force, _tone, .17 + t * .91)
	if not _calm:
		_brush.spray(p, t, .131 * _width, 11, _tone)
	if powered:
		_brush.ring(p, size * 1.34, force, RelayWake02.GOLD, .56 - t)
	if t < .441:
		_brush.star(p, size * 1.53, force * 1.63, RelayWake02.WHITE, -.098)


func _contact(d: RelayRun02, p: Vector3, t: float) -> void:
	var split := d.struck != null and d.struck.layers == 0
	var color := LIFT if d.moved else (RelayWake02.AMBER if split else RelayWake02.ICE)
	if d.struck and d.struck.kind == &"boost":
		color = TETHER
	var force := (1. - t) * _width
	var radius := (.034 + .079 * t) * _width
	var arc := .16 + t
	_brush.ring(p, radius, .012 * force, RelayWake02.DARK, arc)
	_brush.ring(p, radius, .008 * force, color, arc)
	if t < .37:
		var outer := RUPTURE if split else _heat
		_brush.star(p, .123 * force, .022 * force, outer, .21)
		_brush.star(p, .111 * force, .012 * force, RelayWake02.WHITE, .21)
		_brush.bead(p, .028 * force, color)
	if not _calm:
		_brush.spray(p, t, .179 * _width, 19 if split else 11, color)


func _link(d: RelayRun02, muzzle: Vector3) -> void:
	var end := d.link.core
	if _brush.depth(end) < .117:
		return
	_tone = TETHER
	_heat = RelayWake02.SKY
	_width = .472 if _calm else .691
	_trail(muzzle, end, d.tick % 3, true)
	for i: int in 3:
		var u := 1. - fposmod(d.tick / 21. + i / 3., 1.)
		var p := _brush.path(muzzle, end, u)
		_brush.ring(p, .041, .004, TETHER, u * 2.)
