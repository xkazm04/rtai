extends GutTest
## n34 chores C4: ShotDraw's rocket smoke puffs (read through a DrawRecorder), the launcher jet's
## points and the flash outline's closing point (the mutants the first pass left alive).

const POS: Vector2 = Vector2(3.0, 2.0)
const DIR: Vector2 = Vector2(1.0, 0.0)


func _shot(from_rivet: bool) -> Shot:
	var s: Shot = Shot.new()
	s.from_rivet = from_rivet
	s.weapon = &"rocket_launcher"
	s.pos = POS
	return s


func _puffs(s: Shot, went: float, tick: int) -> Array[DrawRecorder.Op]:
	var rec: DrawRecorder = DrawRecorder.new()
	ShotDraw.smoke_to(rec, s, DIR, went, tick)
	return rec.of_kind(&"circle")


func test_each_puff_sits_back_along_the_flight_and_swells_and_fades() -> void:
	var puffs: Array[DrawRecorder.Op] = _puffs(_shot(true), 9.0, 5)
	var limit: float = FightAreasArt.TRAIL_M
	var want: int = 0
	for k: int in 9:
		if 0.9 + float(k) * 0.5 <= limit:
			want += 1
	assert_eq(puffs.size(), want, "one puff per half metre back to the trail's end")
	for k: int in puffs.size():
		var back: float = 0.9 + float(k) * 0.5
		var wob: Vector2 = DIR.orthogonal() * sin(float(5 - k * 3) * 0.9) * 0.1 * float(k)
		assert_almost_eq(puffs[k].at.distance_to(Ink.px(POS - DIR * back + wob)), 0.0, 0.001)
		assert_almost_eq(puffs[k].radius, (0.16 + 0.08 * float(k)) * Ink.PX_PER_M, 0.001)
		var alpha: float = FightAreasArt.SMOKE.a * (1.0 - float(k) / 9.0)
		assert_almost_eq(puffs[k].color.a, alpha, 0.001, "puff %d fades" % k)
		assert_almost_eq(puffs[k].color.r, FightAreasArt.SMOKE.r, 0.001)


func test_the_trail_is_cut_by_how_far_the_round_has_gone() -> void:
	assert_eq(_puffs(_shot(true), 0.5, 0).size(), 0, "nothing behind a round that just left")
	assert_eq(_puffs(_shot(true), 0.9, 0).size(), 1, "the first puff sits exactly 0.9 m back")
	assert_eq(_puffs(_shot(true), 1.39, 0).size(), 1)
	assert_eq(_puffs(_shot(true), 1.4, 0).size(), 2)


func test_a_hostile_rockets_smoke_wears_its_rim_colour_at_the_smoke_alpha() -> void:
	var s: Shot = _shot(false)
	var puffs: Array[DrawRecorder.Op] = _puffs(s, 9.0, 0)
	var rim: Color = ShotDraw.rim(s)
	assert_almost_eq(puffs[0].color.r, rim.r, 0.001)
	assert_almost_eq(puffs[0].color.g, rim.g, 0.001)
	assert_almost_eq(puffs[0].color.a, FightAreasArt.SMOKE.a, 0.001)


func test_the_launcher_jet_flickers_between_three_lengths() -> void:
	var nozzle: Vector2 = Vector2(2.0, 1.0)
	var dir: Vector2 = Vector2.from_angle(0.5)
	var base: Vector2 = Ink.px(nozzle)
	for tick: int in 6:
		var pts: PackedVector2Array = ShotDraw.exhaust_points(nozzle, dir, tick)
		assert_eq(pts.size(), 4)
		assert_almost_eq(pts[3].distance_to(base), 0.0, 0.001, "the nozzle")
		assert_almost_eq(pts[1].distance_to(base), 21.0 + 3.0 * float(tick % 3), 0.001)
		assert_almost_eq(pts[1].direction_to(base).dot(dir), 1.0, 0.001, "the tip trails back")
		assert_almost_eq(pts[0].distance_to(pts[2]), 9.0, 0.001, "the roots are 9 px apart")
		assert_almost_eq(((pts[0] + pts[2]) * 0.5).distance_to(base), 0.0, 0.001)


func test_the_flash_outline_closes_on_its_first_point() -> void:
	var tri: PackedVector2Array = PackedVector2Array(
		[Vector2(0.0, 0.0), Vector2(4.0, 0.0), Vector2(0.0, 4.0)]
	)
	var ring: PackedVector2Array = ShotDraw.closed(tri)
	assert_eq(ring.size(), 4)
	assert_eq(ring[3], tri[0])
	assert_eq(tri.size(), 3, "the polygon itself is untouched")
