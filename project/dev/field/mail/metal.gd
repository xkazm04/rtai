class_name MailMetal
extends "res://dev/boss3d/examples/kiln_mesh.gd"
## Batch whole rigid assemblies and painted markings into one surface.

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


static func enamel(ink: bool = false) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("enamel.gdshader")
	if ink:
		var under := ShaderMaterial.new()
		under.shader = preload("stroke.gdshader")
		mat.next_pass = under
	return mat


static func mount(
	host: Node3D, model: Mesh, mat: Material, at: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.mesh = model
	mesh.material_override = mat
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


func letter(
	p: Vector3, width: Vector3, up: Vector3, tone: Color = IVORY, trim: Color = CITRUS
) -> void:
	var r := width * .456
	var u := up * .45
	var lift := r.cross(u).normalized() * r.length() * .011
	mark(p, width, up, tone)
	var size := up.length() * .12
	stripe(p - r + u + lift, p - u * .42 + lift, lift, size, trim)
	stripe(p + r + u + lift, p - u * .42 + lift, lift, size, trim)
	stripe(p - r - u + lift, p - r * .41 + lift, lift, size * .62, trim)
	stripe(p + r - u + lift, p + r * .41 + lift, lift, size * .62, trim)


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
			quad(
				p + radii * _globe(lat, a),
				p + radii * _globe(lat, b),
				p + radii * _globe(lat + PI * .1, b),
				p + radii * _globe(lat + PI * .1, a),
				tone
			)


func _globe(lat: float, lon: float) -> Vector3:
	return Vector3(sin(lon) * cos(lat), sin(lat), cos(lon) * cos(lat))
