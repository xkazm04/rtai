extends GutTest
## n40 --squad-n40: the parked street cars are cover (SquadCars) and a man at his car fires over
## the bonnet (SquadBonnet).

const CAR: Rect2 = Rect2(Vector2(-2.3, -0.95), Vector2(4.6, 1.9))

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-40, -30, 80, 60), [CAR], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _pit() -> EnemyPit:
	var squad: ArenaSquad = ArenaSquad.new(map)
	var pit: EnemyPit = squad.pit
	pit.tactics = SquadTactics.new()
	pit.tactics.n40 = SquadN40.new()
	pit.tactics.n40.cars.boxes = [CAR]
	return pit


func _cop(at: Vector2) -> EnemyAgent:
	var arch: EnemyRoster.Archetype = EnemyRoster.shipped().archetype(&"patrol_cop")
	return EnemyAgent.make(7, arch, at)


func test_the_flag_and_the_umbrella_and_the_explicit_off() -> void:
	assert_false(SquadN40.enabled())
	LaunchArgs.parse(["--n40=on"])
	assert_true(SquadN40.enabled())
	assert_true(SquadTactics.enabled(), "n40 brings the squad layer it builds on")
	LaunchArgs.parse(["--n40=on", "--squad-n40=off"])
	assert_false(SquadN40.enabled())
	LaunchArgs.parse(["--squad-n40=on"])
	assert_true(SquadTactics.enabled())


func test_spots_behind_the_far_long_side_and_the_far_end() -> void:
	var at: Array[Vector2] = SquadCars.spots(CAR, Vector2(12, -3), 0.35)
	assert_eq(at.size(), 3)
	assert_gt(at[0].y, CAR.end.y, "the far side from a threat in the north")
	assert_gt(at[1].y, CAR.end.y)
	assert_lt(at[2].x, CAR.position.x, "and behind the west end from a threat in the east")
	assert_true(SquadBonnet.crosses(at[2], Vector2(12, -3), CAR), "the end hides him")


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(map)
	var pit: EnemyPit = arena.squad_ai.pit
	pit.tactics = SquadTactics.new()
	pit.tactics.n40 = SquadN40.new()
	pit.tactics.n40.cars.boxes = [CAR]
	pit.bounds = Rect2(-40, -30, 80, 60)
	return arena


func _member(arena: CombatArena, at: Vector2) -> SquadMind:
	var h: Fighter = arena.squad_ai.spawn_member(arena, at, &"patrol_cop")
	h.pos = at
	var mind: SquadMind = arena.squad_ai.mind_for(h)
	mind.agent.pos = at
	arena.squad_ai.minds[h.id] = mind
	arena.squad_ai.pit.agents.append(mind.agent)
	return mind


func _order(arena: CombatArena, mind: SquadMind) -> Vector2:
	var pit: EnemyPit = arena.squad_ai.pit
	var cars: SquadCars = pit.tactics.n40.cars
	for i: int in SquadCars.LOOK_TICKS:
		pit.tick += 1
		var v: Vector2 = cars.order(mind, pit, map)
		if cars.held.has(mind.agent.id):
			return v
	return Vector2.INF


func test_a_gunman_near_a_car_runs_to_its_far_side_and_stands_there() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	pit.rivet_pos = Vector2(0, -10)
	var mind: SquadMind = _member(arena, Vector2(5, 4))
	var v: Vector2 = _order(arena, mind)
	var cars: SquadCars = pit.tactics.n40.cars
	assert_true(cars.held.has(mind.agent.id), "he takes the car")
	var at: Vector2 = cars.held[mind.agent.id]
	assert_gt(at.y, CAR.end.y, "the far side")
	assert_gt(v.dot(at - mind.agent.pos), 0.0, "and runs to it")
	mind.agent.pos = at
	assert_eq(cars.order(mind, pit, map), Vector2.ZERO, "at the spot he stands")


func test_rivet_comes_round_he_turns_to_the_new_far_side_and_at_the_car_he_lets_go() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	pit.rivet_pos = Vector2(0, -10)
	var mind: SquadMind = _member(arena, Vector2(5, 4))
	@warning_ignore("return_value_discarded")
	_order(arena, mind)
	var cars: SquadCars = pit.tactics.n40.cars
	mind.agent.pos = cars.held[mind.agent.id]
	pit.rivet_pos = Vector2(0, 9)
	@warning_ignore("return_value_discarded")
	cars.order(mind, pit, map)
	assert_lt(cars.held[mind.agent.id].y, CAR.position.y, "the car stays between them")
	assert_eq(cars.turned, 1)
	pit.rivet_pos = Vector2(0, CAR.end.y + 1.0)
	assert_eq(cars.order(mind, pit, map), Vector2.INF)
	assert_false(cars.held.has(mind.agent.id), "a car Rivet stands at is given up")


func test_a_full_car_takes_no_third_man() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	pit.rivet_pos = Vector2(0, -10)
	var minds: Array[SquadMind] = [
		_member(arena, Vector2(5, 4)), _member(arena, Vector2(-5, 4)), _member(arena, Vector2(0, 6))
	]
	for mind: SquadMind in minds:
		@warning_ignore("return_value_discarded")
		_order(arena, mind)
	assert_eq(pit.tactics.n40.cars.held.size(), SquadCars.PER_CAR)


func test_a_man_at_his_car_sees_over_it_and_his_round_passes_that_car_only() -> void:
	var pit: EnemyPit = _pit()
	pit.rivet_pos = Vector2(0.5, -9)
	var at: Vector2 = Vector2(1.3, CAR.end.y + 0.7)
	assert_false(map.sight_line(at, pit.rivet_pos), "the car is in the line")
	assert_true(SquadBonnet.sees(map, pit, at), "over the bonnet")
	pit.rivet_pos = Vector2(0.5, -2.0)
	assert_false(SquadBonnet.sees(map, pit, at), "not at a Rivet right at the car")


func test_his_round_passes_that_car_only_and_rivets_rounds_still_stop() -> void:
	var arena: CombatArena = _arena()
	var at: Vector2 = Vector2(1.3, CAR.end.y + 0.7)
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes = [CAR, Rect2(Vector2(-1, -6), Vector2(2, 1))]
	walls.kinds = ["cover_low", "cover_high"]
	var s: Shot = Shot.new()
	s.from_rivet = false
	s.origin = at + Vector2(0, -0.5)
	assert_true(SquadBonnet.passes(arena, s, walls, s.origin, s.origin + Vector2(0, -2)))
	var far: Vector2 = Vector2(0, -4)
	assert_false(SquadBonnet.passes(arena, s, walls, far, Vector2(0, -7)), "the crate stops it")
	assert_eq(arena.squad_ai.pit.tactics.n40.cars.over_rounds, 1)
	s.from_rivet = true
	assert_false(SquadBonnet.passes(arena, s, walls, s.origin, s.origin + Vector2(0, -2)))
	s.from_rivet = false
	s.origin = Vector2(1.3, 9)
	var step: Vector2 = at + Vector2(0, -2)
	assert_false(SquadBonnet.passes(arena, s, walls, at, step), "fired from afar: stops")
	arena.squad_ai.pit.tactics.n40 = null
	s.origin = at
	assert_false(SquadBonnet.passes(arena, s, walls, at, at + Vector2(0, -2)), "n40 off: stops")


func test_a_man_away_from_any_car_sees_nothing_new() -> void:
	var pit: EnemyPit = _pit()
	pit.rivet_pos = Vector2(0, -9)
	assert_false(SquadBonnet.sees(map, pit, Vector2(0, 5)))
	pit.tactics.n40 = null
	assert_false(SquadBonnet.sees(map, pit, Vector2(1.3, CAR.end.y + 0.7)))


func test_axis_choice_keeps_all_three_horizontal_posts_in_the_same_order() -> void:
	for centre: Vector2 in [Vector2.ZERO, Vector2(26.4, -4.7), Vector2(-7.3, 5.2)]:
		var box: Rect2 = Rect2(CAR.position + centre, CAR.size)
		for x: float in [-9.0, 0.0, 9.0]:
			for y: float in [-11.0, 0.0, 11.0]:
				for radius: float in [0.2, 0.35, 0.48]:
					var threat: Vector2 = centre + Vector2(x, y)
					var before: Array[Vector2] = SquadCars.spots(box, threat, radius)
					assert_eq(SquadCars.spots(box, threat, radius, true), before)


func test_a_vertical_post_keeps_the_old_order_when_disabled() -> void:
	LaunchArgs.parse(["--n40=on", "--squad-n41=off"])
	var box: Rect2 = SquadCarBoxes.of(Vector2.ZERO, Vector2.UP)
	map = GuardRouteMap.new(Rect2(-20, -14, 40, 28), [box], null, 0.4)
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	pit.rivet_pos = Vector2.RIGHT * 9.0
	var cars: SquadCars = pit.tactics.n40.cars
	cars.boxes = [box]
	var mind: SquadMind = _member(arena, Vector2(-1.65, -1.3))
	assert_true(_order(arena, mind).is_finite())
	assert_eq(cars.held[mind.agent.id].y, 0.0)
	assert_null(cars.scatter)
