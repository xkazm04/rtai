class_name DentTyrePrint
extends RefCounted
## The four curves share a single pass through the original scuff texture.
## The grooves along the lit shoulders get one ink pass over all four.

const PPM: float = SimConst.PX_PER_M
const INK: Color = Color(0.09, 0.08, 0.07)

var paths: Array[PackedVector2Array] = []
var indices: PackedInt32Array = []
var vertices: PackedVector2Array = []
var texture_uv: PackedVector2Array = []
var grooves: PackedVector2Array = []


func draw(host: Node2D) -> void:
	for path: PackedVector2Array in paths:
		host.draw_polyline(path, Color(INK, 0.96), PPM * 0.36, true)
	RenderingServer.canvas_item_add_triangle_array(
		host.get_canvas_item(),
		indices,
		vertices,
		[Color.WHITE],
		texture_uv,
		PackedInt32Array(),
		PackedFloat32Array(),
		DentDropMarks.SCUFF.get_rid()
	)
	host.draw_multiline(grooves, Color(INK, 0.86), 2.2, true)


## Roll one piece of the original stop scuff around the curve. A half
## pixel overlap along the pull keeps the ink together on a tight turn.
func scrape(a: Vector2, b: Vector2, start: float, stop: float) -> void:
	var along: Vector2 = a.direction_to(b)
	var out: Vector2 = along.orthogonal() * PPM
	var n: Vector2 = out * (0.25 - 0.08 * start)
	var m: Vector2 = out * (0.25 - 0.08 * stop)
	var from: Vector2 = a - along * 0.65
	var to: Vector2 = b + along * 0.65
	var pts: PackedVector2Array = [from - n, to - m, to + m, from + n]
	var uv: PackedVector2Array = [
		Vector2(start, 0.13), Vector2(stop, 0.13), Vector2(stop, 0.86), Vector2(start, 0.86)
	]
	var i: int = vertices.size()
	@warning_ignore("return_value_discarded")
	indices.append_array(PackedInt32Array([i, i + 1, i + 2, i, i + 2, i + 3]))
	vertices.append_array(pts)
	texture_uv.append_array(uv)
	@warning_ignore("return_value_discarded")
	grooves.append(from - n * 0.51)
	@warning_ignore("return_value_discarded")
	grooves.append(to - m * 0.51)
