extends Node3D
## A loading lane behind the marketplace and the stairs in front of the desk.
var _paint: Material
var _van: MeshInstance3D
var _cart: MeshInstance3D
var _pallets: Array[Mesh] = []


func build(paint: Material) -> void:
	const Kit = preload("res://dev/field/shift/fixtures.gd")
	_paint = paint
	@warning_ignore("return_value_discarded")
	_add(Kit.new().outer(), Vector3.ZERO)
	var shrubs: Mesh = Kit.new().planter()
	_add(shrubs, Vector3(4.534, 0., 1.284)).rotation.y = -.532
	_add(shrubs, Vector3(-5.615, 0., -3.714)).rotation.y = PI * .5
	_add(shrubs, Vector3(-7.616, 0., -4.954)).rotation.y = .078
	_add(shrubs, Vector3(-.12, 0., -19.292)).rotation.y = .078
	var lamp: Mesh = Kit.new().lamp()
	for loc: Vector2 in [
		Vector2(-6., -7.), Vector2(-21., -12.), Vector2(6.5, -11.8), Vector2(-11.4, -16.9)
	]:
		@warning_ignore("return_value_discarded")
		_add(lamp, Vector3(loc.x, 0., loc.y))
	for tone: Color in [ShiftKit01.BRASS, ShiftKit01.SLAB, ShiftKit01.OCEAN]:
		_pallets.append(Kit.new().crate(tone))
	_load(Vector3(-12.432, 0., -12.583), 3, 1)
	_load(Vector3(4.535, 0., -.946), 2, 2)
	_load(Vector3(5., 0., -1.966), 2, 1)
	_load(Vector3(-10.913, 0., -16.777), 3, 1)
	_lane()


func _add(mesh: Mesh, at: Vector3) -> MeshInstance3D:
	return ShiftKit01.mount(self, mesh, _paint, at)


func _load(p: Vector3, cols: int, rows: int) -> void:
	for i: int in cols:
		for j: int in rows:
			var mp: Vector3 = p + Vector3(i * 1.054, j * 1.029, .073 * sin(i * 1.51))
			var truck: MeshInstance3D = _add(_pallets[(i + j * 2 + 1) % 3], mp)
			truck.rotation.y = .091 * cos(3.813 * i + j)


func _lane() -> void:
	const Cart = preload("res://dev/field/shift/tow.gd")
	var b := ShiftKit01.new()
	b.box(Vector3(-17.88, -1.436, -.911), Vector3(16.303, .722, 4.339), b.SLAB)
	b.box(Vector3(-17.88, -1.445, -.97), Vector3(16.415, .31, 4.526), b.BRASS)
	for i: int in 6:
		b.box(Vector3(-10.431 - i * 2.933, -2.712, -.974), Vector3(.673, 2.843, .972), b.ZINC)
		b.box(Vector3(-10.431 - i * 2.933, -1.054, -.71), Vector3(1.376, .019, .099), b.WHITE)
	@warning_ignore("return_value_discarded")
	_add(b.finish(), Vector3.ZERO)
	_load(Vector3(-17.69, -1.069, -2.429), 5, 1)
	_van = _add(Cart.new().hull(), Vector3(-13.71, -1.09, -.01))
	_van.rotation.y = PI * .5
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(_van, Cart.new().head(), _paint, Vector3(0, .957, 0))
	for d: int in [-1, 1]:
		@warning_ignore("return_value_discarded")
		ShiftKit01.mount(_van, Cart.new().track(), _paint, Vector3(.456 * d, .224, 0))
	_cart = ShiftKit01.mount(_van, _pallets[0], _paint, Vector3(0, .217, -1.735))
	_cart.scale = Vector3(1.464, 1.192, 1.386)


func sync(tick: int) -> void:
	var t: float = tick / 60.
	_van.position.x = -16.81 + 4.476 * sin(t * .366 + 1.68)
	_cart.position.y = .231 + .016 * cos(t * 5.762)
