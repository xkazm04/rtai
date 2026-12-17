extends Node3D
## Staff flinch away from the blast. When the lock opens, the human touches
## the spot where it was while the other palm takes the weight of the tray.
const Rack = preload("res://dev/field/shift/uniform.gd")
const Arm = preload("res://dev/field/shift/reach.gd")
const Pool = preload("res://dev/field/shift/pool.gd")
const NECK := Vector3(0, .618, .142)

var _body: MeshInstance3D
var _face: MeshInstance3D
var _eyelids: MeshInstance3D
var _brows: Array[MeshInstance3D] = []
var _mouth: Array[MeshInstance3D] = []
var _collar: MeshInstance3D
var _irons: MeshInstance3D
var _tray: MeshInstance3D
var _drinks: MeshInstance3D
var _arms: Array[Arm] = []
var _index: int
var _start := Transform3D.IDENTITY
var _t: float
var _shock: float
var _freedom: float
var _turn: float


func build(rack: Rack, paint: Material, index: int) -> void:
	_index = index
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(self, rack.shoes, paint)
	Pool.cast(self, Vector2(1.247, 1.166))
	if index == 0:
		scale = Vector3.ONE * 1.213
	_body = ShiftKit01.mount(self, rack.torso, paint, Vector3.UP * .852)
	_face = ShiftKit01.mount(_body, rack.faces[index % 2], paint, Vector3(0, .811, .211))
	_eyelids = ShiftKit01.mount(_face, rack.blink, paint)
	_collar = ShiftKit01.mount(self, rack.collar, paint)
	_irons = ShiftKit01.mount(self, rack.chain, paint)
	_tray = ShiftKit01.mount(_body, rack.tray, paint)
	_drinks = ShiftKit01.mount(_tray, rack.carafe, paint)
	for side: int in 2:
		var s := side * 2. - 1.
		var brow := ShiftKit01.mount(_face, rack.brow, paint, Vector3(s * .055, .043, .132))
		brow.scale.x = s
		_brows.append(brow)
		var lip := ShiftKit01.mount(_face, rack.lips[side], paint, Vector3(.0, -.085, .146))
		_mouth.append(lip)
		var arm := Arm.new()
		arm.build(_body, rack, paint, side)
		_arms.append(arm)


func sync(c: ShiftCase01) -> void:
	_t = c.tick / 60. + _index * .973
	var release := c.paid - 20 - _index * 5 if c.freed() else -1
	var shock := c.aired - _index * 3
	_shock = smoothstep(18., 26., shock) * (1. - smoothstep(34., 72., shock))
	_freedom = smoothstep(0., 44., release)
	_turn = smoothstep(31., 59., shock)
	_pose(shock, release)
	_expression(release)
	_unlock(release)
	_balance(release, shock)


func _pose(shock: int, age: int) -> void:
	var bow := smoothstep(-.4, .62, sin(_t * 1.147))
	var duck := .229 if _index == 0 else .171
	var glance := sin(PI * smoothstep(0., 38., age))
	_body.rotation.x = .098 + .224 * bow + duck * _shock + .071 * _turn
	_body.rotation.z = .043 * sin(_t * 2.456) + .159 * _shock - .096 * glance
	_body.rotation.y = .131 * sin(_t * 1.09) - .264 * _turn
	_body.position.y = .896 - .084 * bow - .109 * _shock
	_body.rotation.x = lerpf(_body.rotation.x, -.086 + sin(_t * 1.9) * .024, _freedom)
	_body.rotation.y = lerpf(_body.rotation.y, .451 + sin(_t * .81) * .137, _freedom)
	_body.position.y = lerpf(_body.position.y, .933, _freedom)
	_face.rotation.y = .297 + .192 * sin(_t * 1.04) + .206 * _freedom + .133 * _turn
	_face.rotation.x = .134 - .094 * bow - .381 * _shock - .162 * _freedom + .258 * glance
	_face.rotation.z = .059 * cos(_t * 1.542) - .167 * glance
	_eyelids.visible = fposmod(_t, 3.789) < .113 or _shock > .629
	if age >= 0:
		_eyelids.visible = _eyelids.visible or age <= 8
	if shock >= 54 and age < 0:
		_face.rotation.x += .232 * smoothstep(54., 88., shock)


func _balance(age: int, shock: int) -> void:
	var touch := smoothstep(12., 44., age) * (1. - smoothstep(96., 146., age))
	var recoil := sin(PI * smoothstep(18., 39., shock))
	_tray.position = Vector3(
		-.134 * touch, .268 + .077 * recoil - .059 * touch, .559 + .037 * _shock
	)
	_tray.basis = _body.basis.inverse() * Basis(Vector3.UP, _body.rotation.y)
	_tray.rotate_object_local(Vector3.BACK, -.054 * recoil)
	for arm: Arm in _arms:
		arm.place(_tray.transform, touch, _t)
	var jump := clampf((shock - 21.) / 17., 0., 1.)
	_drinks.position.y = .268 * jump * (1. - jump)
	_drinks.rotation.z = sin(PI * jump) * .119


func _unlock(age: int) -> void:
	if age <= 0:
		_collar.position = _body.transform * NECK
		_collar.basis = _body.basis * Basis(Vector3.RIGHT, .264)
		_start = _collar.transform
		return
	var jump := minf(1., age / 42.)
	var heel := minf(1., age / 19.)
	var bounce := clampf((age - 42.) / 12., 0., 1.)
	_irons.position.y = -.127 * heel
	_irons.position.z = .408 * heel
	_collar.position = _start.origin.lerp(Vector3(.015, .071, -.592), jump)
	_collar.position.y += 4.27 * jump * (1. - jump) + .424 * bounce * (1. - bounce)
	_collar.position.x += .232 * sin(PI * jump)
	_collar.position.z -= .08 * bounce + .105 * sin(PI * jump)
	_collar.rotation = Vector3(jump * TAU, jump * 1.921 + bounce * .774, jump * TAU)
	_collar.rotation.z += .418 * sin(PI * bounce)


func _expression(age: int) -> void:
	var gasp := sin(PI * smoothstep(0., 33., age))
	var ease := smoothstep(17., 43., age)
	_mouth[1].visible = age >= 29
	_mouth[0].visible = not _mouth[1].visible
	_mouth[0].scale = Vector3(1. - .327 * gasp, 1. + gasp * .881 + .715 * _shock, 1.)
	_mouth[1].scale.x = 1. + .11 * ease
	for i: int in 2:
		var brow := _brows[i]
		var side := i * 2. - 1.
		brow.position.y = (
			.043 + .014 * gasp + .01 * _shock - .004 * _turn + .003 * sin(_t * 2.127 + i)
		)
		brow.rotation.y = side * .439
		brow.rotation.z = side * (-.113 - .271 * _shock - .117 * gasp + .153 * ease)
