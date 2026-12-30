extends GutTest
## n7-melee: the Tonnage slam's debris (SlamDebris, drawn by HaulerMarks) reads its look from
## ghost_attacks.json tonnage and is seeded from the stomp tick only (view only, no RNG stream).


func test_the_shipped_debris_is_on() -> void:
	var g: GhostAttacks = GhostAttacks.shipped()
	assert_gt(g.num(&"tonnage", &"slam_debris"), 0.0)
	assert_gt(g.num(&"tonnage", &"slam_debris_s"), 0.0)
	assert_gt(g.num(&"tonnage", &"slam_flash_s"), 0.0)


func test_strike_lights_the_shipped_reach_at_both_native_zooms() -> void:
	var reach: float = HaulerStage.shipped().form.num(&"stomp_radius_m")
	assert_eq(reach, 4.0)
	assert_eq(HaulerMarks.STRIKE_TEAL, Color(0.42, 0.98, 0.89))
	for zoom: float in [1.0, 2.0]:
		var ring: Vector3 = HaulerMarks.strike_ring(reach, SimConst.PX_PER_M, zoom, 0.0)
		assert_eq(ring.x * zoom, reach * SimConst.PX_PER_M * zoom)
		assert_eq(ring.y * zoom, 4.0)
		assert_eq(ring.z, 1.0)
		var age: float = 2.0 * SimClock.TICK_DT
		assert_almost_eq(HaulerMarks.strike_ring(reach, 32.0, zoom, age).z, 0.648, 0.001)
		assert_eq(HaulerMarks.strike_ring(reach, 32.0, zoom, 5.0 * SimClock.TICK_DT).z, 0.0)


func test_the_chips_are_seeded_from_the_stomp_tick() -> void:
	assert_eq(SlamDebris._hash(612, 3), SlamDebris._hash(612, 3), "same stomp, same chip")
	assert_ne(SlamDebris._hash(612, 3), SlamDebris._hash(613, 3), "another stomp, another throw")
	assert_ne(SlamDebris._hash(612, 3), SlamDebris._hash(612, 4), "chips differ")
	assert_gte(SlamDebris._hash(-5, 2), 0, "never negative (the angle maths)")


func test_a_chip_is_drawn_around_its_own_origin() -> void:
	# At city coordinates (~16000 px) an absolute few-px quad fails triangulation; the quad stays
	# local and the draw transform carries it to the chip (SlamDebris.chip, RamMarks too).
	for s: float in [3.8, 5.0, 10.0]:
		var pts: PackedVector2Array = SlamDebris.chip_points(s)
		for p: Vector2 in pts:
			assert_lte(p.length(), s + 0.001, "the quad sits on the origin")
		assert_eq(Geometry2D.triangulate_polygon(pts).size(), 6, "two triangles, never empty")


## n45 late-waves: SlamChips sends every chip as one shape; its outline is the engine's own.
func test_a_chips_outline_runs_beside_its_edges() -> void:
	for s: float in [3.8, 5.0, 10.0]:
		var quad: PackedVector2Array = SlamDebris.chip_points(s)
		var shape: PackedVector2Array = SlamChips.shape_of(s, 2.0)
		assert_eq(shape.size(), SlamChips.SHAPE)
		assert_eq(shape.slice(0, 4), quad, "the paper is the same quad")
		var line: PackedVector2Array = shape.slice(4, 4 + SlamChips.STRIP)
		assert_almost_eq(line[8], line[0], Vector2(0.0001, 0.0001), "the line closes on itself")
		for i: int in 4:
			var along: Vector2 = (quad[(i + 1) % 4] - quad[i]).normalized()
			for side: int in 2:  # half the core (0.5 px) off each edge, inside and outside
				var off: float = absf(along.cross(line[2 * i + side] - quad[i]))
				assert_almost_eq(off, 0.5, 0.001)
			var rim: Vector2 = shape[4 + SlamChips.STRIP + 2 * i + 1]
			assert_almost_eq(absf(along.cross(rim - quad[i])), 0.5 + 1.25, 0.001, "and its feather")


func test_the_chips_stand_about_the_slam_in_order() -> void:
	var c: Vector2 = Vector2(16000.0, 300.0)
	var stack: SlamChips = SlamChips.new(c)
	var shape: PackedVector2Array = SlamChips.shape_of(5.0, 2.0)
	stack.add(c + Vector2(10.0, 0.0), 2.5, c + Vector2(10.0, -4.0), 0.0, shape)
	stack.add(c, 2.5, c, PI, shape)
	var pts: PackedVector2Array = stack.points()
	assert_eq(pts.size(), 2 * SlamChips.POINTS)
	assert_eq(pts[FlatDiscs.POINTS - 1], Vector2(10.0, 0.0), "the first shadow's centre")
	assert_eq(pts[FlatDiscs.POINTS], Vector2(15.0, -4.0), "its paper's first corner")
	var cuts: PackedInt32Array = SlamChips.cuts(2)
	assert_eq(cuts.size(), 2 * 3 * (FlatDiscs.SEGMENTS + 2 + 3 * (SlamChips.STRIP - 2)))
	var half: int = floori(cuts.size() / 2.0)
	for i: int in cuts.size():
		if (cuts[i] >= SlamChips.POINTS) != (i >= half):
			fail_test("corner %d belongs to another chip" % i)
			return
