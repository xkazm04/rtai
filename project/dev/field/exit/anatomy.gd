extends "res://dev/field/exit/loft.gd"
## Performers use elliptical cross sections. Each row gives the Y coordinate,
## left and right radius, depth and forward offset in metres.
const SKIN: Array[Color] = [Color("c27d56"), Color("89442e"), Color("ce937c")]
const CLOTH: Array[Color] = [Color("25243f"), Color("f49e18"), Color("e4dcc7")]
const PINK := Color("fb176d")
const ACID := Color("89ffe1")
const BOOT := Color("211627")
const TIE := Color("b21132")


func _init() -> void:
	super()
	coat(Finish.PAINT)


func cut(sections: Array[Vector4], tint: Color, sides: int = 12) -> void:
	var shape: Array[PackedVector3Array] = []
	for row: Vector4 in sections:
		var rim := PackedVector3Array()
		for j: int in sides:
			var a: float = j * TAU / sides
			var p := Vector3(row.y * sin(a), row.x, row.z * cos(a) + row.w)
			@warning_ignore("return_value_discarded")
			rim.append(p)
		shape.append(rim)
	skin(shape, tint, true)


func oval_band(y: float, base: Vector2, height: float, tint: Color) -> void:
	var a: float = y - height * .5
	var b: float = y + height * .5
	var x: float = base.x
	var z: float = base.y
	cut(
		[
			Vector4(a, x * .91, z * .91, 0),
			Vector4(a + .003, x, z, 0),
			Vector4(b - .003, x, z, 0),
			Vector4(b, x * .91, z * .91, 0)
		],
		tint
	)


func thread(a: Vector3, b: Vector3, width: float, tone: Color, segments: int = 7) -> void:
	var rot := Basis(Quaternion(Vector3.UP, a.direction_to(b)))
	oval((a + b) * .5, Vector3(width, a.distance_to(b) * .58, width), tone, segments, rot)


func quill(root: Vector3, aim: Vector3, width: float, hue: Color) -> void:
	var rot := Basis(Quaternion(Vector3.UP, aim.normalized()))
	var sweep := Vector3(0, 0, -.076)
	var rim: Array[PackedVector3Array] = []
	for i: int in 8:
		var t: float = i / 7.
		var at: Vector3 = root + aim * t + sweep * t * t
		var leaf: float = width * pow(.013 + sin(t * 3.137), .74)
		var chord: Vector3 = Vector3.BACK * leaf * .377
		rim.append(
			PackedVector3Array([at - rot.x * leaf, at + chord, at + rot.x * leaf, at - chord])
		)
	skin(rim, hue, true)
	pipe(
		PackedVector3Array([root, root + aim * .48 + sweep * .14, root + aim * .91 + sweep * .83]),
		.0086,
		hue.lightened(.47),
		5
	)
