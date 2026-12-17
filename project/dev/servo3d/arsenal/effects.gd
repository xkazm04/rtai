class_name ServoEffects3D
extends RefCounted
## Camera-facing bolts and world-space swept steel share the duel's single
## transparent surface. A tracer terminates on a socket at the impact tick.
const HOT := Color(3.1, .69, .048)
const LIGHT := Color(3.18, 2.77, 1.71)
const COOL := Color(.048, 2.3, 1.96)
var _fx: DuelFx3D
var _blade := preload("res://dev/servo3d/arsenal/streak.gd").new()
var _spark := preload("res://dev/servo3d/arsenal/contact.gd").new()
var _round := preload("res://dev/servo3d/arsenal/discharge.gd").new()
var _release: int = -800
var _hit: bool
var _bridge: bool
var _finish: int
var _from: Vector3
var _to: Vector3
var _color: Color
var _rebound: bool
var _brass := preload("res://dev/servo3d/arsenal/brass.gd").new()
var _gear: ServoArm3D


func paint(d: DuelState3D, w: DuelWorker3D, rig: DuelRig3D, brush: DuelFx3D) -> void:
	_fx = brush
	if _gear != d.gear:
		_gear = d.gear
		_brass.reset()
		_blade.reset()
		_release = -800
	var gear: ServoArm3D = d.gear
	if not d.ended() and not d.broken:
		_shields(d, rig)
	var blade: bool = gear.id == &"sword"
	if blade:
		_blade.draw(d, w.grip, brush)
	if &"fire" in d.cues or &"slash" in d.cues or &"spray" in d.cues:
		_fire(d, w.grip, rig)
		if &"spray" in d.cues:
			w.support(w.grip.frame.to_global(ServoHardware3D.SIDE_GRIP))
	_finish = _finish + 1 if d.ended() else 0
	var age: int = d.tick - _release + maxi(0, _finish - 1)
	if _hit:
		_spark.show(brush, age)
		if _bridge and age <= 3:
			brush.bolt(_from, _to, d.tick)
	if not blade:
		_round.draw(brush, w.grip, age)
	_brass.animate(d.tick + _finish)


func _fire(d: DuelState3D, g: ServoGrip3D, rig: DuelRig3D) -> void:
	var blade: bool = _gear.id == &"sword"
	_release = d.tick
	_from = g.edge if blade else g.muzzle
	_rebound = &"clang" in d.cues
	_bridge = false
	_color = (
		COOL
		if blade or _gear.precise
		else (HOT if _gear.id == &"machine_gun" else Color(.264, .802, 2.4))
	)
	_to = rig.eye()
	if blade:
		_to = _cut(d, g, rig)
		g.impact = _to
	elif _gear.id == &"machine_gun":
		var offset := Vector3(.32 * sin(d.tick * .31), -.26 + .29 * sin(d.tick * .47), -.051)
		_to = rig.body.to_global(rig.eye_offset + offset)
	_hit = &"hit" in d.cues or _rebound
	if _hit and not blade:
		var reach := g.root.distance_to(_from) + .162
		if _rebound:
			_to = _block(rig, d, g, reach)
		elif g.root.distance_to(_to) < reach:
			_to = _shoulder(rig.body, g.root)
	if _hit:
		_spark.light(d, _to, HOT if _rebound else _color)
		_fx.shower(_to, HOT if _rebound else _color, 17 if blade else 9)
		_fx.shower(_to, LIGHT, 21 if &"pierce" in d.cues else 5)
	elif not blade:
		_to = _from + g.frame.global_basis.z * _gear.spec.reach
	else:
		_release = -800
		return
	if not blade:
		_round.release(d, g, _to, _color)
		_brass.eject(d, g)


## At the edge of melee range Servo can recoil beyond the steel on the hit
## frame. Let the charged tip arc to the same contact used by a Ghost punch.
func _cut(d: DuelState3D, g: ServoGrip3D, rig: DuelRig3D) -> Vector3:
	var steel := _spark.strike(d, g, rig)
	if _rebound or d.distance() <= 3.03:
		return steel
	var plate := rig.conductor(g.edge)
	var gap := g.edge.distance_squared_to(plate)
	_bridge = gap > .046 and gap < 3.4
	return plate if _bridge else steel


## A jumping player can pass the face before the shot. Pick a shoulder
## plate still ahead of the muzzle.
func _shoulder(body: MeshInstance3D, hand: Vector3) -> Vector3:
	var side := -1. if body.to_local(hand).x > 0 else 1.
	var front := body.to_global(Vector3(side * 1.067, .453, .595))
	if hand.distance_squared_to(front) > 2.45:
		return front
	return body.to_global(Vector3(side * 1.15, .55, .082))


func _block(rig: DuelRig3D, d: DuelState3D, g: ServoGrip3D, reach: float) -> Vector3:
	var drum := rig.rotors[0]
	var low := d.move.id == &"shear"
	if low:
		drum = rig.rotors[1]
	elif d.move.id != &"mailshot":
		var other := rig.rotors[1]
		if (
			other.global_position.distance_squared_to(_from)
			< drum.global_position.distance_squared_to(_from)
		):
			drum = other
	var axle: Vector3 = drum.global_basis.y
	var to_hand: Vector3 = _from - drum.global_position
	var offset: Vector3 = to_hand.slide(axle)
	offset = offset.limit_length(.33 if low else .82)
	var center := drum.global_position + axle * signf(to_hand.dot(axle)) * .271
	var point := drum.global_position + offset + axle * signf(to_hand.dot(axle)) * .271
	if g.root.distance_to(point) >= reach:
		return point
	# A raised rotor can pass inside the bore during an evasive jump.
	var far := (center - g.root).slide(axle).normalized()
	return center + far * 1.013


func _shields(d: DuelState3D, rig: DuelRig3D) -> void:
	if not ServoReply3D.active(d):
		return
	if not ServoReply3D.closed(d) and d.move.id != &"shear":
		return
	if d.left < -DuelPattern3D.CLOSE:
		return
	var count: int = 1 if d.move.id == &"mailshot" else 2
	var charging: bool = ServoReply3D.closed(d)
	var color := Color(3., 1.61, .12) if charging else Color(2.93, .15, .043)
	if d.move.id == &"shear":
		color = Color(2.9, .27, .12)
	for side: int in count:
		var drum: MeshInstance3D = rig.rotors[side]
		var last := drum.to_global(Vector3(0, .27, 1.169))
		for i: int in range(1, 33):
			var a: float = i * TAU / 32.
			var next := drum.to_global(Vector3(sin(a) * 1.169, .27, cos(a) * 1.169))
			if i % 8 < 7:
				_fx.beam(last, next, .043, color)
			last = next
