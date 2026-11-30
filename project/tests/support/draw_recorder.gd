class_name DrawRecorder
extends DrawSink
## n34 chores C4: a DrawSink that keeps every call as an Op (kind line / circle / polyline /
## custom, in draw order) instead of drawing, so a test can pin a mark's geometry and colours.


class Op:
	extends RefCounted
	var kind: StringName = &""
	var from: Vector2 = Vector2.ZERO
	var to: Vector2 = Vector2.ZERO
	var at: Vector2 = Vector2.ZERO
	var radius: float = 0.0
	var width: float = 0.0
	var color: Color = Color.BLACK
	var aa: bool = false
	var points: PackedVector2Array = PackedVector2Array()
	var name: StringName = &""
	var args: Array = []


var ops: Array[Op] = []


func line(from: Vector2, to: Vector2, color: Color, width: float, aa: bool = false) -> void:
	var op: Op = _op(&"line", color)
	op.from = from
	op.to = to
	op.width = width
	op.aa = aa


func circle(at: Vector2, radius: float, color: Color) -> void:
	var op: Op = _op(&"circle", color)
	op.at = at
	op.radius = radius


func polyline(points: PackedVector2Array, color: Color, width: float, aa: bool = false) -> void:
	var op: Op = _op(&"polyline", color)
	op.points = points
	op.width = width
	op.aa = aa


func custom(name: StringName, args: Array, _run: Callable) -> void:
	var op: Op = _op(&"custom", Color.BLACK)
	op.name = name
	op.args = args


## The ops of one kind, in draw order.
func of_kind(kind: StringName) -> Array[Op]:
	var out: Array[Op] = []
	for op: Op in ops:
		if op.kind == kind:
			out.append(op)
	return out


func _op(kind: StringName, color: Color) -> Op:
	var op: Op = Op.new()
	op.kind = kind
	op.color = color
	ops.append(op)
	return op
