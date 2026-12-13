extends GutTest
## n39 --squad-tactics, round 2: a street wave walks in down both kerbs (SquadApproach) and
## the squad searches the last seen spot when nobody has a line (SquadSight).

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-60, -8, 120, 16), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _street() -> EnemyPit:
	var pit: EnemyPit = EnemyPit.new(EnemyRoster.shipped(EnemyRoster.TABLE, true), null)
	pit.bounds = Rect2(-60, -6, 120, 12)
	pit.rivet_pos = Vector2.ZERO
	return pit


func _foe(pit: EnemyPit, at: Vector2, id: StringName = &"patrol_cop") -> EnemyAgent:
	var e: EnemyAgent = pit.spawn(id, at)
	e.sees = true
	e.enter(EnemyAgent.State.ENGAGE)
	return e


func test_a_street_is_a_corridor_and_an_arena_is_not() -> void:
	var pit: EnemyPit = _street()
	assert_true(SquadApproach.street(pit))
	pit.bounds = Rect2(-20, -14, 40, 28)
	assert_false(SquadApproach.street(pit))


func test_each_member_takes_the_kerb_on_its_side() -> void:
	var pit: EnemyPit = _street()
	var north: EnemyAgent = _foe(pit, Vector2(25, -3))
	var south: EnemyAgent = _foe(pit, Vector2(25, 3))
	var kerb: float = 6.0 - SquadApproach.KERB_IN_M
	assert_eq(SquadApproach.gate(north, pit), Vector2(SquadApproach.GATE_M, -kerb))
	assert_eq(SquadApproach.gate(south, pit), Vector2(SquadApproach.GATE_M, kerb))
	var behind: EnemyAgent = _foe(pit, Vector2(-25, 3))
	assert_eq(SquadApproach.gate(behind, pit).x, -SquadApproach.GATE_M, "its own side of him")


func test_the_centre_line_splits_by_id() -> void:
	var pit: EnemyPit = _street()
	var a: EnemyAgent = _foe(pit, Vector2(25, 0))
	var b: EnemyAgent = _foe(pit, Vector2(25, 0))
	assert_ne(SquadApproach.gate(a, pit).y, SquadApproach.gate(b, pit).y)


func test_it_goes_to_the_kerb_first_then_down_it() -> void:
	var pit: EnemyPit = _street()
	var e: EnemyAgent = _foe(pit, Vector2(25, 1))
	var v: Vector2 = SquadApproach.velocity(e, pit)
	assert_almost_eq(v.length(), e.arch.speed_mps, 0.001)
	assert_gt(v.y, 0.3 * e.arch.speed_mps, "to its kerb")
	assert_lt(v.x, 0.0, "and toward him")
	e.pos = Vector2(25, 6.0 - SquadApproach.KERB_IN_M)
	v = SquadApproach.velocity(e, pit)
	assert_almost_eq(v.y, 0.0, 0.001, "on the kerb: straight down the street")


func test_only_a_far_gunman_that_takes_a_slot_walks_the_kerb() -> void:
	var pit: EnemyPit = _street()
	var slots: SquadSlots = SquadSlots.new()
	var far: EnemyAgent = _foe(pit, Vector2(25, 1))
	var thug: EnemyAgent = _foe(pit, Vector2(25, 1), &"robot_thug")
	var near: EnemyAgent = _foe(pit, Vector2(10, 1))
	assert_eq(slots.strafe(far, pit, 9.0), SquadApproach.velocity(far, pit))
	assert_eq(slots.strafe(thug, pit, 2.0), EnemyBrain.strafe(thug, pit.rivet_pos, 2.0))
	assert_eq(slots.strafe(near, pit, 9.0), EnemyBrain.strafe(near, pit.rivet_pos, 9.0))
	pit.bounds = Rect2(-30, -30, 60, 60)
	assert_eq(slots.strafe(far, pit, 9.0), EnemyBrain.strafe(far, pit.rivet_pos, 9.0), "no kerbs")


func test_the_squad_knows_where_he_is_while_anyone_sees_him() -> void:
	var pit: EnemyPit = _street()
	var sight: SquadSight = SquadSight.new()
	var a: EnemyAgent = _foe(pit, Vector2(10, 0))
	var b: EnemyAgent = _foe(pit, Vector2(12, 0))
	b.sees = false
	sight.note(pit)
	assert_eq(sight.goal(b, pit), pit.rivet_pos, "one sees him: all know")
	a.sees = false
	for i: int in SquadSight.LOST_TICKS:
		sight.note(pit)
	assert_false(sight.searching(), "a moment without a line is not losing him")
	assert_eq(sight.goal(b, pit), pit.rivet_pos)


func test_nobody_sees_him_the_blind_members_search_round_the_last_seen_spot() -> void:
	var pit: EnemyPit = _street()
	var sight: SquadSight = SquadSight.new()
	var foes: Array[EnemyAgent] = []
	for i: int in 4:
		foes.append(_foe(pit, Vector2(10 + i, 0)))
	sight.note(pit)
	pit.rivet_pos = Vector2(1, 0)
	sight.note(pit)
	assert_eq(sight.heading, Vector2.RIGHT)
	pit.rivet_pos = Vector2(-20, 4)
	for e: EnemyAgent in foes:
		e.sees = false
	for i: int in SquadSight.LOST_TICKS + 1:
		sight.note(pit)
	assert_true(sight.searching())
	var spots: Dictionary[Vector2, bool] = {}
	for e: EnemyAgent in foes:
		var spot: Vector2 = sight.goal(e, pit)
		assert_lte(spot.distance_to(Vector2(1, 0)), SquadSight.FAN_M + 0.01, "round where he was")
		spots[spot] = true
	assert_eq(spots.size(), 4, "four members, four spots")
	var first: Vector2 = sight.goal(foes[0], pit)
	for i: int in SquadSight.LEG_TICKS:
		sight.note(pit)
	assert_ne(sight.goal(foes[0], pit), first, "every leg each moves on to the next spot")
	foes[2].sees = true
	sight.note(pit)
	assert_false(sight.searching(), "found")
	assert_eq(sight.goal(foes[0], pit), Vector2(-20, 4))


func test_the_search_gives_up_and_they_come_as_before() -> void:
	var pit: EnemyPit = _street()
	var sight: SquadSight = SquadSight.new()
	var e: EnemyAgent = _foe(pit, Vector2(10, 0))
	sight.note(pit)
	e.sees = false
	pit.rivet_pos = Vector2(-20, 4)
	for i: int in SquadSight.GIVE_UP_TICKS:
		sight.note(pit)
	assert_true(sight.searching())
	sight.note(pit)
	assert_false(sight.searching())
	assert_eq(sight.goal(e, pit), Vector2(-20, 4))
