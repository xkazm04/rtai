extends RefCounted
## A short cel impact, drawn in the existing transparent pass. Its origin
## remains at the struck surface as the camera moves during hit-stop.
const WHITE := Color(3.21, 2.77, 1.96)
const CHIPS := Color(3.27, .383, .059)
var _fx: DuelFx3D
var _center: Vector3
var _span: float
var _point: Vector3
var _tone: Color
var _tilt: float
var _clash: bool
var _rim_hit: Vector3
var _tangent: Vector3


func strike(d: DuelState3D, g: ServoGrip3D, rig: DuelRig3D) -> Vector3:
	var root := g.root.lerp(g.edge, .154)
	var guard := &"clang" in d.cues
	_clash = d.move.id == &"shear" and (guard or &"pierce" in d.cues)
	if _clash:
		_grind(g.root, rig.rotors[1])
	var hit := _enter(root, g.edge, rig.body)
	if guard:
		hit = g.edge
		for plate: MeshInstance3D in rig.rotors:
			var p := _enter(root, g.edge, plate)
			if p.distance_squared_to(root) < hit.distance_squared_to(root):
				hit = p
	return hit


## A rising cut meets the underside of the top disc. Spray hot swarf out
## across the lip so the recoil is legible above the opaque spinning plate.
func _grind(hand: Vector3, plate: MeshInstance3D) -> void:
	var axis := plate.global_basis.y
	var towards := (hand - plate.global_position).slide(axis).normalized()
	_rim_hit = plate.global_position + towards * 1.142 + axis * .218
	_tangent = axis.cross(towards)


func _enter(p: Vector3, q: Vector3, part: MeshInstance3D) -> Vector3:
	var crossing: Variant = part.get_aabb().intersects_segment(part.to_local(p), part.to_local(q))
	if crossing == null:
		return q
	var local: Vector3 = crossing
	return part.to_global(local)


func light(d: DuelState3D, point: Vector3, color: Color) -> void:
	_clash = _clash and d.gear.id == &"sword"
	_point = _rim_hit if _clash else point
	_tone = color
	_span = .37 if d.gear.id == &"machine_gun" else .589
	if d.gear.id == &"sword":
		_span = 1.09 if d.combo == 3 else .778
	if &"pierce" in d.cues:
		_span *= 1.24
	_tilt = fmod(d.tick * 1.72, TAU)


func show(brush: DuelFx3D, age: int) -> void:
	if age < 0 or age > 7:
		return
	_fx = brush
	var camera := brush.get_viewport().get_camera_3d()
	if not camera:
		return
	var plane: Basis = camera.global_basis
	_center = _point + plane.z * .117
	if _clash:
		_swarf(plane, age)
	var life := 1. - smoothstep(1., 8., age)
	var extent := _span * (.88 + .12 * age)
	for i: int in 13:
		var angle := _tilt + i * 2.39
		var axis: Vector3 = plane.x * cos(angle) + plane.y * sin(angle)
		var side: Vector3 = plane.z.cross(axis)
		var r := extent * (.69 + .38 * cos(i * 4.32))
		if i < 4 and life > .18:
			_rim(axis, side, r, life)
		var start := _center + axis * r * (1. - life)
		var spread := side * _span * life * (.18 if i % 3 == 0 else .094)
		var end := _center + axis * r
		var hue: Color = _tone if i % 3 else CHIPS
		_fx.wedge(start - spread, start + spread, end, Color(hue, life), Color(hue, .16 * life))
		spread *= .45
		_fx.wedge(start - spread, start + spread, end, Color(WHITE, life), Color(WHITE, .33 * life))


func _swarf(plane: Basis, age: int) -> void:
	var gain := 1. - smoothstep(0., 7., age)
	for i: int in 8:
		var noise := sin(_tilt + i * 2.37)
		var heading := _tangent + plane.y * (.198 + .567 * noise)
		var point := _rim_hit + heading * (.51 + .309 * age + .38 * cos(i * 3.78))
		var tail := point - heading * gain * .577
		var width := plane.y * gain * (.027 + .016 * noise)
		_fx.wedge(point - width, point + width, tail, Color(WHITE, gain), Color(CHIPS, 0.))
		_fx.beam(tail, point, .011 * gain, Color(CHIPS, gain))


func _rim(axis: Vector3, side: Vector3, r: float, gain: float) -> void:
	var span := side * _span * .48 * gain
	_fx.wedge(
		_center - span,
		_center + span,
		_center + axis * r,
		Color(_tone, .37 * gain),
		Color(_tone, 0)
	)
	_fx.wedge(
		_center - span * .6,
		_center + span * .6,
		_center - axis * r * .55,
		Color(WHITE, .75 * gain),
		Color(_tone, 0)
	)
