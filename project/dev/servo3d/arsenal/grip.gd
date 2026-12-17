class_name ServoGrip3D
extends RefCounted
## Actor-space hand targets are solved by the same elbow rig as the punches.
## The moving part, muzzle and cutting edge then inherit the actual wrist.
var frame: MeshInstance3D
var moving: MeshInstance3D
var edge: Vector3
var muzzle: Vector3
var root: Vector3
var offset: Vector3
var twist: Vector3
var _key: StringName
var _near: Vector3
var _far: Vector3
var _aim: Basis
var _spin: float
var _cycle: float
var _act: float
var _fire: float
var _cool: float
var _hold: float


func mount(parent: Node3D, kit: DuelKit3D, id: StringName) -> void:
	_key = id
	frame = MeshInstance3D.new()
	frame.mesh = ServoHardware3D.new().frame(id)
	frame.material_override = kit.armor[0]
	parent.add_child(frame)
	moving = MeshInstance3D.new()
	moving.mesh = ServoHardware3D.new().moving(id)
	moving.material_override = kit.armor[0]
	frame.add_child(moving)


func shape(d: DuelState3D, p: DuelPose3D) -> void:
	if not frame:
		return
	_hold = maxf(p.brace, maxf(p.dive, p.pain))
	_hold = maxf(_hold, maxf(p.bolt, p.pound))
	_hold = maxf(_hold, maxf(maxf(p.won, p.lost), p.toss))
	if d.jab:
		_hold = maxf(_hold, .9)
	_cycle = 1. - float(d.gear.reload) / d.gear.spec.reload
	_cool = sin(PI * _cycle) if d.gear.reload else 0.
	_act = move_toward(_act, 1. if d.swing else 0., .26)
	var age: int = d.gear.age(d)
	var strike: int = age - d.gear.stroke.contact
	_fire = smoothstep(-.4, 1.1, strike) * (1. - smoothstep(0, 7, strike)) if strike >= 0 else 0.
	if not d.jab:
		p.wind = 0.
		p.snap = 0.
		p.spin = 0.
		p.hook = 0.
		p.heavy = 0.
		p.cast = 0.
		p.lead = -1.
		p.step_in = _act * .51
	if _key == &"sword":
		_sword(d, p, age)
	elif _key == &"machine_gun":
		_heavy(d)
	else:
		_sidearm(d)
	offset *= 1. - _hold
	twist *= 1. - _hold


func _sword(d: DuelState3D, p: DuelPose3D, age: int) -> void:
	var heavy: bool = d.combo == 3
	var side: float = 1. if d.combo == 2 else -1.
	var c: float = d.gear.stroke.contact
	var end: float = d.gear.stroke.duration
	var reach: float = smoothstep(c - 3.8, c, age)
	var wind: float = smoothstep(-1.7, c - 3., age) * (1. - reach) if d.swing else 0.
	var stroke: float = reach * (1. - smoothstep(c + 3., end, age))
	var through: float = stroke * smoothstep(c - .3, c + 4., age)
	var blade := Vector3(-.69, .67, .26)
	_near = Vector3(-.592, -.27, .356)
	_far = Vector3(.504, .115, .61)
	offset = Vector3(-side * .147 * stroke, -.121 * wind, .317 * stroke)
	twist = Vector3(
		-.188 * wind + .293 * stroke, side * (.694 * wind - .886 * stroke), side * .235 * stroke
	)
	if heavy:
		blade = _chop(blade, wind, stroke, through)
	else:
		blade = _cross(blade, wind, stroke, through, side)
	var since: float = d.tick - d.gear.bounced
	var rebound: float = (.39 + .61 * smoothstep(0., 2., since)) * (1. - smoothstep(2., 8., since))
	if rebound > 0:
		blade = blade.lerp(Vector3(.963 * side, .7, .1), rebound)
		_near = _near.lerp(Vector3(.521 * side, .24, .591), rebound)
		offset.z -= .329 * rebound
		twist.x -= .271 * rebound
	_far = _far.lerp(Vector3(.829, -.083, -.274), stroke)
	_aim = (
		Basis(Quaternion(Vector3.BACK, blade.normalized()))
		* Basis(Vector3.BACK, 0. if heavy else -side * 1.04 * stroke)
	)
	moving.position.z = _cool * .081
	p.step_in = stroke
	p.lead = -side


func _chop(blade: Vector3, wind: float, stroke: float, through: float) -> Vector3:
	blade = blade.lerp(Vector3(-.07, .75, -.684), wind)
	_near = _near.lerp(Vector3(-.385, .907, -.134), wind)
	_near = _near.lerp(Vector3(-.169, .42 - .78 * through, .87), stroke)
	blade = blade.lerp(Vector3(.083, .194 - .72 * through, .96), stroke)
	offset.y -= .162 * through
	twist.x += .234 * through - .212 * wind
	return blade


func _cross(blade: Vector3, wind: float, stroke: float, through: float, side: float) -> Vector3:
	blade = blade.lerp(Vector3(side, .446, -.55), wind)
	_near = _near.lerp(Vector3(side * .805, .26, -.46 if side < 0 else .44), wind)
	_near = _near.lerp(
		Vector3((.33 - 1.16 * through) * side, .209 + .23 * through, .931 - .45 * through), stroke
	)
	blade = blade.lerp(
		Vector3(side * (.119 - 1.48 * through), .31 + .161 * through, 1. - 1.21 * through), stroke
	)
	twist.y -= side * .413 * through
	return blade


func _heavy(d: DuelState3D) -> void:
	_near = Vector3(-.556, .096, .406 - _fire * .094)
	_far = Vector3(-.32, .031, .889)
	_near += Vector3(-.214, .095, -.162) * _cool
	_far += Vector3(.24, .17, -.28) * _cool
	offset = Vector3(-.06, -.113 - .04 * _act, -.06 * _fire)
	twist = Vector3(.109 - .122 * _fire, .385, .074 + .112 * _fire)
	var angle: float = _pitch(d)
	_aim = Basis.from_euler(Vector3(angle - .51 * _cool - .028 * _fire, .062, -.415 * _cool))
	_spin = fmod(_spin + .43 * _act + .19 * _cool, TAU)
	moving.position = Vector3(0, .18, .60)
	moving.rotation.z = _spin


func _sidearm(d: DuelState3D) -> void:
	var settle: float = smoothstep(0, ServoSpec3D.book().focus, d.gear.focus)
	var raise: float = maxf(_act, settle)
	_near = Vector3(-.522, .13 + .216 * raise, .721 + .153 * raise - .259 * _fire)
	_near += Vector3(-.113, -.217, -.422) * _cool
	_far = Vector3(.491, -.232, .241 - _fire * .531)
	_far = _far.lerp(Vector3(-.188, .079, .551), _cool)
	offset = Vector3(-.041, -.052 * raise, -.103 * _fire)
	twist = Vector3(.061 - .174 * _fire, -.321 * raise, .146 * _fire)
	var angle: float = _pitch(d) - .551 * _cool
	_aim = Basis.from_euler(Vector3(angle - .196 * _fire, .066, -.209 * _fire - .716 * _cool))
	moving.position = Vector3.FORWARD * .136 * _fire


func _pitch(d: DuelState3D) -> float:
	return -atan2(1.69 - d.height(), maxf(3., d.distance() - .85))


func target(side: float, ordinary: Vector3) -> Vector3:
	if not frame:
		return ordinary
	return (_near if side < 0 else _far).lerp(ordinary, _hold)


func place(worker: DuelWorker3D) -> void:
	if not frame:
		return
	var glove := worker.glove[0]
	root = glove.to_global(Vector3.DOWN * .421)
	var raised := Basis.from_euler(Vector3(-1.09, -1.06, -.41))
	var local: Basis = _aim.slerp(raised, _hold)
	frame.transform = Transform3D(local, worker.to_local(root))
	if _key == &"sword":
		edge = frame.to_global(ServoHardware3D.EDGE)
		if edge.y < .164:
			var dir: Vector3 = local.z
			dir.y += (.18 - edge.y) * .55
			frame.basis = Basis(Quaternion(local.z, dir.normalized())) * local
			edge = frame.to_global(ServoHardware3D.EDGE)
	else:
		var tip := ServoHardware3D.MG_TIP if _key == &"machine_gun" else ServoHardware3D.PISTOL_TIP
		muzzle = frame.to_global(tip)


## Align the bore to the visible plate at release. The following pose
## samples drive recoil, while frozen ticks keep this exact transform.
func sight(target_point: Vector3) -> Vector3:
	var origin: Vector3 = frame.to_global(Vector3(0., .196, 0.))
	var line: Vector3 = origin.direction_to(target_point)
	var direction: Vector3 = frame.global_basis.z
	if line.dot(direction) > .665:
		var turn := Basis(Quaternion(direction, line))
		frame.global_basis = turn * frame.global_basis
		muzzle = frame.to_global(
			ServoHardware3D.MG_TIP if _key == &"machine_gun" else ServoHardware3D.PISTOL_TIP
		)
	return muzzle
