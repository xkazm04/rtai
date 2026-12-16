extends GutTest
## Regression for the narrow traffic island at the top edge of rain 11. The shortest
## projection for a death behind cover is often on the far side of the solid.


class Outstretched:
	extends FinaleRegistration

	func rest(_face: Vector2i) -> Rect2:
		return Rect2(0, -8, 76, 15)


func test_projection_never_uses_the_opposite_edge_of_a_car() -> void:
	var box: Rect2 = Rect2(100, 100, 120, 50)
	var body: Rect2 = Rect2(120, 116, 75, 35)
	var push: Vector2 = FinaleLanding.same_side(body, box, Vector2(146, 92))
	assert_eq(push, Vector2(0, -51))
	body.position += push
	assert_false(body.intersects(box))


func test_a_corner_slide_uses_the_shorter_legal_face() -> void:
	var box: Rect2 = Rect2(100, 100, 120, 50)
	var body: Rect2 = Rect2(86, 87, 20, 43)
	var push: Vector2 = FinaleLanding.same_side(body, box, Vector2(94, 90))
	assert_eq(push, Vector2(-6, 0))


func test_a_safe_candidate_beats_a_clipped_one_and_never_uses_unbounded_motion() -> void:
	var l: FinaleLanding = FinaleLanding.new()
	l._road = Rect2(0, 0, 500, 500)
	l._boxes = [Rect2(100, 100, 120, 50)]
	l._from = Vector2(150, 90)
	l._try(Rect2(-24, 0, 48, 80), 0, 0, Vector2.ZERO)
	assert_true(l.blocked)
	assert_lte(l.shift.length(), FinaleLanding.MAX_SLIDE)
	l._try(Rect2(-40, -20, 80, 20), PI / 2, 2, Vector2.ZERO)
	assert_false(l.blocked)
	assert_eq(l.heading, PI / 2)
	assert_eq(l.shift, Vector2.ZERO)


func test_an_almost_clear_rectangle_loses_to_a_safe_rest() -> void:
	var l: FinaleLanding = FinaleLanding.new()
	l._road = Rect2(0, 0, 500, 500)
	l._boxes = [Rect2(100, 100, 120, 50)]
	l._from = Vector2(150, 90)
	l._try(Rect2(-20, -29, 40, 81.4), 0, 0, Vector2.ZERO)
	assert_true(l.blocked)
	l._try(Rect2(-38, -10, 76, 15), PI, 4, Vector2.ZERO)
	assert_false(l.blocked)
	assert_eq(l.heading, PI)


func test_pickup_near_the_end_of_wave_one_leaves_space_on_the_right() -> void:
	# Rain 11, tick 690. The patrol stands 16.7 px past the first bumper. The exit
	# gate at 1772.8 is for living actors. The pavement continues to the next pickup.
	var boxes: Array[Rect2] = [Rect2(49.7, 3.75, 4.6, 1.9), Rect2(57.7, 3.75, 4.6, 1.9)]
	var road: GauntletRest = GauntletRest.new(Rect2(0, -6, 84, 12), boxes)
	var end: FinaleMotion = FinaleMotion.new()
	end.shift = Vector2(-1, 24)
	var landing: FinaleLanding = FinaleLanding.new()
	landing.configure(road, Vector2(1754.285, 155.86), end, Outstretched.new())
	assert_false(landing.blocked)
	assert_eq(landing.shift, Vector2.ZERO)
	assert_eq(road._boxes, boxes)


func test_final_number_stays_near_the_victim_and_clear_of_a_second_actor() -> void:
	var chest: Vector2 = Vector2(510, 458)
	var screen: Rect2 = Rect2(0, 0, 1280, 720)
	for side: float in [1.0, -1.0]:
		var avoid: Array[Vector2] = []
		var free: Vector2 = FinaleMarks.clear_point(chest, side, 26.0, screen, avoid)
		assert_eq(signf(free.x - chest.x), side)
		assert_lt(free.y, chest.y - 44.0)
		avoid.append(free)
		var near: Vector2 = FinaleMarks.clear_point(chest, side, 26.0, screen, avoid)
		assert_gt(near.distance_to(free), 48.0)
		assert_lt(near.distance_to(chest), 80.0)


func test_numbers_at_the_top_choose_the_open_side_and_an_unseen_hit_stays_offscreen() -> void:
	var screen: Rect2 = Rect2(0, 0, 1280, 720)
	var avoid: Array[Vector2] = []
	for x: float in [20.0, 1260.0]:
		var at: Vector2 = Vector2(x, 55)
		var edge: Vector2 = FinaleMarks.clear_point(at, 1.0, 36.0, screen, avoid)
		assert_true(screen.has_point(edge))
		assert_gte(absf(edge.x - at.x), 60.0)
	var outside: Vector2 = Vector2(1290, 200)
	assert_eq(FinaleMarks.clear_point(outside, -1.0, 28.0, screen, avoid), outside)


func test_mount_never_restores_a_shed_plate_or_turns_the_floor() -> void:
	var tracks: Array[Array] = []
	for id: StringName in [
		&"pistol",
		&"gatling",
		&"rocket_launcher",
		&"claw",
		&"katana",
		&"electro_baton",
		&"burn",
		&"plasma_rifle"
	]:
		var e: KillEvent = KillEvent.make(4, Vector2.ZERO, Vector2.LEFT, id)
		e.archetype = &"sentry_turret"
		var cue: FinaleCue = FinaleCue.capture(e, Vector2.RIGHT * 7.0, 100)
		var cells: Array[Vector2i] = []
		var old: int = -1
		for age: int in FinaleMotion.SPAN + 1:
			var m: FinaleMotion = FinaleMotion.sample(cue, age)
			var row: int = -1 if m.fold < 0.0 else roundi(m.fold * 2)
			assert_gte(row, old)
			old = row
			assert_eq(m.shift, Vector2.ZERO)
			assert_eq(m.turn, 0.0)
			cells.append(Vector2i(roundi(m.heading * 4.0 / PI), row))
		assert_eq(old, 2)
		assert_false(tracks.has(cells))
		tracks.append(cells)


func test_a_pose_already_over_the_van_slides_along_its_near_edge() -> void:
	# Seed 42103, patrol 2 at tick 1680. The road in front is just 4.8 px deep.
	var l: FinaleLanding = FinaleLanding.new()
	l._road = Rect2(0, -192, 3008, 384)
	l._boxes = [Rect2(1766.4, 126.4, 147.2, 60.8)]
	l._from = Vector2(1818.198, 180.6785)
	var pos: Vector2 = Vector2(1740.098, 172.8429) - l._from
	l._try(Rect2(pos, Vector2(83.07854, 20.79451)), PI, 3, Vector2.ZERO)
	assert_false(l.blocked)
	assert_lt(l.shift.x, -56.0)
	assert_lte(l.shift.length(), FinaleLanding.SILL_LIMIT)
	assert_eq(l.offset(1, 0.0), Vector2.ZERO)
	assert_eq(l.offset(21, 0.0), l.shift)
	for age: int in range(1, 22):
		assert_lt(l.offset(age, 1.0).distance_to(l.offset(age - 1, 0.0)), 5.0)
