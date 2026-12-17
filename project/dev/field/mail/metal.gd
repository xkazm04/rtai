class_name MailMetal
extends "res://dev/boss3d/examples/kiln_mesh.gd"
## Batch whole rigid assemblies and painted markings into one surface.

const OFFICES := preload("offices.png")
const GRAIN := preload("patina.png")
const SKY := preload("supercell.png")
const CARBON := Color("141a32")
const TIRES := Color("293045")
const SLATE := Color("465273")
const TIN := Color("8596b2")
const IVORY := Color("ffedcb")
const ICE := Color("d7e1ef")
const AZURE := Color("247add")
const BLUE := Color("3054a1")
const JADE := Color("36ffcb")
const LEMON := Color("ffff92")
const HONEY := Color("ffb620")
const CITRUS := Color("ff8f10")
const PEACH := Color("ff5436")
const VIOLET := Color("7a51cc")
const MOSS := Color("39958e")


static func enamel() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("enamel.gdshader")
	mat.set_shader_parameter(&"skin", preload("aviation.png"))
	mat.set_shader_parameter(&"city", OFFICES)
	mat.set_shader_parameter(&"clouds", SKY)
	return mat


static func iron() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("lights.gdshader")
	mat.set_shader_parameter(&"clouds", SKY)
	mat.set_shader_parameter(&"grain", GRAIN)
	return mat


static func windows() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("facade.gdshader")
	mat.set_shader_parameter(&"clouds", SKY)
	mat.set_shader_parameter(&"offices", OFFICES)
	mat.set_shader_parameter(&"hotel", preload("balconies.png"))
	mat.set_shader_parameter(&"mill", preload("wharf.png"))
	mat.set_shader_parameter(&"stone", GRAIN)
	return mat


static func mount(
	host: Node3D, model: Mesh, mat: Material, at: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.mesh = model
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh.position = at
	host.add_child(mesh)
	return mesh


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tone: Color) -> void:
	_surface.set_color(tone.srgb_to_linear())
	_triangle(a, b, c)
	_triangle(a, c, d)


func mark(p: Vector3, right: Vector3, up: Vector3, tone: Color) -> void:
	var r := right * .5
	var u := up * .5
	quad(p - r - u, p + r - u, p + r + u, p - r + u, tone)


func stripe(a: Vector3, b: Vector3, normal: Vector3, width: float, tone: Color) -> void:
	var edge := normal.cross(a.direction_to(b)).normalized() * width * .5
	quad(a - edge, b - edge, b + edge, a + edge, tone)


func bolt(p: Vector3, radius: float, basis: Basis = FACE) -> void:
	drum(p, radius, radius * .64, SLATE, basis)
	drum(p + basis.y * radius * .36, radius * .51, radius * .18, CARBON, basis)


func cuboid(p: Vector3, w: Vector3, tone: Color, axes: Basis = Basis.IDENTITY) -> void:
	var x := axes.x * w.x
	var y := axes.y * w.y
	var z := axes.z * w.z
	mark(p + z * .5, x, y, tone)
	mark(p - z * .5, -x, y, tone)
	mark(p + y * .5, x, -z, tone)
	mark(p - y * .5, x, z, tone)
	mark(p + x * .5, -z, y, tone)
	mark(p - x * .5, z, y, tone)


func girder(a: Vector3, b: Vector3, w: float, tone: Color) -> void:
	var rotation := Basis(Quaternion(Vector3.UP, a.direction_to(b)))
	cuboid(a.lerp(b, .5), Vector3(w, a.distance_to(b), w), tone, rotation)


func ellipse(p: Vector3, radii: Vector3, tone: Color, steps: int = 20) -> void:
	for row: int in 10:
		var lat: float = (row / 10. - .5) * PI
		for i: int in steps:
			var a := i * TAU / steps
			var b := (i + 1) * TAU / steps
			var corners := PackedVector3Array(
				[_globe(lat, a), _globe(lat, b), _globe(lat + PI * .1, b), _globe(lat + PI * .1, a)]
			)
			var normals := PackedVector3Array()
			for k: int in corners.size():
				@warning_ignore("return_value_discarded")
				normals.push_back((corners[k] / radii).normalized())
				corners[k] = p + corners[k] * radii
			curved(corners, normals, tone)


func curved(corners: PackedVector3Array, normals: PackedVector3Array, tone: Color) -> void:
	_surface.set_color(tone.srgb_to_linear())
	for k: int in [0, 2, 1, 0, 3, 2]:
		_surface.set_normal(normals[k])
		_surface.add_vertex(corners[k])


func _globe(lat: float, lon: float) -> Vector3:
	return Vector3(sin(lon) * cos(lat), sin(lat), cos(lon) * cos(lat))
