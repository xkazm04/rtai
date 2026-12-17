class_name MailChase
extends Camera3D
## Offset enough to expose the road but preserve aim above the canopy.
## The reticle uses this camera's projection for any aspect ratio.

var _pan := Vector2(-.64, .0)
var _push: float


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
	var roll := _pan.x * .097 + shake * .047 + wobble
	var lateral := -1.183 + _pan.x * 2.154
	var y := 2.763 + _pan.y * .286 + .918 * _push
	var z := 10.773 + 2.912 * _push + shake * .314
	fov = 56. + _push * 6.4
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
