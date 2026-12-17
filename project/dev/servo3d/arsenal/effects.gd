class_name ServoEffects3D
extends RefCounted
## Camera-facing bolts and world-space swept steel share the duel's single
## transparent surface. A tracer terminates on a socket at the impact tick.
const HOT := Color(3.1, .69, .048)
const LIGHT := Color(3.18, 2.77, 1.71)
const COOL := Color(.048, 2.3, 1.96)
var _fx: DuelFx3D
var _blade := preload("res://dev/servo3d/arsenal/streak.gd").new()
var _release: int = -800
var _from: Vector3
var _to: Vector3
var _aim: Vector3
var _color: Color
var _rebound: bool
var _states: Array[Casing] = []
var _gear: ServoArm3D


func paint(d: DuelState3D, w: DuelWorker3D, rig: DuelRig3D, brush: DuelFx3D) -> void:
	_fx = brush
	if _gear != d.gear:
		_gear = d.gear
		_states.clear()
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
	if d.ended():
		return
	var age: int = d.tick - _release
	if age >= 0 and age < 5:
		_trace(age, blade)
	_brass(d.tick)


func _fire(d: DuelState3D, g: ServoGrip3D, rig: DuelRig3D) -> void:
	var blade: bool = _gear.id == &"sword"
	_release = d.tick
	_from = g.edge if blade else g.muzzle
	_rebound = &"clang" in d.cues
	_color = COOL if blade or _gear.precise else HOT
	_to = rig.eye()
	if blade:
		_to = rig.conductor(g.edge).move_toward(g.root, .217)
	elif _gear.id == &"machine_gun":
		var offset := Vector3(.32 * sin(d.tick * .31), -.26 + .29 * sin(d.tick * .47), -.051)
		_to = rig.body.to_global(rig.eye_offset + offset)
	if _rebound:
		_to = _block(rig, d, blade)
	if &"hit" in d.cues or _rebound:
		_fx.shower(_to, HOT if _rebound else _color, 17 if blade else 9)
		_fx.shower(_to, LIGHT, 21 if &"pierce" in d.cues else 5)
	elif not blade:
		_to = _from + g.frame.global_basis.z * _gear.spec.reach
	else:
		_release = -800
		return
	if not blade:
		_from = g.sight(_to)
	_aim = _from.direction_to(_to)
	if not blade:
		_eject(d, g)


func _block(rig: DuelRig3D, d: DuelState3D, blade: bool) -> Vector3:
	var drum := rig.rotors[0]
	if d.move.id != &"mailshot":
		var other := rig.rotors[1]
		if (
			other.global_position.distance_squared_to(_from)
			< drum.global_position.distance_squared_to(_from)
		):
			drum = other
	var axle: Vector3 = drum.global_basis.y
	var to_hand: Vector3 = _from - drum.global_position
	var offset: Vector3 = to_hand.slide(axle)
	if blade:
		offset = offset.normalized() * 1.14
	else:
		offset = offset.limit_length(.82)
	return drum.global_position + offset + axle * signf(to_hand.dot(axle)) * .271


func _trace(age: int, blade: bool) -> void:
	var fade: float = 1. - age * .21
	var p: Vector3 = _from.lerp(_to, age * .125)
	var radius: float = .021 if _gear.id == &"machine_gun" else .042
	if not blade:
		_fx.beam(p, _to, radius * 3., Color(_color, .194 * fade))
		_fx.beam(p, _to, radius, Color(LIGHT, .92 * fade))
		var mouth: Vector3 = _from + _aim * .26
		_star(mouth, radius * 11. * fade)
		_fx.beam(_from, mouth + _aim * .24, .106 * fade, _color)
	if blade or _rebound:
		_star(_to, .31 * fade)
	if _rebound:
		var turn: Vector3 = _aim.rotated(Vector3.UP, 1.89)
		_fx.beam(_to, _to + turn * (1.4 + age * .3) + Vector3.UP * .43, .056 * fade, HOT)


func _star(point: Vector3, r: float) -> void:
	for i: int in 4:
		var t: float = .199 + i * .785
		var v: Vector3 = Vector3(sin(t), cos(t), .27) * r * (.653 if i % 2 else 1.)
		_fx.beam(point - v, point + v, r * .127, _color)
		_fx.beam(point - v * .82, point + v * .82, r * .041, LIGHT)


func _eject(d: DuelState3D, g: ServoGrip3D) -> void:
	var brass := Casing.new()
	brass.at = d.tick
	brass.start = g.frame.to_global(Vector3(-.14, .245, .023))
	var kick := Vector3(-.083 - .021 * cos(d.tick * .26), .072, -.033 + .042 * sin(d.tick * .42))
	brass.speed = g.frame.global_basis * kick
	_states.append(brass)


func _brass(tick: int) -> void:
	for i: int in range(_states.size() - 1, -1, -1):
		var brass: Casing = _states[i]
		var t: float = tick - brass.at
		var p: Vector3 = brass.start + brass.speed * t + Vector3.DOWN * .0045 * t * t
		if p.y < .03 or t > 44:
			_states.remove_at(i)
			continue
		var ray := Vector3(sin(t * .83), cos(t * .83), -.235) * .064
		_fx.beam(p - ray, p + ray, .038, Color(1.38, .49, .065))
		_fx.beam(p + ray * .68, p + ray * 1.08, .043, LIGHT)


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


class Casing:
	var at: int
	var start: Vector3
	var speed: Vector3
