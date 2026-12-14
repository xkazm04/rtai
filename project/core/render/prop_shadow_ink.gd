class_name PropShadowInk
extends RefCounted
## n39 gfx (--look-n39): a standing prop's cast shadow as pen work, drawn as plain geometry INTO
## the floor's own canvas item (a light ink tint, then world-locked 45-degree strokes clipped to
## the shadow's outline), under the props that are drawn after it. The poster's props all stand
## on short hatched shadows thrown down-right; the gauntlet's cover had none and the arena's were
## flat grey slabs. No material and no extra canvas item: the floor is redrawn only when it
## changes, so a frame pays nothing, and on the world canvas the print inks the strokes like any
## drawn hatch (the family of cast_shadow.gdshader and contact_hatch.gdshader). Render only.

## World px between strokes (32 px/m: 14 cm), the contact hatch's period.
const PERIOD_PX: float = 4.5
const STROKE_PX: float = 1.5
const TINT: Color = Color(0.09, 0.075, 0.106, 0.2)
const STROKE: Color = Color(0.09, 0.075, 0.106, 0.78)
## The pen lifts: a stroke starts and ends up to this many px short, and a long one is broken.
const LIFT_PX: float = 2.5
const LONG_PX: float = 14.0
## The share of strokes the pen skips altogether.
const SKIP: float = 0.07
const DIAG: float = 0.70710678
## How many boxes' strokes are kept (inked()) before the keep is emptied and refilled.
const KEEP_MAX: int = 512

static var _kept: Dictionary[String, Array] = {}


## d40 gfx: every box's shadow at once (`boxes[i]` thrown by `offs[i]`): all the tints as ONE
## triangle array and all the strokes as ONE multiline. Box by box, each tint and each stroke run
## was its own draw call (the n39 look's +82 draws in the King arena). False when the look is off.
static func sweep_all(
	ci: CanvasItem, boxes: Array[PackedVector2Array], offs: PackedVector2Array
) -> bool:
	if not LookN39.on():
		return false
	var b: Array = batch(boxes, offs)
	var pts: PackedVector2Array = b[0]
	var idx: PackedInt32Array = b[1]
	var runs: PackedVector2Array = b[2]
	if not idx.is_empty():
		var tint: PackedColorArray = PackedColorArray([TINT])
		RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), idx, pts, tint)
	if runs.size() >= 2:
		ci.draw_multiline(runs, STROKE, STROKE_PX)
	return true


## The four corners of a box standing on `r` (canvas px), as sweep_all takes them.
static func corners_of(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array(
		[r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	)


## [points, triangle indices, stroke pairs] of all the boxes' shadows: each convex hull as a fan
## from its first corner, the strokes one after another.
static func batch(boxes: Array[PackedVector2Array], offs: PackedVector2Array) -> Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var idx: PackedInt32Array = PackedInt32Array()
	var runs: PackedVector2Array = PackedVector2Array()
	for i: int in boxes.size():
		var ink: Array = inked(boxes[i], offs[i])
		var hull: PackedVector2Array = ink[0]
		if hull.size() < 3:
			continue
		var base: int = pts.size()
		pts.append_array(hull)
		for k: int in range(1, hull.size() - 1):
			idx.append_array(PackedInt32Array([base, base + k, base + k + 1]))
		var strokes_of: PackedVector2Array = ink[1]
		runs.append_array(strokes_of)
	return [pts, idx, runs]


## d40 gfx: [hull, strokes] of the box on `corners` thrown by `off`, built once and kept. A held
## floor redraws on every frame of the combined view's pitch ease; rebuilding every prop's strokes
## there was ~20 ms a frame in the King duel (the n39 look's arena p99, 10.9 -> 24.9 ms).
static func inked(corners: PackedVector2Array, off: Vector2) -> Array:
	var key: String = "%s%s" % [corners, off]
	var hit: Array = _kept.get(key, [])
	if not hit.is_empty():
		return hit
	var hull: PackedVector2Array = hull_of(corners, off)
	hit = [hull, strokes(hull) if hull.size() >= 3 else PackedVector2Array()]
	if _kept.size() >= KEEP_MAX:  # the gauntlet's street rolls on: old blocks' shadows go
		_kept.clear()
	_kept[key] = hit
	return hit


## The outline of the footprint swept by `off` (convex, open: no repeated end point).
static func hull_of(corners: PackedVector2Array, off: Vector2) -> PackedVector2Array:
	var pts: PackedVector2Array = corners.duplicate()
	for c: Vector2 in corners:
		@warning_ignore("return_value_discarded")
		pts.append(c + off)
	var hull: PackedVector2Array = Geometry2D.convex_hull(pts)
	if hull.size() > 1:
		hull.remove_at(hull.size() - 1)
	return hull


## The pen strokes inside `hull` as point pairs: rows PERIOD_PX apart across the 45-degree
## diagonal, locked to the canvas origin (two shadows that touch share their rows), each row
## clipped to the outline, shortened and broken by a hash of its row (no RNG).
static func strokes(hull: PackedVector2Array) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var across: Vector2 = Vector2(INF, -INF)
	var along: Vector2 = Vector2(INF, -INF)
	for p: Vector2 in hull:
		var c: float = (p.x + p.y) * DIAG
		var a: float = (p.x - p.y) * DIAG
		across = Vector2(minf(across.x, c), maxf(across.y, c))
		along = Vector2(minf(along.x, a), maxf(along.y, a))
	for n: int in range(ceili(across.x / PERIOD_PX), floori(across.y / PERIOD_PX) + 1):
		var base: Vector2 = Vector2(DIAG, DIAG) * (n * PERIOD_PX)
		var line: PackedVector2Array = PackedVector2Array(
			[
				base + Vector2(DIAG, -DIAG) * (along.x - 1.0),
				base + Vector2(DIAG, -DIAG) * (along.y + 1.0)
			]
		)
		for run: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(line, hull):
			if run.size() >= 2:
				_pen(out, run[0], run[run.size() - 1], n)
	return out


## One row's run a -> b as the pen drew it: skipped, shortened, or broken in two.
static func _pen(out: PackedVector2Array, a: Vector2, b: Vector2, row: int) -> void:
	if unit(row, 1) < SKIP:
		return
	var length: float = a.distance_to(b)
	var dir: Vector2 = (b - a) / maxf(length, 0.001)
	var from: float = unit(row, 2) * LIFT_PX
	var to: float = length - unit(row, 3) * LIFT_PX
	if to - from < 1.5:
		return
	if to - from < LONG_PX:
		_pair(out, a + dir * from, a + dir * to)
		return
	var cut: float = lerpf(from, to, 0.3 + 0.4 * unit(row, 4))
	_pair(out, a + dir * from, a + dir * (cut - LIFT_PX * 0.5))
	_pair(out, a + dir * (cut + LIFT_PX * 0.5), a + dir * to)


static func _pair(out: PackedVector2Array, a: Vector2, b: Vector2) -> void:
	@warning_ignore("return_value_discarded")
	out.append(a)
	@warning_ignore("return_value_discarded")
	out.append(b)


## A fixed value in 0..1 for stroke row `row` and channel `k`.
static func unit(row: int, k: int) -> float:
	return fposmod(sin(row * 12.9898 + k * 78.233) * 43758.5453, 1.0)
