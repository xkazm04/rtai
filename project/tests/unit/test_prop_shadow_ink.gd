extends GutTest
## n39 gfx: a prop's cast shadow as pen strokes (PropShadowInk) and the gauntlet's reach per kind.

const BOX: PackedVector2Array = [Vector2(10, 10), Vector2(42, 10), Vector2(42, 30), Vector2(10, 30)]


func after_each() -> void:
	LookN39.forced = -1


func test_the_hull_is_the_footprint_swept_down_right() -> void:
	var hull: PackedVector2Array = PropShadowInk.hull_of(BOX, Vector2(12, 12))
	assert_eq(hull.size(), 6, "a box swept along a diagonal is a hexagon")
	assert_true(Geometry2D.is_point_in_polygon(Vector2(50, 38), hull), "the thrown top")
	assert_true(Geometry2D.is_point_in_polygon(Vector2(12, 12), hull), "the footprint")
	assert_false(Geometry2D.is_point_in_polygon(Vector2(48, 12), hull), "not up-right of it")


func test_every_stroke_is_a_45_degree_run_inside_the_outline() -> void:
	var hull: PackedVector2Array = PropShadowInk.hull_of(BOX, Vector2(12, 12))
	var grown: PackedVector2Array = Geometry2D.offset_polygon(hull, 0.75)[0]
	var runs: PackedVector2Array = PropShadowInk.strokes(hull)
	assert_gt(runs.size(), 16, "a 1 m box carries a handful of strokes")
	assert_eq(runs.size() % 2, 0)
	for i: int in range(0, runs.size(), 2):
		var d: Vector2 = runs[i + 1] - runs[i]
		assert_almost_eq(d.x, -d.y, 0.01, "along the diagonal")
		assert_true(Geometry2D.is_point_in_polygon(runs[i], grown))
		assert_true(Geometry2D.is_point_in_polygon(runs[i + 1], grown))


func test_strokes_lock_to_the_canvas_so_touching_shadows_share_rows() -> void:
	var a: PackedVector2Array = PropShadowInk.strokes(PropShadowInk.hull_of(BOX, Vector2(12, 12)))
	for i: int in range(0, a.size(), 2):
		var across: float = (a[i].x + a[i].y) * PropShadowInk.DIAG / PropShadowInk.PERIOD_PX
		assert_almost_eq(across, roundf(across), 0.01)


func test_the_same_box_always_draws_the_same_strokes() -> void:
	var hull: PackedVector2Array = PropShadowInk.hull_of(BOX, Vector2(12, 12))
	assert_eq(PropShadowInk.strokes(hull), PropShadowInk.strokes(hull))


func test_nothing_is_drawn_and_the_caller_keeps_its_own_shadow_when_the_look_is_off() -> void:
	LookN39.forced = 0
	var ci: Node2D = autofree(Node2D.new())
	assert_false(PropShadowInk.sweep(ci, BOX, Vector2(12, 12)))


func test_cover_reaches_by_height_and_walls_and_piers_throw_none() -> void:
	assert_gt(
		GauntletPropShadows.reach_m("cover_high", false),
		GauntletPropShadows.reach_m("cover_low", false)
	)
	assert_gt(GauntletPropShadows.reach_m("cover_low", false), 0.0)
	assert_eq(GauntletPropShadows.reach_m("wall_high", false), 0.0)
	assert_eq(
		GauntletPropShadows.reach_m("cover_high", true), 0.0, "a viaduct pier is a deck above"
	)
	assert_gt(GauntletPropShadows.reach_m("cover_low", true), 0.0)
