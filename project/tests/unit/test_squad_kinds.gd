extends GutTest
## n39 --squad-tactics, round 2: the kinds that keep their own ground (SquadKinds): the riot
## wall waits for the guns, nobody fires with a mate on the line, the strafers give way.

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _pit() -> EnemyPit:
	var pit: EnemyPit = EnemyPit.new(EnemyRoster.shipped(EnemyRoster.TABLE, true), null)
	pit.bounds = Rect2(-30, -30, 60, 60)
	pit.rivet_pos = Vector2.ZERO
	pit.tactics = SquadTactics.new()
	pit.tick = 1000
	return pit


func _foe(pit: EnemyPit, id: StringName, at: Vector2) -> EnemyAgent:
	var e: EnemyAgent = pit.spawn(id, at)
	e.sees = true
	e.enter(EnemyAgent.State.ENGAGE)
	return e


func test_the_wall_waits_for_guns_that_are_not_on_him_yet() -> void:
	var pit: EnemyPit = _pit()
	var kinds: SquadKinds = SquadKinds.new()
	var cop: EnemyAgent = _foe(pit, &"patrol_cop", Vector2(25, 0))
	kinds.note(pit)
	assert_false(kinds.pinned(), "a gun 25 m off has no shot")
	assert_eq(kinds.wall_reach(pit, 2.0), SquadKinds.WALL_WAIT_M, "the rank holds its line")
	assert_eq(kinds.wall_reach(pit, 9.0), 9.0, "a rank still walking up walks on")
	cop.pos = Vector2(9, 0)
	cop.token = true
	pit.tick += 1
	kinds.note(pit)
	assert_true(kinds.pinned())
	assert_eq(kinds.wall_reach(pit, 2.0), 2.0, "the guns pin him: the wall comes on")


func test_the_wall_holds_the_street_while_the_gunmen_fall_back() -> void:
	var pit: EnemyPit = _pit()
	var kinds: SquadKinds = SquadKinds.new()
	kinds.note(pit)
	assert_eq(kinds.wall_reach(pit, 1.0), 1.0)
	kinds.covering = true
	assert_eq(kinds.wall_reach(pit, 1.0), SquadKinds.WALL_COVER_M)
	assert_eq(kinds.wall_reach(pit, 9.0), 9.0)


func test_a_gun_that_just_fired_still_pins() -> void:
	var pit: EnemyPit = _pit()
	var kinds: SquadKinds = SquadKinds.new()
	var cop: EnemyAgent = _foe(pit, &"patrol_cop", Vector2(9, 0))
	cop.shot_tick = pit.tick - SquadKinds.PIN_TICKS
	kinds.note(pit)
	assert_true(kinds.pinned())
	cop.shot_tick = pit.tick - SquadKinds.PIN_TICKS - 1
	kinds.note(pit)
	assert_false(kinds.pinned())


func test_with_no_gun_left_the_wall_comes_on_as_before() -> void:
	var pit: EnemyPit = _pit()
	var kinds: SquadKinds = SquadKinds.new()
	var riot: EnemyAgent = _foe(pit, &"riot_cop", Vector2(6, 0))
	assert_true(riot.melee())
	kinds.note(pit)
	assert_eq(kinds.wall_reach(pit, 1.0), 1.0)


func test_the_wait_ends_by_itself() -> void:
	var pit: EnemyPit = _pit()
	var kinds: SquadKinds = SquadKinds.new()
	var cop: EnemyAgent = _foe(pit, &"patrol_cop", Vector2(25, 0))
	assert_not_null(cop)
	for i: int in SquadKinds.WALL_WAIT_TICKS:
		pit.tick += 1
		kinds.note(pit)
		assert_eq(kinds.wall_reach(pit, 2.0), SquadKinds.WALL_WAIT_M)
		assert_eq(
			kinds.wall_reach(pit, 2.0), SquadKinds.WALL_WAIT_M, "every rank member, one count"
		)
	pit.tick += 1
	kinds.note(pit)
	assert_eq(kinds.wall_reach(pit, 2.0), 2.0, "four seconds: it goes without them")


func test_a_strafer_gives_way_to_a_gun_that_cannot_step_aside() -> void:
	var pit: EnemyPit = _pit()
	var gunner: EnemyAgent = _foe(pit, &"robot_gunner", Vector2(12, 0))
	var cop: EnemyAgent = _foe(pit, &"patrol_cop", Vector2(6, 0.2))
	assert_eq(SquadLanes.give_way(cop, pit), Vector2.ZERO, "the gun holds no token: nobody moves")
	gunner.token = true
	var step: Vector2 = SquadLanes.give_way(cop, pit)
	assert_almost_eq(step.length(), cop.arch.strafe_mps, 0.001)
	assert_gt(step.y, 0.0, "off the line, to the side it already stands on")
	assert_almost_eq(step.x, 0.0, 0.001)
	cop.pos = Vector2(6, 2.0)
	assert_eq(SquadLanes.give_way(cop, pit), Vector2.ZERO, "clear of the line")
	cop.pos = Vector2(14, 0.2)
	assert_eq(SquadLanes.give_way(cop, pit), Vector2.ZERO, "behind the gun is not on its line")


func test_nobody_gives_way_to_a_strafer_or_to_a_baton() -> void:
	var pit: EnemyPit = _pit()
	var other: EnemyAgent = _foe(pit, &"patrol_cop", Vector2(12, 0))
	var riot: EnemyAgent = _foe(pit, &"riot_cop", Vector2(11, 0.1))
	other.token = true
	riot.token = true
	var cop: EnemyAgent = _foe(pit, &"patrol_cop", Vector2(6, 0.2))
	assert_eq(SquadLanes.give_way(cop, pit), Vector2.ZERO, "a strafer steps round its own blocker")


func test_every_kind_holds_its_round_with_a_mate_on_the_line() -> void:
	var pit: EnemyPit = _pit()
	var gunner: EnemyAgent = _foe(pit, &"robot_gunner", Vector2(12, 0))
	var swat: EnemyAgent = _foe(pit, &"swat", Vector2(14, 0.1))
	assert_true(SquadTactics.lane_open(gunner, pit))
	var cop: EnemyAgent = _foe(pit, &"patrol_cop", Vector2(6, 0.2))
	assert_not_null(cop)
	assert_false(SquadTactics.lane_open(gunner, pit), "the planted gun waits")
	assert_false(pit.tactics.may_fire(swat, pit), "the pair's holder too")
	pit.tactics = null
	assert_true(SquadTactics.lane_open(gunner, pit), "flag off: as before")


func test_a_sweeping_turret_skips_the_round_that_would_go_through_a_mate() -> void:
	var pit: EnemyPit = _pit()
	var turret: EnemyAgent = _foe(pit, &"sentry_turret", Vector2(10, 0))
	var cop: EnemyAgent = _foe(pit, &"patrol_cop", Vector2(6, 0.2))
	assert_true(SquadLanes.on_ray(turret, pit, Vector2.LEFT, 18.0), "the barrel points at his back")
	assert_false(SquadLanes.on_ray(turret, pit, Vector2.LEFT.rotated(0.4), 18.0), "past him")
	assert_false(SquadLanes.on_ray(turret, pit, Vector2.RIGHT, 18.0), "away from him")
	cop.pos = Vector2(6, 3)
	assert_false(SquadLanes.on_ray(turret, pit, Vector2.LEFT, 18.0), "he stepped out of the sweep")


func test_the_shield_still_screens_the_guns() -> void:
	var pit: EnemyPit = _pit()
	var gunner: EnemyAgent = _foe(pit, &"robot_gunner", Vector2(12, 0))
	var shield: EnemyAgent = _foe(pit, &"shield_robot", Vector2(6, 0))
	assert_not_null(shield)
	assert_true(SquadTactics.lane_open(gunner, pit))
