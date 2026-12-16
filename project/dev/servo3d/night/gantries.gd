class_name DispatchGantries
extends RefCounted
## Assemble the far sorting viaduct, cargo and floodlight trusses in a single draw.
const METAL: Color = Color(.075, .083, .11, .0)
const PAINT: Color = Color(.56, .23, .036, .0)
const BULB: Color = Color(1., .34, .058, .83)
const LENS: Color = Color(1., .32, .054, 1.)
const MARK: Color = Color(1., .012, .003, .98)

var _frames: Array[Transform3D] = []
var _colors: Array[Color] = []
var _frame: Transform3D


func build() -> MultiMeshInstance3D:
	for i: int in 48:
		var turn: Basis = Basis(Vector3.UP, TAU * i / 48.)
		_frame = Transform3D(turn, turn * Vector3(0, 0, -38))
		_viaduct(i)
		_frame = Transform3D(turn, turn * Vector3(0, 0, -22))
		_curb(i)
	for i: int in 4:
		var turn: Basis = Basis(Vector3.UP, TAU * (i + .65) / 4.)
		_frame = Transform3D(turn, turn * Vector3(0, 0, -22))
		_truss()
		for j: int in 3:
			_crate(Vector3(-2.9 + j * 1.63, .65, -1.7))
		_crate(Vector3(-2.9, 1.94, -1.7))
	var mesh: MultiMesh = MultiMesh.new()
	mesh.transform_format = MultiMesh.TRANSFORM_3D
	mesh.use_colors = true
	mesh.mesh = BoxMesh.new()
	mesh.instance_count = _frames.size()
	for i: int in _frames.size():
		mesh.set_instance_transform(i, _frames[i])
		mesh.set_instance_color(i, _colors[i])
	var batch: MultiMeshInstance3D = MultiMeshInstance3D.new()
	batch.multimesh = mesh
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = preload("res://dev/servo3d/night/structure.gdshader")
	batch.material_override = material
	return batch


func _box(p: Vector3, size: Vector3, tone: Color = METAL, rot: Basis = Basis.IDENTITY) -> void:
	_frames.append(_frame * Transform3D(rot * Basis.from_scale(size), p))
	_colors.append(tone)


func _curb(i: int) -> void:
	_box(Vector3(0, .14, 1.), Vector3(2.94, .28, .35))
	_box(Vector3(0, .91, 1.), Vector3(2.94, .059, .059))
	_box(Vector3(0, .58, 1.), Vector3(2.94, .026, .026))
	_box(Vector3(1.33, .58, 1.), Vector3(.06, .68, .06))
	if i % 2 == 1:
		_box(Vector3(0, .54, 1.), Vector3(.27, 1.08, .32), PAINT)
		_box(Vector3(0, 1.07, 1.), Vector3(.19, .14, .27), BULB)
	if i % 5 == 0 or i % 7 == 1:
		_crate(Vector3(0, .64, 0))
		_crate(Vector3(-1.6, .64, -1.6))
		_crate(Vector3(0, .64, -1.6))
		_crate(Vector3(0, 1.93, -1.6))


func _viaduct(i: int) -> void:
	_box(Vector3(0, 4.35, 0), Vector3(5.2, .71, 2.4))
	_box(Vector3(0, 4.98, 1.), Vector3(5.2, .086, .084))
	_box(Vector3(0, 5.47, 1.), Vector3(5.2, .067, .067))
	_box(Vector3(0, 4.93, 1.), Vector3(.096, 1.18, .096))
	_box(Vector3(0, 3.8, 0), Vector3(5.2, .36, .83))
	for j: int in 4:
		_box(Vector3(-1.9 + j * 1.24, 4.36, 1.22), Vector3(.09, .87, .13))
		_box(Vector3(-1.9 + j * 1.24, 4.94, 1.01), Vector3(.042, 1.16, .06))
		var slant: Basis = Basis(Vector3.FORWARD, .92 if j % 2 == 0 else -.92)
		_box(Vector3(-1.34 + j * 1.24, 4.36, 1.23), Vector3(.065, 1.41, .085), METAL, slant)
	for y: float in [3.87, 4.77]:
		_box(Vector3(0, y, 1.23), Vector3(5.1, .12, .19))
	if i % 2 == 0:
		_box(Vector3(0, 4.35, 1.354), Vector3(.89, .087, .034), BULB)
		for s: float in [-1., 1.]:
			_box(Vector3(s * .64, 4.35, 1.354), Vector3(.15, .087, .034), BULB)
			_box(Vector3(s * 1.79, 3.98, .97), Vector3(.15, .26, .59), PAINT)
		_box(Vector3(0, .81, .56), Vector3(.84, 6.1, .8))
		_box(Vector3(0, 3.19, .56), Vector3(3.47, .69, 1.14))
		for s: float in [-1., 1.]:
			var support: Basis = Basis(Vector3.FORWARD, s * .78)
			_box(Vector3(s * .87, 2.4, .61), Vector3(.27, 2.12, .51), METAL, support)
			_box(Vector3(s * .58, .64, .92), Vector3(.12, 5.1, .21))
	if i % 6 == 3:
		_box(Vector3(0, 5.93, 0), Vector3(.076, 2.7, .076))
		_box(Vector3(0, 7.33, 0), Vector3(.211, .22, .21), MARK)


func _truss() -> void:
	for s: float in [-1., 1.]:
		_box(Vector3(.402 * s, 4.5, 0), Vector3(.115, 9., .17))
		_box(Vector3(.402 * s, 4.5, -.69), Vector3(.115, 9., .17))
		for y: int in 8:
			var spin: Basis = Basis(Vector3.RIGHT, .65 if y % 2 == 0 else -.65)
			_box(Vector3(.402 * s, y + .5, -.345), Vector3(.05, 1.2, .07), METAL, spin)
	for y: int in 8:
		var spin: Basis = Basis(Vector3.FORWARD, .68 if y % 2 == 0 else -.68)
		_box(Vector3(0, y + .5, 0), Vector3(.085, 1.26, .106), METAL, spin)
		_box(Vector3(0, y + .5, -.69), Vector3(.085, 1.26, .106), METAL, spin)
		_box(Vector3(0, y, 0), Vector3(.86, .06, .12))
	var pitch: Basis = Basis(Vector3.RIGHT, .42)
	var crown: Vector3 = Vector3(0, 9., .18)
	_box(crown, Vector3(3.31, 1.84, .37), METAL, pitch)
	for x: int in 6:
		for y: int in 3:
			var p: Vector3 = crown + pitch * Vector3((x - 2.5) * .54, (y - 1) * .59, .23)
			_box(p, Vector3(.474, .497, .14), METAL, pitch)
			_box(p + pitch.z * .081, Vector3(.393, .408, .045), LENS, pitch)
	for s: float in [-1., 1.]:
		_box(crown + pitch.y * s * .89, Vector3(3.48, .06, .65), METAL, pitch)
		_box(crown + pitch.x * s * 1.64, Vector3(.07, 1.85, .57), METAL, pitch)
		_box(Vector3(s * .86, 7.85, -.35), Vector3(.126, .54, .91))
	_box(Vector3(0, 7.68, -.34), Vector3(2.16, .11, 1.08))


func _crate(p: Vector3) -> void:
	_box(p, Vector3(1.52, 1.19, 1.25), Color(.19, .139, .11, 0))
	for s: float in [-1., 1.]:
		_box(p + Vector3(.41 * s, 0, 0), Vector3(.086, 1.28, 1.29), PAINT)
		_box(p + Vector3(0, .54 * s, 0), Vector3(1.54, .064, 1.31))
		_box(p + Vector3(.724 * s, 0, 0), Vector3(.066, 1.23, 1.3))
	_box(p + Vector3(.14, .09, .63), Vector3(.27, .19, .01), Color(.86, .81, .66, 0))
