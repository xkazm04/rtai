class_name DrawSink
extends RefCounted
## n34 chores C4: the three canvas calls a view's mark code makes (line, circle, polyline), behind
## one object, so a test can swap in a recorder (tests/support/draw_recorder.gd) and read the calls:
## headless draws nothing, so a CanvasItem cannot be read back. `of(canvas)` forwards to the real
## CanvasItem; `custom` runs a draw helper that wants the canvas itself (a recorder only logs it).

var _canvas: CanvasItem


static func of(canvas: CanvasItem) -> DrawSink:
	var sink: DrawSink = DrawSink.new()
	sink._canvas = canvas
	return sink


func line(from: Vector2, to: Vector2, color: Color, width: float, aa: bool = false) -> void:
	_canvas.draw_line(from, to, color, width, aa)


func circle(at: Vector2, radius: float, color: Color) -> void:
	_canvas.draw_circle(at, radius, color)


func polygon(points: PackedVector2Array, color: Color) -> void:
	_canvas.draw_colored_polygon(points, color)


func polyline(points: PackedVector2Array, color: Color, width: float, aa: bool = false) -> void:
	_canvas.draw_polyline(points, color, width, aa)


## `name` and `args` describe the call to a log; `run` draws it (given the CanvasItem).
func custom(_name: StringName, _args: Array, run: Callable) -> void:
	run.call(_canvas)
