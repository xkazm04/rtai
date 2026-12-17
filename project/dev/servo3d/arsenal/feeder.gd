extends RefCounted
## Show the empty magazine falling from the animated socket and its replacement
## coming up from Rivet's belt. The weapon clock still owns all ammo decisions.
const GRAVITY := .0052
const AXIS := Vector3(.356, .289, -.71)
var _loaded: MeshInstance3D
var _empty: MeshInstance3D
var _base: Vector3
var _drop: Transform3D
var _speed: Vector3
var _ground: float
var _rest: Basis
var _socket: Transform3D
var _age: int = 70
var _phase: float = 1.
var _drum: bool
var _gear: ServoArm3D


func mount(frame: MeshInstance3D, id: StringName) -> void:
	_drum = id == &"machine_gun"
	_base = ServoHardware3D.DRUM if _drum else ServoHardware3D.CELL
	_loaded = MeshInstance3D.new()
	_loaded.mesh = ServoHardware3D.new().feed(id)
	_loaded.material_override = frame.material_override
	frame.add_child(_loaded)
	_loaded.position = _base
	_empty = MeshInstance3D.new()
	_empty.mesh = _loaded.mesh
	_empty.material_override = frame.material_override
	frame.add_child(_empty)
	_empty.top_level = true
	_empty.hide()


func guide(d: DuelState3D, pose: Transform3D, palm: Vector3) -> Vector3:
	if d.gear != _gear:
		_gear = d.gear
		_age = 70
		_empty.hide()
		_phase = 1.
	var phase := 1. - float(d.gear.reload) / d.gear.spec.reload
	if _phase < .176 and phase >= .176:
		_age = 0
	_phase = phase
	if not d.gear.reload:
		return palm
	var draw := smoothstep(.067, .35, phase)
	var seat := smoothstep(.35, .754, phase)
	var reset := smoothstep(.795, .98, phase)
	var hip := Vector3(.437, -.46, .036)
	var load_at := pose * (_base + Vector3(.126, -.133, .008))
	return palm.lerp(hip, draw).lerp(load_at, seat).lerp(palm, reset)


func place(worker: DuelWorker3D, frame: MeshInstance3D) -> void:
	_socket = frame.global_transform * Transform3D(Basis.IDENTITY, _base)
	if _age < 43:
		_eject()
	_loaded.visible = _phase < .176 or _phase > .289
	if _phase < .176 or _phase > .774:
		_loaded.position = _base
		_loaded.basis = Basis.IDENTITY
		return
	var palm: Vector3 = worker.glove[1].to_global(Vector3.DOWN * .421)
	var turn := worker.global_basis * Basis.from_euler(Vector3(-.2, .26, -.37))
	var carry := palm + turn * Vector3(-.133, .12, .021)
	var reach := smoothstep(.29, .64, _phase)
	var seat := smoothstep(.53, .774, _phase)
	var from_hand := Transform3D(turn.slerp(_socket.basis, reach), carry)
	_loaded.global_transform = from_hand.interpolate_with(_socket, seat)


func _eject() -> void:
	var height := .221 if _drum else .129
	if not _age:
		_drop = _socket
		_speed = _drop.basis * Vector3(-.066, -.018, -.033)
		var distance := maxf(.0, _drop.origin.y - height)
		var fall := sqrt(_speed.y * _speed.y + 4. * GRAVITY * distance)
		_ground = (_speed.y + fall) / (2. * GRAVITY)
		_rest = _landing()
	var t := float(_age)
	var slide := maxf(0., t - _ground)
	var travel := minf(t, _ground) + .316 * slide / (1. + .069 * slide)
	var p := _drop.origin + _speed * travel - Vector3.UP * GRAVITY * t * t
	if slide > 0.:
		p.y = height + maxf(0., .057 * slide - GRAVITY * slide * slide)
	var spin := Basis(AXIS.normalized(), travel * .147)
	var basis := spin * _drop.basis
	basis = basis.slerp(_rest, smoothstep(0., 11., slide))
	basis = basis.scaled(Vector3.ONE * maxf(.013, 1. - smoothstep(27., 42., t)))
	_empty.visible = _age < 42
	_empty.global_transform = Transform3D(basis, p)
	_age += 1


## Pick the side at first contact. Following the free spin through the bounce
## would swap faces suddenly if the magazine passed through vertical.
func _landing() -> Basis:
	var basis := Basis(AXIS.normalized(), _ground * .147) * _drop.basis
	var axis := basis.x if _drum else basis.z
	var up := Vector3.UP * (1. if axis.y >= 0. else -1.)
	return Basis(Quaternion(axis, up)) * basis
