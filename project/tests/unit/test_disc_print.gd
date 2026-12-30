extends GutTest
## DiscPrint and FlatDiscs are many draw_circle calls in one: the engine's own points (its fan of
## 64 and, smooth, its feather), the discs one after the other, each in its ink.

const NEAR: Vector2 = Vector2(0.001, 0.001)


## The engine's canvas_item_add_ellipse (4.7.2) point `i` of a smooth disc: rim, then feather.
func _smooth(r: float, i: int, feather: bool) -> Vector2:
	var major: float = maxf(0.0, r - 1.25 * 0.25)
	var border: float = 1.25 * (major if major * 2.0 < 1.0 else 1.0)
	return Vector2.from_angle(i * TAU / 64) * (major + (border if feather else 0.0))


func test_a_smooth_stack_has_every_disc_and_its_feather() -> void:
	var stack: DiscPrint = DiscPrint.new()
	var radii: PackedFloat32Array = [40.0, 7.5, 0.4]
	stack.add(radii, Color(0.1, 0.9, 0.7, 0.05))
	var pts: PackedVector2Array = stack.points()
	assert_eq(pts.size(), 3 * DiscPrint.POINTS)
	assert_eq(stack.inks().size(), pts.size())
	for d: int in radii.size():
		var at: int = d * DiscPrint.POINTS
		assert_eq(pts[at + 65], Vector2.ZERO, "the fan's centre")
		assert_almost_eq(stack.inks()[at + 65].a, 0.05, 0.0001)
		for i: int in [0, 1, 17, 32, 64]:
			assert_almost_eq(pts[at + i], _smooth(radii[d], i, false), NEAR)
			assert_almost_eq(pts[at + 66 + i], _smooth(radii[d], i, true), NEAR)
			assert_eq(stack.inks()[at + 66 + i].a, 0.0, "the feather ends clear")


func test_the_triangles_keep_the_discs_in_order() -> void:
	var cuts: PackedInt32Array = DiscPrint.cuts(2)
	assert_eq(cuts.size(), 2 * 64 * 9)
	for i: int in cuts.size():
		var disc: int = 0 if i < 64 * 9 else 1
		if floori(float(cuts[i]) / DiscPrint.POINTS) != disc:
			fail_test("corner %d belongs to another disc" % i)
			return
	assert_eq(cuts.slice(0, 3), PackedInt32Array([65, 0, 1]), "the engine's fan starts there")


func test_flat_discs_stand_at_their_places() -> void:
	var discs: PackedVector3Array = [Vector3(10.0, 20.0, 5.0), Vector3(-3.0, 4.0, 2.0)]
	var pts: PackedVector2Array = FlatDiscs.points(discs)
	assert_eq(pts.size(), 2 * FlatDiscs.POINTS)
	assert_eq(pts[65], Vector2(10.0, 20.0))
	assert_almost_eq(pts[16], Vector2(10.0, 25.0), NEAR)
	assert_almost_eq(pts[FlatDiscs.POINTS], Vector2(-1.0, 4.0), NEAR)
	assert_eq(FlatDiscs.cuts(2)[64 * 3], 66 + 65, "the second disc's fan turns on its own centre")
