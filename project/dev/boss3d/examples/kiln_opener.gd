extends RefCounted
## A cutout view of the same round fire door, flues and stamping dies.
const SOOT := Color("160f20")
const IRON := Color("4e4656")
const STEEL := Color("b89b8c")
const GOLD := Color("ffb125")
const BAKED := Color("8b3229")
const RED := Color("df491d")
const LEMON := Color("fff891")
const SHADOW := Color(.03, .018, .052, .56)

## Keep antialiased strokes close to one screen pixel at the handoff.
const UNIT: float = 48.
var _canvas: Node2D


func draw(canvas: Node2D, t: float) -> void:
	_canvas = canvas
	_canvas.draw_circle(Vector2(0, .35) * UNIT, 1.6 * UNIT, SHADOW, true, -1., true)
	for s: float in [-1., 1.]:
		_arm(s, t)
	_plate(Vector2(0, .03), Vector2(2.84, 2.38), .53, SOOT)
	_plate(Vector2(0, -.06), Vector2(2.68, 2.09), .47, RED)
	_plate(Vector2(0, -.56), Vector2(2.18, .74), .17, BAKED)
	for i: int in 5:
		_plate(Vector2((i - 2) * .24, -.67), Vector2(.154, .36), .036, SOOT)
	for s: float in [-1., 1.]:
		_stack(Vector2(s * .88, -.80 + .041 * sin(t * 7. * s)), t)
		_plate(Vector2(s * 1.14, .28), Vector2(.218, 1.05), .09, BAKED)
		_disk(Vector2(s * 1.14, .48), .078, STEEL)
	_plate(Vector2(0, 1.094), Vector2(1.54, .433), .13, SOOT)
	for i: int in 7:
		_plate(Vector2((i - 3) * .188, 1.129), Vector2(.119, .237), .028, GOLD)
	_port(t)
	for s: float in [-1., 1.]:
		var tip := Vector2(s * .88, -.332)
		_line(tip, Vector2(s * .093, -.16), SOOT, .198)
		_line(tip, Vector2(s * .093, -.16), RED, .105)


func _arm(s: float, t: float) -> void:
	var p := Vector2(s * 3., 1.04 + .045 * s * sin(t * 3.1))
	_plate(p + Vector2.DOWN * .22, Vector2(1.77, 1.68), .31, SHADOW)
	var joint := Vector2(s * 2.88, .42)
	var peg := Vector2(s * 1.1, .07)
	_line(peg, joint, SOOT, .92)
	_line(peg, joint, RED, .71)
	for j: float in [-1., 1.]:
		var edge := Vector2(0, j * .212)
		_line(peg + edge, joint + edge, IRON, .212)
		_line(peg + edge, joint + edge, STEEL, .096)
	_plate(p, Vector2(1.72, 1.71), .24, SOOT)
	_plate(p, Vector2(1.54, 1.55), .20, BAKED)
	_plate(p + Vector2(0, .416), Vector2(1.39, .38), .047, GOLD)
	for i: int in 4:
		var stripe := p + Vector2((i - 1.5) * .298, .415)
		var bar := Vector2(.078, -.151)
		_line(stripe - bar, stripe + bar, SOOT, .129)
	for j: float in [-1., 1.]:
		var rod := p + Vector2(j * .396, .022)
		_line(rod, rod + Vector2.UP * .57, SOOT, .24)
		_line(rod, rod + Vector2.UP * .57, STEEL, .129)
	_plate(joint, Vector2(1.49, 1.16), .23, RED)
	_disk(joint, .413, IRON)
	_disk(joint, .291, STEEL)
	_disk(joint, .235, GOLD)
	var needle: Vector2 = Vector2.UP.rotated(-1.07 + .44 * sin(3.1 * t) * s)
	_line(joint, joint + .2 * needle, SOOT, .073)
	_disk(joint, .058, IRON)
	for j: float in [-1., 1.]:
		_disk(joint + Vector2(j * .512, -.217), .076, STEEL)


func _stack(p: Vector2, t: float) -> void:
	_disk(p, .476, SOOT)
	_disk(p, .406, STEEL)
	_disk(p, .337, IRON)
	_disk(p, .26, SOOT)
	_disk(p, .18 + .024 * sin(t * 9.), RED)
	_disk(p, .08, GOLD)


func _port(t: float) -> void:
	var p := Vector2(0, .231)
	_disk(p, .846, SOOT)
	_disk(p, .739, STEEL)
	_disk(p, .574, SOOT)
	for i: int in 10:
		var v: Vector2 = Vector2.RIGHT.rotated(TAU * i / 10.)
		_disk(p + .661 * v, .062, IRON)
	_disk(p, .49, RED)
	_disk(p, .394 + .029 * sin(7. * t), LEMON)
	_disk(p, .198, SOOT)
	_disk(p, .119, GOLD)
	_canvas.draw_circle((p + Vector2(-.031, -.032)) * UNIT, .079 * UNIT, LEMON, true, -1., true)


func _line(a: Vector2, b: Vector2, tone: Color, width: float) -> void:
	_canvas.draw_line(a * UNIT, b * UNIT, tone, width * UNIT, true)


func _disk(at: Vector2, radius: float, tone: Color) -> void:
	_canvas.draw_circle(at * UNIT, radius * UNIT, tone, true, -1., true)
	_canvas.draw_arc(at * UNIT, radius * UNIT, 0., TAU, 32, SOOT, .043 * UNIT, true)


func _plate(at: Vector2, size: Vector2, b: float, tone: Color) -> void:
	var x: float = size.x * .5
	var y: float = size.y * .5
	var corners := PackedVector2Array(
		[
			at + Vector2(x - b, y),
			at + Vector2(x, y - b),
			at + Vector2(x, -y + b),
			at + Vector2(x - b, -y),
			at + Vector2(-x + b, -y),
			at + Vector2(-x, -y + b),
			at + Vector2(-x, y - b),
			at + Vector2(-x + b, y)
		]
	)
	for i: int in corners.size():
		corners[i] *= UNIT
	_canvas.draw_colored_polygon(corners, tone)
	@warning_ignore("return_value_discarded")
	corners.append(corners[0])
	_canvas.draw_polyline(corners, SOOT, minf(.067, b) * UNIT, true)
	if b > .08:
		_canvas.draw_line(corners[3], corners[4], Color(1., .79, .45, .69), .042 * UNIT, true)
