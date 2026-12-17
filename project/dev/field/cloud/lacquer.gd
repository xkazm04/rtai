extends RefCounted
## Cut vinyl in screen space. A shaded panel, continuous fine rim and
## lower drop lip all use the same corners. Slopes describe horizontal
## movement per pixel of height, so hover and artwork share coordinates.

const DEEP := Color("070d24")
const ICE := Color("c8fbff")
var _c: CanvasItem


func _init(canvas: CanvasItem) -> void:
	_c = canvas


func path(r: Rect2, slope: float) -> PackedVector2Array:
	var drift := Vector2(r.size.y * slope, 0.)
	return PackedVector2Array(
		[
			r.position + drift,
			Vector2(r.end.x, r.position.y),
			r.end - drift,
			Vector2(r.position.x, r.end.y)
		]
	)


func glaze(r: Rect2, left: Color, right: Color, slope: float = .46) -> void:
	var shades := PackedColorArray([left, right, right.darkened(.24), left.darkened(.125)])
	_c.draw_polygon(path(r, slope), shades)


func rim(r: Rect2, tone: Color, weight: float = 1., slope: float = .46) -> void:
	var line := path(r, slope)
	@warning_ignore("return_value_discarded")
	line.append(line[0])
	_c.draw_polyline(line, tone, weight, true)


func plate(r: Rect2, tone: Color, edge: Color, slope: float) -> void:
	var cast := Rect2(r.position + Vector2(-2, 4), r.size)
	_c.draw_colored_polygon(path(cast.grow(2.), slope), Color(DEEP, .84))
	rim(r.grow(1.), DEEP, 3., slope)
	var cap: Color = tone.lerp(edge, .127)
	glaze(r, cap, tone, slope)
	var strip := Rect2(
		r.position + Vector2(slope * r.size.y * .91, 1.),
		Vector2(r.size.x - slope * r.size.y * .91, r.size.y * .093)
	)
	glaze(strip, Color(edge, .29), Color(edge, .04), slope)
	rim(r, edge, 2., slope)


func shine(r: Rect2, edge: Color, slope: float = .46) -> void:
	rim(r.grow(2.), Color(edge, .103), 11., slope)
	rim(r.grow(1.), Color(edge, .194), 7., slope)
	rim(r, Color(edge, .427), 4., slope)
	rim(r, ICE, 1.74, slope)


func meter(p: Vector2, length: float, height: float, value: float, tone: Color) -> void:
	var size := Vector2(length, height)
	var r := Rect2(p, size)
	glaze(r.grow(1.), DEEP, Color("282e4c"))
	rim(r.grow(1.), Color("6b80ac"), .88)
	if value <= 0.:
		return
	r.size.x = (length - height * .46) * minf(1., value) + height * .46
	glaze(r, tone.darkened(.077), tone.lightened(.18))
	var offset := Vector2(height * .46, 1.)
	_c.draw_line(p + offset, Vector2(r.end.x, p.y + 1.), Color(ICE, .48), 1.2, true)
	var end := Vector2(r.end.x, p.y)
	_c.draw_line(end, r.end - offset, Color(ICE, .85), 1.3, true)


func dial(center: Vector2, tone: Color, f: float) -> void:
	_c.draw_circle(center, 52, DEEP, true, -1., true)
	_c.draw_circle(center, 49, Color("22395d"), true, -1., true)
	_c.draw_circle(center, 36, Color("111934"), true, -1., true)
	for i: int in 12:
		var r: Vector2 = Vector2.RIGHT.rotated(i * TAU / 12.)
		_c.draw_line(center + r * 43., center + r * 48., tone, 2., true)
	_c.draw_arc(center, 39., 0, TAU, 64, ICE, 2.38, true)
	_c.draw_arc(center, 50., -PI * .5, TAU * clampf(f, 0., 1.) - PI * .5, 72, tone, 3.8, true)


func crosshair(q: Vector2, tint: Color) -> void:
	var x := Vector2(12., 0)
	var y := Vector2(0, 12.)
	_c.draw_polyline(PackedVector2Array([q - x, q - y, q + x, q + y, q - x]), DEEP, 6., true)
	_c.draw_polyline(PackedVector2Array([q - x, q - y, q + x, q + y, q - x]), tint, 2.64, true)
	_c.draw_circle(q, 4.4, DEEP, true, -1., true)
	_c.draw_circle(q, 3., ICE, true, -1., true)
