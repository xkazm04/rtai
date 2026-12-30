class_name DiscPrint
extends RefCounted
## n45: a stack of smooth discs round one centre as one shape. The same points, triangles, inks and
## order as that many antialiased draw_circle calls (the engine's canvas_item_add_ellipse, 4.7.2:
## a fan of 64 and a feather one unit and a quarter wide), so the same pixels
## (tests/unit/test_disc_print.gd); but the graphics card gets one buffer, not two a disc.

const SEGMENTS: int = 64
## The engine's FEATHER_SIZE: how far the soft rim reaches past the disc.
const FEATHER: float = 1.25
## Points a disc takes: the fan's rim, its centre, the feather's outer rim.
const POINTS: int = 2 * SEGMENTS + 3

static var _fan: PackedVector2Array = PackedVector2Array()
static var _rim: PackedVector2Array = PackedVector2Array()
## The triangles of a stack, by how many discs it holds.
static var _cuts: Dictionary[int, PackedInt32Array] = {}

var _points: PackedVector2Array = PackedVector2Array()
var _inks: PackedColorArray = PackedColorArray()
var _count: int = 0


## `radii` px, the first at the bottom, all in `ink`.
func add(radii: PackedFloat32Array, ink: Color) -> void:
	if _fan.is_empty():
		_unit()
	var one: PackedColorArray = PackedColorArray()
	@warning_ignore("return_value_discarded")
	one.resize(POINTS)
	one.fill(ink)
	var clear: Color = Color(ink, 0.0)
	for i: int in SEGMENTS + 1:
		one[SEGMENTS + 2 + i] = clear
	for r: float in radii:
		var major: float = maxf(0.0, r - FEATHER * 0.25)
		var border: float = FEATHER * (major if major < 0.5 else 1.0)
		_points.append_array(_sized(major) * _fan)
		_points.append_array(_sized(major + border) * _rim)
		_inks.append_array(one)
	_count += radii.size()


## Draws the stack at the item's present draw origin.
func draw(ci: CanvasItem) -> void:
	if _count == 0:
		return
	RenderingServer.canvas_item_add_triangle_array(
		ci.get_canvas_item(), cuts(_count), _points, _inks
	)


func points() -> PackedVector2Array:
	return _points


func inks() -> PackedColorArray:
	return _inks


## Each disc's fan, then its feather, one disc after the other: what lies over what stays.
static func cuts(count: int) -> PackedInt32Array:
	if _cuts.has(count):
		return _cuts[count]
	var out: PackedInt32Array = PackedInt32Array()
	for disc: int in count:
		var at: int = disc * POINTS
		var outer: int = at + SEGMENTS + 2
		for i: int in SEGMENTS:
			out.append_array([at + SEGMENTS + 1, at + i, at + i + 1])
		for i: int in SEGMENTS:
			out.append_array([at + i, outer + i, at + i + 1, outer + i, at + i + 1, outer + i + 1])
	_cuts[count] = out
	return out


static func _sized(r: float) -> Transform2D:
	return Transform2D(Vector2(r, 0.0), Vector2(0.0, r), Vector2.ZERO)


static func _unit() -> void:
	for i: int in SEGMENTS + 1:
		var a: float = i * TAU / SEGMENTS
		@warning_ignore("return_value_discarded")
		_rim.append(Vector2(cos(a), sin(a)))
	_fan = _rim.duplicate()
	@warning_ignore("return_value_discarded")
	_fan.append(Vector2.ZERO)
