class_name MailBerth
extends RefCounted
## A loading bay stays aligned with its moored ship. The spreader travels
## horizontally along the crane and the cables pay out from its trolley.

# The deck beams end at x = -24. Keep the 10 m trolley on the seaward
# side of the legs while paying out cable to both the ship and the dock.
const SHIP_X := -54.
const QUAY_X := -32.

var _steel: ShaderMaterial
var _head: ArrayMesh
var _ropes: ArrayMesh
var _box: ArrayMesh
var _loader: Array[Node3D] = []
var _payload: Array[Node3D] = []
var _hoist: Array[Node3D] = []
var _cargo: ArrayMesh
var _tanker: ArrayMesh
var _shore: ArrayMesh
var _host: Node3D


func setup(host: Node3D, steel: ShaderMaterial) -> void:
	_host = host
	_steel = steel
	_head = _trolley()
	_ropes = _rope()
	_box = _box_mesh()
	_shore = _yard()
	_cargo = MailFreighter.new().build(steel, false)
	_tanker = MailFreighter.new().build(steel, true)


func add(block: MailBlock, crane: ArrayMesh, at: Vector3, yaw: float, ferry: bool) -> void:
	block.add(crane, at, Vector3.ONE, yaw)
	block.add(_shore, at, Vector3.ONE, yaw)
	var along := Basis(Vector3.UP, yaw)
	var berth := at + along * Vector3(SHIP_X, -1.368, 0.)
	var ship := _tanker if ferry else _cargo
	block.add(ship, berth, Vector3.ONE, yaw)
	var root := Node3D.new()
	_host.add_child(root)
	root.transform = Transform3D(along, at)
	var carrier := MailMetal.mount(root, _head, _steel)
	_loader.append(carrier)
	_hoist.append(MailMetal.mount(carrier, _ropes, _steel))
	_payload.append(MailMetal.mount(carrier, _box, _steel))


func update(t: float, travel: float) -> void:
	for i: int in _loader.size():
		var carrier := _loader[i]
		var at := carrier.get_parent_node_3d().position
		carrier.visible = absf(travel - at.z) < 897.
		if not carrier.visible:
			continue
		var cycle := t * .327 + i * 1.316
		var path := smoothstep(-.773, .773, sin(cycle))
		var depth := smoothstep(.49, 1., absf(sin(cycle + .21)))
		var y := 30. + (29.7 + 11. * path) * depth
		carrier.position = Vector3(lerpf(SHIP_X, QUAY_X, path), 80.4, 0.)
		_payload[i].position.y = -y
		_hoist[i].scale.y = y
		_payload[i].rotation.y = .056 * cos(t * 2.173 + i)


func _trolley() -> ArrayMesh:
	var m := MailMetal.new()
	m.cuboid(Vector3.ZERO, Vector3(10., 3.84, 16.), MailFreighter.OCHRE)
	m.cuboid(Vector3.DOWN * 1.961, Vector3(9.73, .583, 15.46), m.SLATE)
	m.cuboid(Vector3.DOWN * 2.466, Vector3(8.13, .476, 14.61), MailTower.LINER)
	for s: float in [-1., 1.]:
		m.cuboid(Vector3(-3.74, 2., s * 4.12), Vector3(3.88, 4.87, 4.), m.SLATE)
		m.cuboid(Vector3(-3.74, 3.21, s * 4.12), Vector3(4., 1.3, 4.11), MailTower.LINER)
	return m.finish()


func _rope() -> ArrayMesh:
	var m := MailMetal.new()
	for i: int in [-1, 1]:
		for j: int in [-1, 1]:
			var p := Vector3(i * 1.864, -.5, j * 5.26)
			m.cuboid(p, Vector3(.171, 1., .181), m.TIRES)
			m.cuboid(p + Vector3.RIGHT * .243, Vector3(.141, 1., .147), m.TIN)
	return m.finish()


func _box_mesh() -> ArrayMesh:
	var m := MailMetal.new()
	m.cuboid(Vector3.ZERO, Vector3(4.264, 1.763, 12.76), MailFreighter.OCHRE)
	m.cuboid(Vector3.DOWN * 2.745, Vector3(3.91, 3.91, 12.02), MailFreighter.TEAL)
	for i: int in 15:
		var p := Vector3(0., -2.74, (i - 7.) * .812)
		m.cuboid(p, Vector3(4.11, 3.896, .168), MailFreighter.COAL)
	for j: int in [-1, 1]:
		var bar := Vector3(0., -1.026, j * 6.164)
		m.cuboid(bar, Vector3(4.34, .317, .32), MailFreighter.BULB)
	return m.finish()


func _yard() -> ArrayMesh:
	var m := MailMetal.new()
	m.cuboid(Vector3(61., 1., 0.), Vector3(58., 5., 113.), m.SLATE)
	for j: int in 12:
		var edge := Vector3(-36.931, 1.174, (j - 5.5) * 8.928)
		m.cuboid(edge, Vector3(1.71, 7.44, 2.4), m.TIRES)
		m.cuboid(edge + Vector3.UP * 3.771, Vector3(1.937, .568, 2.711), MailFreighter.BULB)
		for stack: int in 3:
			var p := Vector3(42.4 + stack * 12.18, 7., edge.z)
			var color: Color = MailFreighter.PALETTE[(j + stack * 2) % 6]
			m.cuboid(p, Vector3(11.9, 7., 8.41), color)
	for side: int in [-1, 1]:
		var foot := Vector3(21., 4., side * 47.)
		m.cuboid(foot + Vector3.UP * 18., Vector3(.94, 36., .99), m.SLATE)
		m.cuboid(foot + Vector3.UP * 36., Vector3(7., 2.5, 2.), m.TIRES)
		m.cuboid(foot + Vector3.UP * 35., Vector3(6., 1.44, 2.06), MailFreighter.BULB)
	return MailBlock.layer(m, _steel)
