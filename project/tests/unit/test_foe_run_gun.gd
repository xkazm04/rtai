extends GutTest
## --foe-run-gun: a ranged foe may fire in TRAVEL. Off (the default) keeps FIGHT-only fire.


func _arena(on: bool) -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	arena.squad_ai.pit.roster.own_weapons = false
	arena.squad_ai.gaits.run_gun = FoeRunGun.from_table(on)
	arena.rivet.hp = 10000
	arena.rivet.max_hp = 10000
	arena.rivet.pos = Vector2(0, 0)
	return arena


## Rounds a rifle foe 3 m from a still Rivet (inside danger_m) fires in `ticks` (x); y in TRAVEL.
func _shots(on: bool, ticks: int) -> Vector2i:
	var arena: CombatArena = _arena(on)
	var g: Fighter = arena.squad_ai.spawn_member(arena, Vector2(-3, 0))
	g.pos = Vector2(-3, 0)
	g.cooldown = 0
	var shots: int = 0
	var travel_shots: int = 0
	var last: int = -1
	for tick: int in ticks:
		arena.step(tick)
		var e: EnemyAgent = arena.squad_ai.minds[g.id].agent
		if e.shot_tick == tick and e.shot_tick != last:
			shots += 1
			travel_shots += int(e.gait.mode == FoeGait.Mode.TRAVEL)
			last = tick
	return Vector2i(shots, travel_shots)


func test_off_a_foe_inside_danger_runs_without_firing() -> void:
	var r: Vector2i = _shots(false, 30)
	assert_eq(r.x, 0)


func test_on_the_same_foe_turns_and_fires() -> void:
	var r: Vector2i = _shots(true, 30)
	assert_gt(r.x, 0)


func test_fire_gate_in_travel_follows_the_flag_and_never_panic() -> void:
	for on: bool in [false, true]:
		var arena: CombatArena = _arena(on)
		var g: Fighter = arena.squad_ai.spawn_member(arena, Vector2(-8, 0))
		var mind: SquadMind = arena.squad_ai.mind_for(g)
		mind.agent.sees = true
		mind.agent.gait.mode = FoeGait.Mode.TRAVEL
		assert_eq(arena.squad_ai.gaits.may_fire(mind, 100, g), on)
		mind.agent.gait.panic = true
		assert_false(arena.squad_ai.gaits.may_fire(mind, 100, g))
		mind.agent.gait.panic = false
		mind.agent.sees = false
		assert_false(arena.squad_ai.gaits.may_fire(mind, 100, g))


func test_aim_offset_is_bounded_and_deterministic() -> void:
	var run: FoeRunGun = FoeRunGun.from_table(true)
	var arena: CombatArena = _arena(true)
	var g: Fighter = arena.squad_ai.spawn_member(arena, Vector2(-5, 0))
	var e: EnemyAgent = arena.squad_ai.mind_for(g).agent
	var pit: EnemyPit = arena.squad_ai.pit
	pit.rivet_pos = Vector2.ZERO
	pit.tick = 77
	e.pos = Vector2(-5, 0)
	e.sees = true
	e.token = true
	e.gait.mode = FoeGait.Mode.TRAVEL
	run.aim_line(e, pit)
	var first: Vector2 = e.facing
	assert_lte(absf(first.angle_to(Vector2.RIGHT)), run.spread_rad + 0.001)
	e.facing = Vector2.LEFT
	run.aim_line(e, pit)
	assert_eq(e.facing, first)


func test_a_new_burst_waits_the_interval_while_running() -> void:
	var arena: CombatArena = _arena(true)
	var g: Fighter = arena.squad_ai.spawn_member(arena, Vector2(-5, 0))
	var mind: SquadMind = arena.squad_ai.mind_for(g)
	var run: FoeRunGun = arena.squad_ai.gaits.run_gun
	mind.agent.sees = true
	mind.agent.gait.mode = FoeGait.Mode.TRAVEL
	g.cooldown = 40  # a burst just started: its cooldown was set
	run.note(mind, g, 100)
	assert_eq(mind.agent.gait.run_hold_until, 100 + roundi(40 * run.interval_k))
	assert_false(run.may_fire(mind.agent, g, 101), "inside the interval: no new burst")
	g.burst_left = 2
	assert_true(run.may_fire(mind.agent, g, 101), "a burst in progress finishes")
	g.burst_left = 0
	assert_true(run.may_fire(mind.agent, g, mind.agent.gait.run_hold_until))
	mind.agent.gait.mode = FoeGait.Mode.FIGHT
	g.cooldown = 70
	run.note(mind, g, 300)
	assert_lt(mind.agent.gait.run_hold_until, 300, "FIGHT never sets a hold")
