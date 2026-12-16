class_name CloudMetal03
extends "res://dev/boss3d/examples/kiln_mesh.gd"
## Inked sheet metal, pressed composites and spun bells. Build one indexed
## surface per rigid assembly. Local +Z points out of a face plate.
const CREAM := Color("ffe9c9")
const MILK := Color("f4e4d7")
const EDGE := Color("aa98a1")
const ORANGE := Color("fc5d14")
const PUMPKIN := Color("db3615")
const RED := Color("bc2918")
const NIGHT := Color("212542")
const TAR := Color("10162e")
const SLATE := Color("4a4b70")
const SKY := Color("526faf")
const OCEAN := Color("213e9c")
const CYAN := Color("41fffa")
const GEM := Color("1bbbbf")
const SUN := Color("fff98b")
const BRASS := Color("bf6324")
const LEMON := Color("ffc443")


static func enamel(outline: bool = true) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://dev/servo3d/express/enamel.gdshader")
	if outline:
		var stroke := ShaderMaterial.new()
		stroke.shader = preload("res://dev/servo3d/outline.gdshader")
		mat.next_pass = stroke
	return mat


static func attach(
	to: Node3D, skin: Mesh, mat: Material, at: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = skin
	part.material_override = mat
	part.position = at
	to.add_child(part)
	return part


func bake(host: Node3D, paint: Material, at: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	return attach(host, finish(), paint, at)


## A spun profile on the local Y axis. Material changes mark each shoulder.
func spin(
	p: Vector3, rings: Array[Vector2], colors: Array[Color], turn: Basis = Basis.IDENTITY
) -> void:
	var pose := Transform3D(turn, p)
	for row: int in range(1, rings.size()):
		_surface.set_color(colors[mini(row - 1, colors.size() - 1)].srgb_to_linear())
		var a: Vector2 = rings[row - 1]
		var b: Vector2 = rings[row]
		for i: int in 20:
			var r0 := Vector3(sin(TAU * i / 20.), 0, cos(TAU * i / 20.))
			var r1 := Vector3(sin(TAU * (i + 1) / 20.), 0, cos(TAU * (i + 1) / 20.))
			var l: Vector3 = pose * (r0 * a.x + Vector3.UP * a.y)
			var r: Vector3 = pose * (r1 * a.x + Vector3.UP * a.y)
			var t: Vector3 = pose * (r1 * b.x + Vector3.UP * b.y)
			var u: Vector3 = pose * (r0 * b.x + Vector3.UP * b.y)
			if a.x > 0.:
				_triangle(l, r, t)
			if b.x > 0.:
				_triangle(t, u, l)


func ball(p: Vector3, r: Vector3, tint: Color, turn: Basis = Basis.IDENTITY) -> void:
	var rings: Array[Vector2] = []
	for i: int in 11:
		var a: float = i * PI * .1
		rings.append(Vector2(sin(a), -cos(a)))
	spin(p, rings, [tint], turn * Basis.from_scale(r))


func bar(a: Vector3, b: Vector3, wh: Vector2, tint: Color, cut: float = .012) -> void:
	var axis := Basis(Quaternion(Vector3.UP, a.direction_to(b)))
	box((a + b) * .5, Vector3(wh.x, a.distance_to(b), wh.y), tint, cut, axis)


## Coordinate pairs form a flat cutout. The trim is a second alloy on the edge.
func plate(
	path: PackedVector2Array, pose: Transform3D, depth: float, face: Color, trim: Color
) -> void:
	if Geometry2D.is_polygon_clockwise(path):
		path.reverse()
	var indices: PackedInt32Array = Geometry2D.triangulate_polygon(path)
	var front := PackedVector3Array()
	var back := PackedVector3Array()
	for p: Vector2 in path:
		@warning_ignore("return_value_discarded")
		front.append(pose * Vector3(p.x, p.y, depth * .5))
		@warning_ignore("return_value_discarded")
		back.append(pose * Vector3(p.x, p.y, -depth * .5))
	_surface.set_color(face.srgb_to_linear())
	for i: int in range(0, indices.size(), 3):
		var a: int = indices[i]
		var b: int = indices[i + 1]
		var c: int = indices[i + 2]
		_triangle(front[a], front[b], front[c])
		_triangle(back[c], back[b], back[a])
	_surface.set_color(trim.srgb_to_linear())
	for i: int in path.size():
		_triangle(back[i - 1], back[i], front[i])
		_triangle(front[i], front[i - 1], back[i - 1])


func box_light(p: Vector3, size: Vector3, tint: Color) -> void:
	box(p, size + Vector3(.045, .048, 0.), TAR, .024)
	box(p + Vector3.BACK * .024, size, tint, .022)


func bolt(p: Vector3, r: float = .021, axis: Basis = FACE) -> void:
	drum(p, r, .024, DARK, axis)
	drum(p + axis.y * .014, r * .52, .009, STEEL, axis)
