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


func test_a_box_is_inked_once_and_kept_for_every_redraw() -> void:
	var first: Array = PropShadowInk.inked(BOX, Vector2(12, 12))
	var hull: PackedVector2Array = PropShadowInk.hull_of(BOX, Vector2(12, 12))
	var kept_hull: PackedVector2Array = first[0]
	var kept: PackedVector2Array = first[1]
	assert_eq(kept_hull, hull)
	assert_eq(kept, PropShadowInk.strokes(hull), "the kept strokes are the ones it would build")
	assert_same(PropShadowInk.inked(BOX, Vector2(12, 12)), first, "a redraw builds nothing")
	var other: PackedVector2Array = PropShadowInk.inked(BOX, Vector2(6, 6))[1]
	assert_ne(other, kept, "another throw, other strokes")


func test_nothing_is_drawn_and_the_caller_keeps_its_own_shadow_when_the_look_is_off() -> void:
	LookN39.forced = 0
	var ci: Node2D = autofree(Node2D.new())
	var boxes: Array[PackedVector2Array] = [BOX]
	assert_false(PropShadowInk.sweep_all(ci, boxes, PackedVector2Array([Vector2(12, 12)])))


func test_every_shadow_of_a_floor_is_one_triangle_array_and_one_stroke_list() -> void:
	var far: PackedVector2Array = BOX.duplicate()
	for i: int in far.size():
		far[i] += Vector2(200, 0)
	var boxes: Array[PackedVector2Array] = [BOX, far]
	var offs: PackedVector2Array = PackedVector2Array([Vector2(12, 12), Vector2(12, 12)])
	var b: Array = PropShadowInk.batch(boxes, offs)
	var a: Array = PropShadowInk.inked(BOX, Vector2(12, 12))
	var c: Array = PropShadowInk.inked(far, Vector2(12, 12))
	var hull_a: PackedVector2Array = a[0]
	var hull_c: PackedVector2Array = c[0]
	var pts: PackedVector2Array = b[0]
	var idx: PackedInt32Array = b[1]
	var runs: PackedVector2Array = b[2]
	assert_eq(pts.size(), hull_a.size() + hull_c.size(), "both outlines in one point list")
	assert_eq(idx.size(), 3 * (hull_a.size() - 2 + hull_c.size() - 2), "each hull as a fan")
	var strokes_a: PackedVector2Array = a[1]
	var strokes_c: PackedVector2Array = c[1]
	assert_eq(runs, strokes_a + strokes_c, "the strokes in order")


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


func test_each_lot_shades_the_pavement_at_its_foot_deeper_under_an_awning() -> void:
	var road: Rect2 = Rect2(0.0, -6.0, 300.0, 12.0)
	var deck: Dictionary = {"front": "retail", "lots": 2, "sidewalk_m": 2.5}
	var faces: Array[Rect2] = GauntletPropShadows.fronts(deck, 30.0, 30.0, road)
	assert_eq(faces.size(), 2)
	assert_almost_eq(faces[0].position.x, 30.0 + GauntletPropShadows.LOT_GAP_M, 0.001)
	assert_almost_eq(faces[0].end.y, -8.5, 0.001, "the pavement's back edge")
	assert_almost_eq(faces[1].end.x, 60.0 - GauntletPropShadows.LOT_GAP_M, 0.001)
	assert_eq(GauntletPropShadows.front_m(deck), GauntletPropShadows.AWNING_M)
	assert_eq(GauntletPropShadows.front_m({"front": "depot"}), GauntletPropShadows.FRONT_M)


func test_a_viaducts_deck_covers_the_fronts_under_it() -> void:
	var road: Rect2 = Rect2(0.0, -6.0, 32.0, 12.0)
	var deck: Dictionary = {"front": "masonry", "lots": 2, "sidewalk_m": 2.5, "landmark": "viaduct"}
	var faces: Array[Rect2] = GauntletPropShadows.fronts(deck, 0.0, 32.0, road)
	assert_eq(faces.size(), 2, "one stretch each side of the 12 m deck")
	assert_almost_eq(faces[0].end.x, 10.0, 0.001)
	assert_almost_eq(faces[1].position.x, 22.0, 0.001)
