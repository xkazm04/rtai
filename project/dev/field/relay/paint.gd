class_name RelayPaint02
extends "res://dev/boss3d/examples/kiln_mesh.gd"
## Vertex-painted cargo liner components. Flat panels share a surface with beveled castings.

const NAVY := Color("171b32")
const RUBBER := Color("272d46")
const SLATE := Color("47577f")
const BLUE := Color("415dae")
const ALLOY := Color("8291b4")
const CHROME := Color("bdc9dc")
const SHELL := Color("fff0d6")
const YELLOW := Color("ffb71c")
const ORANGE := Color("ff7b26")
const MINT := Color("2cffe9")
const LAMP := Color("ffffae")
const TEAL := Color("087780")
const CRIMSON := Color("f2413b")


static func enamel(edge: bool = false) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("lacquer.gdshader")
	if edge:
		var stroke := ShaderMaterial.new()
		stroke.shader = preload("ink.gdshader")
		mat.next_pass = stroke
	return mat


static func mount(
	parent: Node3D, model: Mesh, mat: Material, at: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	obj.mesh = model
	obj.material_override = mat
	parent.add_child(obj)
	obj.position = at
	return obj


func drum(p: Vector3, r: float, h: float, tone: Color, axes: Basis = Basis.IDENTITY) -> void:
	if r < .021 or r > .114:
		super.drum(p, r, h, tone, axes)
		return
	var path := PackedVector2Array()
	var steps := 32 if r > .046 else 16
	for i: int in steps:
		var theta := TAU * (i + .5) / steps
		@warning_ignore("return_value_discarded")
		path.append(Vector2(sin(theta), cos(theta)) * r)
	var bevel := minf(r * .079, h * .22)
	var scale := 1. - bevel / r
	_extrude(Transform3D(axes, p), path, h, Vector3(scale, bevel, scale), tone)


func panel(p: Vector3, w: Vector3, h: Vector3, tone: Color) -> void:
	_surface.set_color(tone.srgb_to_linear())
	var a := w * .5
	var b := h * .5
	_triangle(p - a - b, p + a - b, p + a + b)
	_triangle(p - a - b, p + a + b, p - a + b)


func hoop(
	p: Vector3, radius: float, thickness: float, tone: Color, axes: Basis = Basis.IDENTITY
) -> void:
	var basis := axes
	const STEPS := 24
	for i: int in STEPS:
		var next := basis * Basis(Vector3.UP, TAU / STEPS)
		for j: int in 8:
			var a := Vector3(0, sin(j * TAU / 8.), cos(j * TAU / 8.)) * thickness
			var b := Vector3(0, sin((j + 1) * TAU / 8.), cos((j + 1) * TAU / 8.)) * thickness
			a.z += radius
			b.z += radius
			_surface.set_color(tone.srgb_to_linear())
			_triangle(p + basis * a, p + next * a, p + next * b)
			_triangle(p + basis * a, p + next * b, p + basis * b)
		basis = next


func hex_head(p: Vector3, r: float, axes: Basis = Basis.IDENTITY) -> void:
	drum(p, r, r * .49, SLATE, axes)
	drum(p + axes.y * r * .26, r * .52, r * .2, NAVY, axes)
