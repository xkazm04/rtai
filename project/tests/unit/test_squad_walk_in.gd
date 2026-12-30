extends GutTest
## n45 --walk-in-n45: nobody of a wave is suddenly in the picture (SquadWalkIn).

const YARD: Rect2 = Rect2(-21.55, -21.55, 43.1, 43.1)
const STREET: Rect2 = Rect2(-60, -5.55, 90, 11.1)

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-60, -8, 160, 16), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse(["--walk-in-n45=on"])


func after_each() -> void:
	LaunchArgs.parse()


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(map)
	arena.squad_ai.pit.tactics = SquadTactics.new()
	arena.squad_ai.pit.bounds = STREET
	arena.rivet.pos = Vector2.ZERO
	return arena


func _same(at: Vector2) -> Vector2:
	return at


func _enter(arena: CombatArena, walk: SquadWalkIn, at: Vector2, kind: StringName) -> Fighter:
	var foe: Fighter = arena.squad_ai.spawn_member(arena, at, kind)
	foe.pos = at
	walk.enter(foe, at, arena, _same)
	return foe


func test_off_builds_nothing() -> void:
	LaunchArgs.parse(["--walk-in-n45=off"])
	assert_null(SquadWalkIn.shipped())
	LaunchArgs.parse(["--walk-in-n45=on"])
	assert_not_null(SquadWalkIn.shipped())


func test_a_spot_out_of_the_picture_is_kept() -> void:
	var walk: SquadWalkIn = SquadWalkIn.new()
	var far: Vector2 = Vector2(27, -4)
	assert_eq(walk.spot(far, Vector2.ZERO, STREET), far)


func test_a_street_spot_moves_up_the_street_on_its_own_line() -> void:
	var walk: SquadWalkIn = SquadWalkIn.new()
	var at: Vector2 = walk.spot(Vector2(18, -4), Vector2.ZERO, STREET)
	assert_almost_eq(at, Vector2(walk.reach().x, -4), Vector2.ONE * 0.02)


func test_a_street_without_road_ahead_sends_him_round_behind() -> void:
	var walk: SquadWalkIn = SquadWalkIn.new()
	var at: Vector2 = walk.spot(Vector2(22, 4), Vector2(15, 0), STREET)
	assert_almost_eq(at, Vector2(15 - walk.reach().x, 4), Vector2.ONE * 0.02)


func test_the_yard_has_a_way_in_wherever_he_stands_and_however_wide_the_window() -> void:
	for wide: float in [22.5, 30.0, 45.0]:
		var walk: SquadWalkIn = SquadWalkIn.new()
		assert_eq(walk.set_picture(SquadWalkIn.packed(Vector2(wide, 13.3))), wide > 22.5)
		for x: float in [-21.0, -9.0, 0.0, 14.0, 21.0]:
			for y: float in [-21.0, -4.0, 0.0, 11.0, 21.0]:
				var rivet: Vector2 = Vector2(x, y)
				for i: int in 16:
					var ring: Vector2 = Vector2.from_angle(TAU * i / 16.0) * 21.0
					var at: Vector2 = walk.spot(ring, rivet, YARD)
					if not walk.outside(at, rivet) or not YARD.grow(0.01).has_point(at):
						fail_test("%s for %s, picture %s" % [at, rivet, walk.picture])
						return
	pass_test("every spot is in the yard and out of the picture")


func test_a_picture_is_recorded_only_when_it_is_wider_than_the_default() -> void:
	assert_eq(SquadWalkIn.packed(Vector2(20.0, 13.3)), SquadWalkIn.packed(SquadWalkIn.PICTURE_M))
	var walk: SquadWalkIn = SquadWalkIn.new()
	assert_false(walk.set_picture(SquadWalkIn.packed(SquadWalkIn.PICTURE_M)))
	assert_true(walk.set_picture(SquadWalkIn.packed(Vector2(29.63, 13.3))))
	assert_eq(walk.picture, Vector2(30.0, 15.5))
	assert_false(walk.set_picture(0))


func test_he_runs_in_until_he_is_as_near_as_he_would_have_stood() -> void:
	var arena: CombatArena = _arena()
	var foe: Fighter = _enter(arena, SquadWalkIn.new(), Vector2(12, 0), &"patrol_cop")
	var entry: SquadEntry = arena.squad_ai.pit.tactics.entry
	assert_true(entry.inbound.has(foe.id))
	assert_almost_eq(entry.close[foe.id], 12.0, 0.001)
	var agent: EnemyAgent = arena.squad_ai.minds[foe.id].agent
	arena.squad_ai.pit.agents = [agent]
	agent.pos = Vector2(12.5, 0)
	entry.note(arena.squad_ai.pit)
	assert_eq(agent.run_k, SquadEntry.RUN_K)
	agent.pos = Vector2(11.9, 0)
	entry.note(arena.squad_ai.pit)
	assert_false(entry.inbound.has(foe.id))
	assert_eq(agent.run_k, 1.0)
	assert_true(entry.close.is_empty())


func test_a_prop_at_the_edge_moves_him_farther_out_on_his_own_line() -> void:
	var arena: CombatArena = _arena()
	arena.rivet.pos = Vector2(5.94472, -3.779963)  # a sum that rounds to just inside the edge
	var walk: SquadWalkIn = SquadWalkIn.new()
	var foe: Fighter = arena.squad_ai.spawn_member(arena, Vector2(28, -4.15), &"patrol_cop")
	foe.pos = Vector2(28, -4.15)
	var prop: Callable = func(at: Vector2) -> Vector2:
		return Vector2(28.25, at.y) if at.x < 29.6 else at
	walk.enter(foe, foe.pos, arena, prop)
	assert_true(walk.outside(foe.pos, arena.rivet.pos))
	assert_almost_eq(foe.pos.y, -4.15, 0.001, "not pushed to the kerb")
	assert_lt(foe.pos.x, 32.0)


func test_a_kind_with_its_own_step_takes_no_running_order() -> void:
	var arena: CombatArena = _arena()
	for kind: StringName in [&"war_machine", &"shield_robot", &"sentry_turret", &"rocket_trooper"]:
		var foe: Fighter = _enter(arena, SquadWalkIn.new(), Vector2(18, 0), kind)
		assert_false(arena.squad_ai.pit.tactics.entry.inbound.has(foe.id), kind)
		assert_gt(foe.pos.x, SquadWalkIn.PICTURE_M.x, kind)


func test_a_window_wider_than_the_block_lets_him_in_past_the_seam() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	pit.bounds = Rect2(-10, -5.55, 40, 11.1)
	var walk: SquadWalkIn = SquadWalkIn.new()
	assert_true(walk.set_picture(SquadWalkIn.packed(Vector2(44.5, 13.3))))
	walk.far_x = 60.0
	var foe: Fighter = _enter(arena, walk, Vector2(18, 0), &"patrol_cop")
	assert_almost_eq(foe.pos.x, walk.reach().x, 0.02)
	assert_true(SquadEntry.past_seam(arena, foe))
	assert_gte(pit.bounds.end.x, foe.pos.x, "the motor lets him walk there")
	var agent: EnemyAgent = arena.squad_ai.minds[foe.id].agent
	pit.agents = [agent]
	agent.pos = Vector2(30.5, 0)
	pit.tactics.entry.note(pit)
	assert_true(SquadEntry.past_seam(arena, foe), "not over it yet")
	var mind: SquadMind = arena.squad_ai.minds[foe.id]
	pit.rivet_pos = Vector2(28, 0)
	assert_lt(pit.tactics.order(mind, pit, map).x, 0.0, "and near enough to shoot he runs on")
	agent.pos = Vector2(29.5, 0)
	pit.tactics.entry.note(pit)
	assert_false(SquadEntry.past_seam(arena, foe))
	assert_almost_eq(pit.bounds.end.x, 30.0, 0.001, "and the seam is shut after him")
