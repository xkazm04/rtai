class_name ThronePanels
extends RefCounted
## Assemble the facets once. UV2.x selects a painted face or a solid enamel.
enum Page { ENAMEL, ROOF, SIDE, FRONT, REAR }

var page: Page = Page.ENAMEL
var enamel: Color = BossView.INK_INK
var glass: bool = false
var _surface: SurfaceTool = SurfaceTool.new()


func _init() -> void:
	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)


func mesh() -> ArrayMesh:
	return _surface.commit()


func _point(p: Vector3, n: Vector3) -> void:
	var uv: Vector2 = Vector2.ZERO
	match page:
		Page.ROOF:
			# Retain the bonnet registration along X. Fit the swag frieze across the lid.
			uv = (Vector2(p.x / KingBodyView.CAR_LEN_M, p.z * 0.48 / 0.99) + Vector2.ONE * 0.5)
		Page.SIDE:
			var v: float = (KingCarStack.ROOF_M - p.y) / 1.25
			if glass:
				v = remap(p.y, 1.22, 1.38, 0.29, 0.015)
			uv = Vector2(p.x / KingBodyView.CAR_LEN_M + 0.5, v)
		Page.FRONT, Page.REAR:
			uv = Vector2(p.z / KingBodyView.CAR_W_M + 0.5, (1.32 - p.y) / 1.22)
	_surface.set_color(enamel.srgb_to_linear())
	_surface.set_uv(uv)
	_surface.set_uv2(Vector2(float(page), 0.0))
	_surface.set_normal(n)
	_surface.add_vertex(p)


func triangle(a: Vector3, b: Vector3, c: Vector3) -> void:
	var n: Vector3 = (c - a).cross(b - a).normalized()
	_point(a, n)
	_point(b, n)
	_point(c, n)


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	triangle(a, b, c)
	triangle(a, c, d)


## Octagonal plan at one height. Flats at the corners catch the light as the car turns.
static func ring(mid: Vector3, x: float, z: float, chamfer: float) -> PackedVector3Array:
	var a: float = x - chamfer
	var b: float = z - chamfer
	return PackedVector3Array(
		[
			mid + Vector3(-a, 0, -z),
			mid + Vector3(a, 0, -z),
			mid + Vector3(x, 0, -b),
			mid + Vector3(x, 0, b),
			mid + Vector3(a, 0, z),
			mid + Vector3(-a, 0, z),
			mid + Vector3(-x, 0, b),
			mid + Vector3(-x, 0, -b)
		]
	)


func band(
	low: PackedVector3Array, high: PackedVector3Array, color: Color, art: bool = false
) -> void:
	enamel = color
	for i: int in 8:
		var j: int = (i + 1) % 8
		page = Page.ENAMEL
		if art:
			if i == 2 or i == 6:
				page = Page.FRONT if i == 2 else Page.REAR
			elif i == 0 or i == 4:
				page = Page.SIDE
		if page == Page.SIDE and low[i].y < KingCarStack.TYRE_M.x:
			_arch_panel(low[i], low[j], high[i].y)
		else:
			quad(low[i], low[j], high[j], high[i])
	page = Page.ENAMEL


func _arch_panel(a: Vector3, b: Vector3, belt: float) -> void:
	var edge: Vector3 = a
	var r: float = KingCarStack.TYRE_M.x
	for index: int in 2:
		var way: float = signf(b.x - a.x)
		var k: float = KingCarStack.WHEELS_K[index if way > 0 else 1 - index]
		var centre: Vector3 = Vector3(k * KingBodyView.CAR_LEN_M, r, a.z)
		for i: int in 13:
			var t: float = PI * float(i) / 12.0
			var point: Vector3 = centre + Vector3(-way * cos(t), sin(t), 0) * (r + 0.05)
			var low: Vector3 = Vector3(point.x, a.y, a.z) if i == 0 else point
			quad(edge, low, Vector3(low.x, belt, a.z), Vector3(edge.x, belt, a.z))
			edge = Vector3(point.x, a.y, a.z) if i == 12 else point
	quad(edge, b, Vector3(b.x, belt, a.z), Vector3(edge.x, belt, a.z))


func lid(top: PackedVector3Array, color: Color, art: bool = false) -> void:
	enamel = color
	page = Page.ROOF if art else Page.ENAMEL
	for i: int in range(1, 7):
		triangle(top[0], top[i], top[i + 1])
	page = Page.ENAMEL


func bar(mid: Vector3, ext: Vector3, color: Color) -> void:
	var bevel: float = minf(ext.x, ext.z) * 0.6
	var low: PackedVector3Array = ring(mid - Vector3.UP * ext.y, ext.x, ext.z, bevel)
	var high: PackedVector3Array = ring(mid + Vector3.UP * ext.y, ext.x, ext.z, bevel)
	band(low, high, color)
	lid(high, color)
