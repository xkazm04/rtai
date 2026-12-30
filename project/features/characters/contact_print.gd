class_name ContactPrint
extends RefCounted
## n45: the eight rings of a contact shadow (RigCastShadows.CONTACT_RINGS) as one shape. The same
## points, triangles, inks and order as eight draw_colored_polygon calls, so the same pixels
## (test_contact_print.gd); but the ellipse is cut into triangles once for the whole game, and the
## graphics card gets one small buffer a body instead of eight, each of them every frame.

## Radii kept ready: a standing body's hardly changes.
const KEEP: int = 64

static var _unit: PackedVector2Array = PackedVector2Array()
static var _cuts: PackedInt32Array = PackedInt32Array()
static var _inks: PackedColorArray = PackedColorArray()
static var _sized: Dictionary[float, PackedVector2Array] = {}


## Draws the rings round the item's present draw origin; `alpha` thins every ring.
static func draw(ci: CanvasItem, r: float, alpha: float = 1.0) -> void:
	if r <= 0.0:
		return
	var points: PackedVector2Array = rings(r)
	var tint: PackedColorArray = _inks if alpha == 1.0 else inks(alpha)
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _cuts, points, tint)


## Every ring's outline at radius `r`, one after the other.
static func rings(r: float) -> PackedVector2Array:
	if _unit.is_empty():
		_cut()
	if _sized.has(r):
		return _sized[r]
	var out: PackedVector2Array = PackedVector2Array()
	for ring: Vector2 in RigCastShadows.CONTACT_RINGS:
		var k: float = r * ring.x
		out.append_array(Transform2D(Vector2(k, 0.0), Vector2(0.0, k), Vector2.ZERO) * _unit)
	if _sized.size() >= KEEP:
		_sized.clear()
	_sized[r] = out
	return out


## One ink a point.
static func inks(alpha: float) -> PackedColorArray:
	var out: PackedColorArray = PackedColorArray()
	var ring_inks: PackedColorArray = PackedColorArray()
	@warning_ignore("return_value_discarded")
	ring_inks.resize(RigCastShadows.CONTACT_POINTS)
	for ring: Vector2 in RigCastShadows.CONTACT_RINGS:
		ring_inks.fill(Color(RigCastShadows.SHADOW, ring.y * alpha))
		out.append_array(ring_inks)
	return out


## The triangles of every ring, as the engine cuts one ellipse.
static func cuts() -> PackedInt32Array:
	if _unit.is_empty():
		_cut()
	return _cuts


static func _cut() -> void:
	_unit = RigCastShadows.contact_ellipse(Vector2.ZERO, 1.0)
	_inks = inks(1.0)
	var one: PackedInt32Array = Geometry2D.triangulate_polygon(
		RigCastShadows.contact_ellipse(Vector2.ZERO, 16.0)
	)
	for ring: int in RigCastShadows.CONTACT_RINGS.size():
		for i: int in one:
			@warning_ignore("return_value_discarded")
			_cuts.append(ring * RigCastShadows.CONTACT_POINTS + i)
