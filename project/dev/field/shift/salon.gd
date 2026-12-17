extends Node3D
## Brass-collared servers, lounging clients and water pipes.
const Pool = preload("res://dev/field/shift/pool.gd")
const Food = preload("res://dev/field/shift/canteen.gd")

var _paint: Material
var _guests: Array[MeshInstance3D] = []
var _service: Array[MeshInstance3D] = []
var _incense := ShaderMaterial.new()
var _smoke := QuadMesh.new()
var _heads: Array[Mesh] = []
var _shoes: Array[Mesh] = []
var _wardrobe: Array[Mesh] = []
var _jackets: Array[MeshInstance3D] = []
var _type: Array[int] = []
var _chair: Mesh
var _torso: Mesh
var _face: Array[Mesh] = []
var _staff: Array[MeshInstance3D] = []
var _legs: Mesh
var _pipes: Mesh
var _tray: Mesh
var _start: Array[Vector3] = []
var _lock: Mesh
var _chain: Mesh
var _collars: Array[MeshInstance3D] = []
var _irons: Array[MeshInstance3D] = []
var _drinks: Array[MeshInstance3D] = []


func build(paint: Material) -> void:
	_paint = paint
	const Lounge = preload("res://dev/field/shift/lounge.gd")
	const Baron = preload("res://dev/field/shift/barons.gd")
	_chair = Lounge.new().chair()
	for i: int in 4:
		_heads.append(Baron.new().head(i))
		_shoes.append(Lounge.new().legs(i))
		_wardrobe.append(Lounge.new().jacket(i))
	const Tailor = preload("res://dev/field/shift/attendant.gd")
	const Barber = preload("res://dev/field/shift/faces.gd")
	_torso = Tailor.new().shirt()
	_legs = Tailor.new().shoes()
	_face = [Barber.new().server(true), Barber.new().server(false)]
	_pipes = Food.new().pipe()
	_tray = Food.new().carafe()
	_lock = Food.new().collar()
	_chain = Food.new().irons()
	_incense.shader = preload("res://dev/field/shift/incense.gdshader")
	_smoke.size = Vector2(2.6, 3.1)
	_smoke.subdivide_depth = 26
	_seat(0, Vector3(-4.846, 0, 6.246), .976)
	_seat(2, Vector3(-9.026, 0, -6.308), 2.433)
	_seat(1, Vector3(-5.726, 0, -12.019), .61)
	_seat(0, Vector3(-4.045, 0, -12.569), -.341)
	_seat(3, Vector3(.262, 0, -12.346), .357)
	_seat(1, Vector3(2.757, 0, -12.326), -.576)
	_seat(2, Vector3(-12.61, 0, -12.686), .263)
	_seat(3, Vector3(-10.547, 0, -12.701), -.587)
	_pipe(Vector3(-3.623, 0, 7.982), -.28)
	_pipe(Vector3(-4.772, 0, -11.029), .55)
	_pipe(Vector3(1.57, 0, -11.33), .072)
	_pipe(Vector3(-11.639, 0, -11.795), .33)
	_waiter(Vector3(3.197, 0., 9.076), -1.663)
	_waiter(Vector3(-7.627, 0., -5.77), -1.889)
	_waiter(Vector3(-2.87, 0., -12.021), -1.685)
	_waiter(Vector3(-11.956, 0., -11.225), 2.653)


func _seat(kind: int, p: Vector3, yaw: float) -> void:
	var chair := ShiftKit01.mount(self, _chair, _paint, p)
	chair.rotation.y = yaw
	Pool.cast(chair, Vector2(3.153, 3.47), Vector2(0, .426))
	Pool.cast(chair, Vector2(1.976, 1.314), Vector2(0, 1.199))
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(chair, _shoes[kind], _paint)
	var suit := ShiftKit01.mount(chair, _wardrobe[kind], _paint)
	_jackets.append(suit)
	_type.append(kind)
	var head := ShiftKit01.mount(suit, _heads[kind], _paint, Vector3(0, 1.983, -.139))
	_guests.append(head)
	_plume(head, Vector3(.28, -.132, .657))


func _plume(parent: Node3D, p: Vector3) -> void:
	var plume := ShiftKit01.mount(parent, _smoke, _incense, p)
	plume.extra_cull_margin = 2.89
	plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plume.set_instance_shader_parameter(&"phase", parent.global_position.x * 2.86)
	plume.set_instance_shader_parameter(&"vapor", 1. if p.y > 0 else .0)


func _pipe(p: Vector3, yaw: float) -> void:
	var pipe := ShiftKit01.mount(self, _pipes, _paint, p)
	pipe.rotation.y = yaw
	Pool.cast(pipe, Vector2(1.446, 1.275))
	_plume(pipe, Vector3.UP * 1.081)


func _waiter(place: Vector3, yaw: float) -> void:
	var feet := ShiftKit01.mount(self, _legs, _paint, place)
	feet.rotation.y = yaw
	Pool.cast(feet, Vector2(1.247, 1.166))
	if _service.is_empty():
		feet.scale = Vector3.ONE * 1.213
	var server := ShiftKit01.mount(feet, _torso, _paint, Vector3.UP * .852)
	var face := ShiftKit01.mount(server, _face[_staff.size() % 2], _paint, Vector3(0, .811, .211))
	_staff.append(face)
	_service.append(server)
	_start.append(Vector3.ZERO)
	_collars.append(ShiftKit01.mount(feet, _lock, _paint))
	_irons.append(ShiftKit01.mount(feet, _chain, _paint))
	_drinks.append(ShiftKit01.mount(server, _tray, _paint, Vector3(0, .269, .534)))


func sync(c: ShiftCase01) -> void:
	var t: float = c.tick / 60.
	_incense.set_shader_parameter(&"beat", t)
	var flinch := smoothstep(18., 26., c.aired) * (1. - smoothstep(34., 72., c.aired))
	var stare := smoothstep(31., 59., c.aired)
	for i: int in _guests.size():
		var guest := _guests[i]
		var inhale := sin(i * 3.06 + t * 1.673)
		var leaning := float(_type[i]) - 1.5
		_jackets[i].rotation.z = leaning * .054 + .028 * sin(i * 1.94 + t * .721)
		_jackets[i].rotation.x = -.061 + leaning * .021 + .024 * inhale - .074 * flinch
		_jackets[i].position.y = -.024 + .016 * inhale + .03 * leaning
		guest.rotation.x = -.122 + .136 * inhale - .336 * flinch
		guest.rotation.y = .281 * cos(t * .913 + i * 2.381)
		guest.position.y = 2.013 + .028 * inhale
		if stare > 0.:
			var dir := guest.get_parent_node_3d().to_local(Vector3(2., .7, 8.))
			var look := clampf(atan2(dir.x, dir.z), -.937, .937)
			guest.rotation.y = lerpf(guest.rotation.y, look, stare * .893)
	for i: int in _service.size():
		var server := _service[i]
		var bow := smoothstep(-.4, .62, sin(t * 1.147 + i))
		server.rotation.x = .128 + .253 * bow
		server.rotation.z = .043 * sin(t * 2.456 + i)
		server.rotation.y = .131 * sin(t * 1.09 + i)
		server.position.y = .896 - .084 * bow
		if i == 0:
			server.rotation.x += flinch * .354 + stare * .211
			server.rotation.z += flinch * .29
			server.rotation.y -= stare * .37
			server.position.y -= flinch * .107
		_release(i, c.paid if c.freed() else -1, t)
		var freed := smoothstep(25., 69., c.paid) if c.freed() else .0
		_staff[i].rotation.y = .297 + .191 * sin(t * 1.04 + i * 2.091) + .29 * freed
		_staff[i].rotation.x = .134 - .094 * bow - .413 * flinch - .156 * freed
		_staff[i].rotation.z = .058 * cos(t * 1.542 + i * .55)
		_drinks[i].basis = server.basis.inverse() * Basis(Vector3.UP, server.rotation.y)


# Collars and shackles begin in each server's local pose. The first server is
# nearest the Don. After the other three locks pop, nobody bows again.
func _release(i: int, paid: int, t: float) -> void:
	var age: int = paid - 20 - i * 5
	var server := _service[i]
	var collar := _collars[i]
	var up := smoothstep(0., 44., age)
	server.rotation.x = lerpf(server.rotation.x, -.086 + sin(t * 1.9) * .024, up)
	server.rotation.y = lerpf(server.rotation.y, .561 + sin(t * .81) * .21, up)
	server.position.y += .093 * up
	if age <= 0:
		collar.position = server.transform * Vector3(0, .618, .142)
		_start[i] = collar.position
		collar.basis = server.basis * Basis(Vector3.RIGHT, .264)
		return
	var jump := minf(1., age / 42.)
	var heel := minf(1., age / 19.)
	_irons[i].position.y = -.062 * heel
	_irons[i].position.z = .408 * heel
	collar.position = _start[i].lerp(Vector3(-.481, .089, .852), jump)
	collar.position.y += 4.01 * jump * (1. - jump)
	collar.rotation = Vector3(jump * TAU, jump * 1.921, jump * TAU)
