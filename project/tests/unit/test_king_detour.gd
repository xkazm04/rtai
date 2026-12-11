extends GutTest
## n37 agility: on foot the King walks round his own stalled car (KingDetour, hooked in KingMoves).

const R: float = 1.0


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(7).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.brain = BossBrain.new(f, RngRegistry.new(7).stream(&"king_detour_test"))
	f.start(1)
	return f


func test_the_clearance_is_a_box_half_diagonal_plus_his_body() -> void:
	assert_almost_eq(KingDetour.clear_m(R), 1.15 * sqrt(2.0) + R + 0.25, 0.00001)


func test_a_clear_way_is_walked_straight() -> void:
	var d: KingDetour = KingDetour.new()
	var rel: Vector2 = Vector2(0.0, -8.0)
	assert_eq(d.bend(Vector2(0.0, -3.0), rel, Vector2.ZERO, Vector2.RIGHT, R), rel)
	assert_eq(d.side, 0)
	assert_eq(
		d.bend(Vector2(0.0, -3.0), rel, Vector2.INF, Vector2.RIGHT, R), rel, "no car: no detour"
	)


func test_walking_away_from_the_box_he_stands_by_is_free() -> void:
	var clear: float = KingDetour.clear_m(R)
	assert_false(
		KingDetour.blocked(
			Vector2(0.0, -2.0), Vector2(0.0, -12.0), Vector2.ZERO, Vector2.RIGHT, clear
		)
	)


func test_a_car_in_the_way_bends_his_walk_to_the_near_end_on_his_side() -> void:
	var d: KingDetour = KingDetour.new()
	var pos: Vector2 = Vector2(1.0, -3.0)  # north of the car, east of its middle
	var rel: Vector2 = Vector2(-1.0, 13.0)  # Rivet south of it
	var bent: Vector2 = d.bend(pos, rel, Vector2.ZERO, Vector2.RIGHT, R)
	assert_eq(d.side, 1, "the east end is nearer")
	var clear: float = KingDetour.clear_m(R)
	var corner: Vector2 = Vector2(KingMoves.WRECK_STEP_M + clear, -clear)
	assert_almost_eq(bent.angle(), (corner - pos).angle(), 0.0001)
	assert_almost_eq(bent.length(), rel.length(), 0.0001, "the distance stays Rivet's")


func test_past_the_end_he_comes_round_to_rivets_side() -> void:
	var clear: float = KingDetour.clear_m(R)
	var reach: float = KingMoves.WRECK_STEP_M + clear
	var at: Vector2 = Vector2(reach, -clear)
	var c: Vector2 = KingDetour.corner(
		at, Vector2(-2.0, 10.0), Vector2.ZERO, Vector2.RIGHT, clear, 1
	)
	assert_almost_eq(c, Vector2(reach, clear), Vector2.ONE * 0.0001)


func test_the_end_he_picked_holds_while_the_car_is_in_the_way() -> void:
	var d: KingDetour = KingDetour.new()
	var first: Vector2 = d.bend(
		Vector2(1.0, -3.0), Vector2(-1.0, 13.0), Vector2.ZERO, Vector2.RIGHT, R
	)
	assert_eq(d.side, 1)
	var second: Vector2 = d.bend(
		Vector2(-0.5, -3.0), Vector2(0.5, 13.0), Vector2.ZERO, Vector2.RIGHT, R
	)
	assert_eq(d.side, 1, "a step past the middle does not turn him back")
	assert_gt(first.x, 0.0, "toward the east end")
	assert_gt(second.x, 0.0, "still toward the east end")


func test_the_mover_borrows_the_bent_way_and_rivet_is_given_back() -> void:
	var d: KingDetour = KingDetour.new()
	var seen: BossRead = BossRead.new()
	seen.rel = Vector2(-1.0, 13.0)
	var back: Vector2 = d.lend(seen, Vector2(1.0, -3.0), Vector2.ZERO, Vector2.RIGHT, R)
	assert_eq(back, Vector2(-1.0, 13.0))
	assert_gt(seen.rel.x, 0.0, "the mover walks the bent way")


func test_he_walks_round_his_car_to_a_rivet_beyond_it() -> void:
	var f: BossFight = _fight()
	var km: KingMoves = f.moves as KingMoves
	assert_ne(km.car_at, Vector2.INF, "on foot beside the stalled car")
	var n: Vector2 = km.car_facing.orthogonal()
	var r: float = f.body.radius_m
	f.body.pos = km.car_at + n * (1.15 + r + 0.05)
	var rivet: Vector2 = km.car_at - n * 14.0
	var boxes: Array[Rect2] = km.solids()
	var crossed: int = -1
	var through: int = -1
	for i: int in 360:
		f.state = BossFight.State.IDLE
		f.t += 1
		f.brain.idle(f, rivet)
		for b: Rect2 in boxes:
			if through < 0 and b.grow(r * 0.5).has_point(f.body.pos):
				through = i
		if (f.body.pos - km.car_at).dot(n) < -(1.15 + r):
			crossed = i
			break
	assert_eq(through, -1, "never through the car")
	assert_between(crossed, 0, 359, "he came round to Rivet's side within 6 s")
	gut.p("came round in %d ticks" % crossed)
