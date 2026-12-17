class_name RelayCurrent02
extends MeshInstance3D
## The actual tag resolves immediately. A two-tick travelling bolt meets the
## carrier just before its parts break apart. Misses have no contact bloom.

const CONTACT := 2
const LIFT := Color(.15, 1., .303)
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
		# Keep the hit offset, but carry it along with the moving parcel.
		goal = d.struck.position + d.struck.impact.relative
		goal += goal.direction_to(d.eye) * .649
	if _brush.depth(goal) < .117:
		return
	var tagged := d.struck != null or d.moved
	var end := _brush.path(start, goal, transit(age))
	_trail(start, end, age, tagged)
	if age < CONTACT:
		_bolt(end, .026, age)
	if age < 7:
		_release(start, age / 7., powered)
	if tagged and age >= CONTACT:
		_contact(d, goal, (age - CONTACT) * .1)


static func in_flight(d: RelayRun02) -> bool:
	return d.struck != null and RelayRun02.PULSE - d.cooldown < CONTACT and d.outcome == &""


static func transit(age: int) -> float:
	return clampf(.286 + .714 * age / CONTACT, .0, 1.)


func _trail(a: Vector3, b: Vector3, age: int, tagged: bool) -> void:
	var t := age / (11.8 if tagged else 8.)
	if t >= 1.:
		return
	var thick := Vector2(.0162, .011) * _width * (1. - t * .879)
	var end := _brush.path(a, b, 1. - .18 * smoothstep(.74, 1., t))
	_brush.streak(a, end, thick * 4.02, Color(_tone, .433))
	_brush.streak(a, end, thick * 2.39, Color(_tone, .732))
	var normal := (end - a).cross(_brush.eye - a).normalized()
	var prev := a
	var fork := prev
	for i: int in 18:
		var u := (i + 1) / 18.
		var p := _brush.path(a, end, u)
		var arc := sin(u * PI) * minf(.023, thick.x * 2.8) * _brush.depth(p)
		var phase := i * 1.19 + age * .73
		if not _calm:
			p += normal * arc * (.333 * cos(phase) + .53 * sin(i * 3.78 - age * .48))
			var tip := p + normal * arc * sin(phase * .58) * 1.244
			if i % 8 < 6:
				_brush.streak(fork, tip, thick * .36, _tone)
				_brush.streak(fork, tip, thick * .174, RelayWake02.WHITE)
			fork = tip
		_brush.streak(prev, p, thick * 1.29, _tone)
		_brush.streak(prev, p, thick * .63, RelayWake02.WHITE)
		prev = p


func _bolt(p: Vector3, r: float, age: int) -> void:
	var radius := r * _width
	_brush.star(p, radius * 2.6, radius * .46, _heat, .32 + age * .41)
	_brush.star(p, radius * 2.21, radius * .26, RelayWake02.WHITE, .32 + age * .41)
	_brush.bead(p, radius, _tone)


func _release(p: Vector3, t: float, powered: bool) -> void:
	var size := (.035 + .047 * t) * _width
	var force := .007 * (1. - t) * _width
	_brush.ring(p, size, force * 1.39, RelayWake02.DARK, .17 + t * .91)
	_brush.ring(p, size, force, _tone, .17 + t * .91)
	if not _calm:
		_brush.spray(p, t, .084 * _width, 8, _tone)
	if powered:
		_brush.ring(p, size * 1.34, force, RelayWake02.GOLD, .56 - t)
	if t < .441:
		_brush.star(p, size * 1.53, force * 1.63, RelayWake02.WHITE, -.098)


func _contact(d: RelayRun02, p: Vector3, t: float) -> void:
	var split := d.struck != null and d.struck.layers == 0
	var color := LIFT if d.moved else _tone
	if d.struck and d.struck.kind == &"boost":
		color = TETHER
	var force := (1. - t) * _width
	var radius := (.034 + .079 * t) * _width
	var arc := .16 + t
	_brush.ring(p, radius, .012 * force, RelayWake02.DARK, arc)
	_brush.ring(p, radius, .008 * force, color, arc)
	if t < .37:
		var outer := _tone if split else _heat
		_brush.star(p, .087 * force, .016 * force, outer, .21)
		_brush.star(p, .072 * force, .013 * force, RelayWake02.WHITE, .21)
		_brush.bead(p, .028 * force, color)
	if not _calm:
		_brush.spray(p, t, .179 * _width, 14 if split else 9, color)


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
