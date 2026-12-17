class_name ServoGrip3D
extends RefCounted
## Actor-space hand targets are solved by the same elbow rig as the punches.
## The moving part, muzzle and cutting edge then inherit the actual wrist.
var frame: MeshInstance3D
var moving: MeshInstance3D
var edge: Vector3
var muzzle: Vector3
var impact: Vector3
var root: Vector3
var offset: Vector3
var twist: Vector3
var _loader := preload("res://dev/servo3d/arsenal/feeder.gd").new()
var _cuts := preload("res://dev/servo3d/arsenal/cuts.gd").new()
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
	if _key != &"sword":
		_loader.mount(frame, id)


func shape(d: DuelState3D, p: DuelPose3D) -> void:
	if not frame:
		return
	_blend(d, p)
	_cycle = 1. - float(d.gear.reload) / d.gear.spec.reload
	_cool = sin(PI * _cycle) if d.gear.reload else 0.
	_act = move_toward(_act, 1. if d.swing else 0., .26)
	var age: int = d.gear.stroke.contact if &"slash" in d.cues else d.gear.age(d)
	var strike: int = age - d.gear.stroke.contact
	var rapid := _key == &"machine_gun"
	_fire = (
		smoothstep(0., 1. if rapid else 1.6, strike)
		* (1. - smoothstep(1., 3. if rapid else 8., strike))
	)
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
	if _key != &"sword":
		_far = _loader.guide(d, Transform3D(_aim, _near), _far)
	offset *= 1. - _hold
	twist *= 1. - _hold


## Dodge, recoil and finish poses can temporarily take priority over the weapon.
func _blend(d: DuelState3D, p: DuelPose3D) -> void:
	var previous := _hold
	_hold = maxf(p.dive, p.pain)
	if not d.swing:
		_hold = maxf(_hold, maxf(p.brace, p.toss))
	_hold = maxf(_hold, maxf(p.bolt, p.pound))
	_hold = maxf(_hold, maxf(p.won, p.lost))
	if d.jab:
		_hold = maxf(_hold, .9)
	_hold = move_toward(previous, _hold, .28)
	if &"spray" in d.cues or (d.hurt and (&"fire" in d.cues or &"slash" in d.cues)):
		_hold = 0.
	elif _key == &"machine_gun" and d.swing:
		# Return the supporting hand from a counter before the rotor fires.
		var ready := smoothstep(-1., d.gear.stroke.contact - 1., d.gear.age(d))
		_hold = minf(_hold, 1. - ready)


func _sword(d: DuelState3D, p: DuelPose3D, age: int) -> void:
	_cuts.sample(d, p, age)
	_near = _cuts.now.wrist
	_far = _cuts.palm
	_aim = _cuts.aim
	offset = _cuts.now.shift
	twist = _cuts.now.turn
	moving.position.z = _cool * .081


func _heavy(d: DuelState3D) -> void:
	var angle := _pitch(d)
	var kick := sin(d.gear.shots * 2.39) * _fire
	_near = Vector3(-.486 + .037 * kick, .103 + .053 * _fire, .484 - .137 * _fire)
	_near += Vector3(-.059, .234, -.198) * _cool
	_near += Vector3(-.038, -.044, -.21) * _retreat(d)
	offset = Vector3(-.037, -.079 - .081 * _act, -.071 * _fire)
	twist = Vector3(.158 - .112 * _fire, .262 + .083 * kick, .117 + .104 * _fire)
	_aim = Basis.from_euler(
		Vector3(angle - .38 * _cool - .081 * _fire, .072 + .058 * kick, -.724 * _cool)
	)
	_far = _near + _aim * ServoHardware3D.SIDE_GRIP
	_spin = fmod(_spin + .445 * _act + .139 * _cool, TAU)
	moving.position = Vector3(0, .18, .60)
	moving.rotation.z = _spin


func _sidearm(d: DuelState3D) -> void:
	var settle := smoothstep(0, ServoSpec3D.book().focus, d.gear.focus)
	var raise := maxf(_act, settle)
	var aim := _pitch(d) - .316 * _cool
	_near = Vector3(-.505, .12 + .231 * raise + .136 * _fire, .703 + .244 * raise - .293 * _fire)
	_near += Vector3(.076, .056, -.409) * _cool
	_near += Vector3(-.072, -.056, -.46) * _retreat(d)
	_far = Vector3(.478, -.119, .354 - .54 * _fire)
	offset = Vector3(-.037, -.097 * raise, -.101 * _fire)
	twist = Vector3(.106 - .214 * _fire, .12 * raise - .162 * _fire, .154 * _fire)
	_aim = Basis.from_euler(
		Vector3(aim - .357 * _fire, .062 - .119 * _fire, -.137 * _fire - .729 * _cool)
	)
	moving.position = (
		Vector3.FORWARD
		* (.153 * _fire + .107 * smoothstep(0., .08, _cycle) * (1. - smoothstep(.76, .822, _cycle)))
	)


## Fold the elbow against the suit before the boss can overlap the bore.
func _retreat(d: DuelState3D) -> float:
	return (1. - smoothstep(2.42, 3.8, d.distance())) * (1. - _cool)


func _pitch(d: DuelState3D) -> float:
	var rise := 2.17 if _key == &"pistol" else 2.45
	return -atan2(rise - d.height(), maxf(1.48, d.distance() - .96))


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
		_loader.place(worker, frame)
		muzzle = frame.to_global(_tip())


## Rotate the wrist so the live socket meets the line of fire. Its radial
## offset matters most when jumping over a raised shield at arm's length.
func sight(target_point: Vector3) -> Vector3:
	impact = target_point
	var tip := _tip()
	var ray := target_point - root
	var z := sqrt(maxf(.0, ray.length_squared() - tip.x * tip.x - tip.y * tip.y))
	var along := frame.global_basis * Vector3(tip.x, tip.y, z)
	var turn := Quaternion(along.normalized(), ray.normalized())
	frame.global_basis = Basis(turn) * frame.global_basis
	muzzle = frame.to_global(tip)
	return muzzle


func _tip() -> Vector3:
	if _key == &"pistol":
		return ServoHardware3D.PISTOL_TIP
	# Fire the uppermost of the four physical barrels as the rotor turns.
	var turn := _spin - snappedf(_spin, PI * .5)
	return ServoHardware3D.MG_TIP + Basis(Vector3.BACK, turn) * Vector3.UP * .101
