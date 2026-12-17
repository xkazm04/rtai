extends Node3D
## Brass-collared servers, lounging clients and water pipes.
const Food = preload("res://dev/field/shift/canteen.gd")

var _paint: Material
var _guests: Array[MeshInstance3D] = []
var _service: Array[MeshInstance3D] = []
var _incense := ShaderMaterial.new()
var _smoke := QuadMesh.new()
var _heads: Mesh
var _torso: Mesh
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
	_heads = Food.new().patron()
	_torso = Food.new().waiter()
	_legs = Food.new().shoes()
	_pipes = Food.new().pipe()
	_tray = Food.new().carafe()
	_lock = Food.new().collar()
	_chain = Food.new().irons()
	_incense.shader = preload("res://dev/field/shift/incense.gdshader")
	_smoke.size = Vector2(1.62, 2.67)
	var velvet: Mesh = Food.new().recliner(SumpKit01.AUBERGINE)
	var red: Mesh = Food.new().recliner(SumpKit01.VELVET)
	_seat(velvet, Vector3(-4.846, 0, 6.246), .976)
	_seat(red, Vector3(-9.026, 0, -6.308), 2.433)
	_seat(red, Vector3(-5.726, 0, -12.019), .61)
	_seat(velvet, Vector3(-4.045, 0, -12.569), -.341)
	_seat(red, Vector3(.262, 0, -12.346), .357)
	_seat(velvet, Vector3(2.718, 0, -12.347), -.524)
	_seat(velvet, Vector3(-12.61, 0, -12.686), .263)
	_seat(red, Vector3(-10.547, 0, -12.701), -.587)
	_pipe(Vector3(-3.623, 0, 7.982), -.28)
	_pipe(Vector3(-4.772, 0, -11.029), .55)
	_pipe(Vector3(1.57, 0, -11.33), .072)
	_pipe(Vector3(-11.639, 0, -11.795), .33)
	_waiter(Vector3(3.197, 0., 9.168), -1.996)
	_waiter(Vector3(-7.627, 0., -5.77), -1.889)
	_waiter(Vector3(-2.87, 0., -12.021), -1.685)
	_waiter(Vector3(-11.956, 0., -11.225), 2.653)


func _seat(mesh: Mesh, p: Vector3, yaw: float) -> void:
	var chair := ShiftKit01.mount(self, mesh, _paint, p)
	chair.rotation.y = yaw
	var head := ShiftKit01.mount(chair, _heads, _paint, Vector3(0, 1.959, -.176))
	_guests.append(head)
	_plume(head, Vector3(.28, -.132, .657))


func _plume(parent: Node3D, p: Vector3) -> void:
	var plume := ShiftKit01.mount(parent, _smoke, _incense, p + Vector3.UP * 1.316)
	plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plume.rotation.y = -parent.global_rotation.y


func _pipe(p: Vector3, yaw: float) -> void:
	var pipe := ShiftKit01.mount(self, _pipes, _paint, p)
	pipe.rotation.y = yaw
	_plume(pipe, Vector3.UP * 1.081)


func _waiter(place: Vector3, yaw: float) -> void:
	var feet := ShiftKit01.mount(self, _legs, _paint, place)
	feet.rotation.y = yaw
	if _service.is_empty():
		feet.scale = Vector3.ONE * 1.213
	var server := ShiftKit01.mount(feet, _torso, _paint, Vector3.UP * .852)
	_service.append(server)
	_start.append(Vector3.ZERO)
	_collars.append(ShiftKit01.mount(feet, _lock, _paint))
	_irons.append(ShiftKit01.mount(feet, _chain, _paint))
	_drinks.append(ShiftKit01.mount(server, _tray, _paint, Vector3(0, .27, .546)))


func sync(c: ShiftCase01) -> void:
	var t: float = c.tick / 60.
	_incense.set_shader_parameter(&"beat", t)
	var flinch := smoothstep(18., 26., c.aired) * (1. - smoothstep(34., 72., c.aired))
	var stare := smoothstep(31., 59., c.aired)
	for i: int in _guests.size():
		var guest := _guests[i]
		var inhale := sin(i * 3.06 + t * 1.673)
		guest.rotation.x = -.158 + .136 * inhale - .336 * flinch
		guest.rotation.y = .281 * cos(t * .913 + i * 2.381)
		guest.position.y = 1.945 + .037 * inhale
		if stare > 0.:
			var dir := guest.get_parent_node_3d().to_local(Vector3(2., .7, 8.))
			var look := clampf(atan2(dir.x, dir.z), -.937, .937)
			guest.rotation.y = lerpf(guest.rotation.y, look, stare * .893)
	for i: int in _service.size():
		var server := _service[i]
		var bow := smoothstep(-.4, .62, sin(t * 1.147 + i))
		server.rotation.x = .17 + .298 * bow
		server.rotation.z = .043 * sin(t * 2.456 + i)
		server.rotation.y = .131 * sin(t * 1.09 + i)
		server.position.y = .896 - .084 * bow
		if i == 0:
			server.rotation.x += flinch * .354 + stare * .211
			server.rotation.z += flinch * .29
			server.rotation.y -= stare * .37
			server.position.y -= flinch * .107
		_release(i, c.paid if c.freed() else -1, t)
		_drinks[i].basis = server.basis.inverse() * Basis(Vector3.UP, server.rotation.y)


# Collars and shackles begin in each server's local pose. The first server is
# nearest the Don. After the other three locks pop, nobody bows again.
func _release(i: int, paid: int, t: float) -> void:
	var age: int = paid - 20 - i * 5
	var server := _service[i]
	var collar := _collars[i]
	var up := smoothstep(0., 44., age)
	server.rotation.x = lerpf(server.rotation.x, -.164 + sin(t * 1.9) * .039, up)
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
