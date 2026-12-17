class_name MailChase
extends Camera3D
## Offset enough to expose the road but preserve aim above the canopy.
## The reticle uses this camera's projection for any aspect ratio.

var _pan := Vector2(-.64, .0)
var _push: float
var _glance := Vector2.ZERO


func _ready() -> void:
	current = true
	far = 1298.
	near = .117


func frame(f: MailFlight, hero: MailCraft, calm: bool) -> void:
	_pan = _pan.lerp(f.bank, .162)
	_push = lerpf(_push, f.roll.strength(), .217)
	var hit := f.hurt / 30. if PlayerSettings.shared().hit_reaction else .0
	var shake := hit * hit * sin(f.hurt * 1.67)
	var wobble := .011 * sin(f.tick * .022)
	var pitch := -.057 + _pan.y * .064 - clampf(f.p.y * .002, -.02, .04)
	var yaw := -_pan.x * .111 + clampf(f.p.x * .003, -.097, .097)
	_glance = _glance.lerp(_close_pass(f), .153)
	yaw -= _glance.x
	pitch += _glance.y
	var roll := _pan.x * .097 + shake * .047 + wobble
	var lateral := -1.183 + _pan.x * 2.154
	var y := 2.763 + _pan.y * .286 + .918 * _push
	var z := 10.773 + 2.912 * _push + shake * .314
	var salute := _salute(f)
	roll += salute * .063
	pitch -= salute * .024
	z += absf(_glance.x) * 8.67 + salute * .731
	fov = 56. + _push * 6.4 + absf(_glance.x) * 28.7
	if calm:
		fov = 58.
		lateral = -1.04
		y = 2.995
		z = 10.281
		pitch = -.053
		yaw = 0.
		roll = 0.
	rotation = Vector3(pitch, yaw, roll)
	position = f.p + basis * Vector3(lateral, y, z)
	hero.pose(f, calm)


func _close_pass(f: MailFlight) -> Vector2:
	if not f.captain or f.captain.down:
		return Vector2.ZERO
	var d := f.captain.p - f.p
	var at := 1. - smoothstep(9., 34., absf(d.z))
	if not f.captain.pass_by:
		return Vector2.ZERO
	return Vector2(clampf(d.x * .017, -.151, .151), .031) * at


func _salute(f: MailFlight) -> float:
	if not f.cleared() or not PlayerSettings.shared().hit_reaction:
		return .0
	var age := float(f.captain.down)
	return sin(age * .353) * exp(-age * .088)
