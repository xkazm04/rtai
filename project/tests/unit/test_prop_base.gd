extends GutTest

const PX: float = 48.0
const BOX: Rect2 = Rect2(Vector2(2.0, 3.0), Vector2(2.0, 1.0))


func _bounds(pts: PackedVector2Array) -> Rect2:
	var r: Rect2 = Rect2(pts[0], Vector2.ZERO)
	for p: Vector2 in pts:
		r = r.expand(p)
	return r


func test_inner_fill_is_the_box_shrunk_by_half_the_rim() -> void:
	var s: Array[Dictionary] = PropBase.shapes(BOX)
	assert_eq(s.size(), 5)
	var pts: PackedVector2Array = s[0]["points"]
	assert_eq(pts.size(), 4)
	assert_almost_eq(pts[0], Vector2(2.15, 3.15) * PX, Vector2(0.01, 0.01))
	assert_almost_eq(pts[1], Vector2(3.85, 3.15) * PX, Vector2(0.01, 0.01))
	assert_almost_eq(pts[2], Vector2(3.85, 3.85) * PX, Vector2(0.01, 0.01))
	assert_almost_eq(pts[3], Vector2(2.15, 3.85) * PX, Vector2(0.01, 0.01))


func test_shade_sits_on_the_footprint_not_the_art() -> void:
	var all: Rect2 = Rect2()
	var first: bool = true
	for s: Dictionary in PropBase.shapes(BOX):
		var sp: PackedVector2Array = s["points"]
		var b: Rect2 = _bounds(sp)
		all = b if first else all.merge(b)
		first = false
	assert_almost_eq(all.position, Vector2(1.85, 2.85) * PX, Vector2(0.01, 0.01))
	assert_almost_eq(all.end, Vector2(4.15, 4.15) * PX, Vector2(0.01, 0.01))
	var fp: PackedVector2Array = PropBase.shapes(BOX)[0]["points"]
	var fill: Rect2 = _bounds(fp)
	assert_true(Rect2(BOX.position * PX, BOX.size * PX).encloses(fill))


func test_north_edge_is_lighter_than_south() -> void:
	var cols: PackedColorArray = PropBase.shapes(BOX)[0]["colors"]
	assert_almost_eq(cols[0].a, PropBase.TINT.a * PropBase.NORTH_SHARE, 0.001)
	assert_eq(cols[1].a, cols[0].a)
	assert_eq(cols[2], PropBase.TINT)
	assert_eq(cols[3], PropBase.TINT)
	assert_almost_eq(PropBase.TINT.a, 0.66, 0.0001)
	assert_almost_eq(PropBase.NORTH_SHARE, 0.45, 0.0001)


func test_rim_quads_fade_to_clear_outside() -> void:
	var s: Array[Dictionary] = PropBase.shapes(BOX)
	var north: Dictionary = s[1]
	var south: Dictionary = s[3]
	var n_pts: PackedVector2Array = north["points"]
	var n_cols: PackedColorArray = north["colors"]
	assert_almost_eq(n_pts[0], Vector2(2.15, 3.15) * PX, Vector2(0.01, 0.01))
	assert_almost_eq(n_pts[2], Vector2(4.15, 2.85) * PX, Vector2(0.01, 0.01))
	assert_almost_eq(n_pts[3], Vector2(1.85, 2.85) * PX, Vector2(0.01, 0.01))
	assert_almost_eq(n_cols[0].a, 0.66 * 0.45, 0.0001)
	assert_eq(n_cols[2].a, 0.0)
	assert_eq(n_cols[3].a, 0.0)
	var s_pts: PackedVector2Array = south["points"]
	var s_cols: PackedColorArray = south["colors"]
	assert_almost_eq(s_pts[0].y, 3.85 * PX, 0.001)
	assert_almost_eq(s_pts[2].y, 4.15 * PX, 0.001)
	assert_almost_eq(s_cols[0].a, 0.66, 0.0001)
	assert_eq(s_cols[2].a, 0.0)
	assert_eq(s_cols[3].a, 0.0)
	assert_eq(Color(s_cols[2], 1.0), Color(PropBase.TINT, 1.0))


func test_custom_tint_scales_the_north_alpha() -> void:
	var tint: Color = Color(0.5, 0.25, 0.1, 0.4)
	var cols: PackedColorArray = PropBase.shapes(BOX, tint)[0]["colors"]
	assert_eq(cols[2], tint)
	assert_almost_eq(cols[0].a, 0.4 * 0.45, 0.0001)
	assert_eq(cols[0].r, 0.5)


func test_tiny_box_has_no_fill_and_rim_collapses_to_the_centre() -> void:
	var tiny: Rect2 = Rect2(Vector2(1.0, 1.0), Vector2(0.2, 0.2))
	var s: Array[Dictionary] = PropBase.shapes(tiny)
	assert_eq(s.size(), 4)
	for q: Dictionary in s:
		var pts: PackedVector2Array = q["points"]
		assert_almost_eq(pts[0], Vector2(1.1, 1.1) * PX, Vector2(0.01, 0.01))
		assert_almost_eq(pts[1], Vector2(1.1, 1.1) * PX, Vector2(0.01, 0.01))
	var p0: PackedVector2Array = s[0]["points"]
	var p2: PackedVector2Array = s[2]["points"]
	var b: Rect2 = _bounds(p0 + p2)
	assert_almost_eq(b.size.x, 0.5 * PX, 0.001)


func test_degenerate_axis_counts_as_tiny() -> void:
	var thin: Rect2 = Rect2(Vector2(0.0, 0.0), Vector2(3.0, 0.2))
	assert_eq(PropBase.shapes(thin).size(), 4)


func test_draw_issues_without_error() -> void:
	var n: Node2D = autofree(Node2D.new())
	PropBase.draw(n, BOX)
	assert_true(n.get_canvas_item().is_valid())


func test_box_exactly_as_wide_as_the_rim_has_no_fill() -> void:
	var edge: Rect2 = Rect2(Vector2(1.0, 1.0), Vector2(0.5, PropBase.EDGE_M))
	assert_eq(PropBase.shapes(edge).size(), 4)
	var edge_x: Rect2 = Rect2(Vector2(1.0, 1.0), Vector2(PropBase.EDGE_M, 0.5))
	assert_eq(PropBase.shapes(edge_x).size(), 4)
	var just_over: Rect2 = Rect2(Vector2(1.0, 1.0), Vector2(0.5, 0.31))
	assert_eq(PropBase.shapes(just_over).size(), 5)
