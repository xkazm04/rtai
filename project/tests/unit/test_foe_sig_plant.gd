extends GutTest

var rng: RandomNumberGenerator
var arena: CombatArena
var squad: ArenaSquad
var gunner: Fighter
var mind: SquadMind


func before_each() -> void:
	LaunchArgs.parse(["--foe-sig=robot_gunner"])
	rng = RngRegistry.new(19).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	gunner = squad.spawn_member(arena, Vector2.ZERO, &"robot_gunner")
	gunner.pos = Vector2.ZERO
	gunner.cooldown = 0
	mind = squad.mind_for(gunner)
	mind.agent.vel = Vector2.RIGHT
	mind.agent.facing = Vector2.RIGHT
	mind.agent.token = true
	squad.pit.rivet_pos = Vector2(0, 10)


func after_each() -> void:
	LaunchArgs.parse()


func _step() -> Shot:
	arena.tick += 1
	squad.pit.tick = arena.tick
	return squad.step(gunner, arena, rng)


func test_complete_tell_halts_motion_and_tracks_at_the_planted_rate() -> void:
	var e: EnemyAgent = mind.agent
	gunner.pos = Vector2(12, 0)
	squad.pit.rivet_pos += gunner.pos
	assert_true(mind.sig is FoeSigPlant)
	for tick: int in 54:
		var before: Vector2 = e.facing
		assert_null(_step())
		assert_eq(e.state, EnemyAgent.State.WINDUP)
		assert_eq(e.vel, Vector2.ZERO)
		assert_eq(gunner.pos, Vector2(12, 0))
		assert_eq(gunner.tell_left, 54 - tick)
		assert_eq(gunner.burst_left, 5)
		assert_almost_eq(rad_to_deg(before.angle_to(e.facing)), 50.0 / 60.0, 0.0001)
		assert_eq(gunner.facing, e.facing)
	var before_shot: Vector2 = e.facing
	var shot: Shot = _step()
	assert_not_null(shot)
	if shot != null:
		assert_almost_eq(rad_to_deg(before_shot.angle_to(shot.vel)), 50.0 / 60.0, 0.0001)


func test_two_bursts_keep_their_gaps_damage_cooldown_and_opposite_steps() -> void:
	var e: EnemyAgent = mind.agent
	var row: FoeSigRow = e.arch.sig
	var expected: Array[int] = []
	var fired: Array[int] = []
	var first_side: Vector2
	var next_plant: int = 55 + 4 * row.burst_gap_ticks + e.arch.weapon.cooldown_ticks
	for first: int in [55, next_plant + 54]:
		for i: int in 5:
			expected.append(first + i * row.burst_gap_ticks)
	for tick: int in expected[-1] + e.arch.weapon.cooldown_ticks:
		var shot: Shot = _step()
		if shot != null:
			fired.append(arena.tick)
			assert_eq(e.state, EnemyAgent.State.FIRE)
			assert_eq(e.shot_tick, arena.tick)
			assert_eq(shot.weapon, &"cannon")
			assert_eq(shot.size, e.arch.weapon.round)
			assert_eq(
				shot.damage, squad.pit.roster.own_damage[&"cannon"] * row.burst_damage_scale / 5
			)
		if arena.tick == next_plant:
			first_side = gunner.pos
			assert_almost_eq(first_side.length(), row.side_step_m, 0.0001)
			assert_almost_eq(first_side.y, 0.0, 0.0001)
			assert_eq(signf(first_side.x), -e.strafe_sign)
			assert_eq(e.state, EnemyAgent.State.WINDUP)
	assert_eq(fired, expected)
	assert_lt(first_side.dot(gunner.pos - first_side), 0.0)
	assert_almost_eq(gunner.pos.distance_to(first_side), row.side_step_m, 0.0001)


func test_settling_gun_waits_and_finishes_its_step_before_rearming() -> void:
	var e: EnemyAgent = mind.agent
	e.gait.settle_until_tick = 3
	e.arch.weapon.cooldown_ticks = 1
	assert_null(_step())
	assert_eq(gunner.burst_left, 0)
	assert_null(_step())
	assert_eq(gunner.burst_left, 0)
	var last: int = 3 + e.arch.sig.plant_ticks + 4 * e.arch.sig.burst_gap_ticks
	while arena.tick < last:
		@warning_ignore("return_value_discarded")
		_step()
	var planted_at: Vector2 = gunner.pos
	var before: Vector2 = e.facing
	squad.pit.rivet_pos = Vector2.LEFT * 10
	assert_null(_step())
	assert_almost_eq(before.angle_to(e.facing), e.arch.turn_rad_per_tick, 0.0001)
	while arena.tick < last + 80 and gunner.tell_left == 0:
		assert_null(_step())
	assert_eq(gunner.tell_left, 54)
	assert_almost_eq(gunner.pos.distance_to(planted_at), e.arch.sig.side_step_m, 0.0001)


func test_blind_gunner_drops_rounds_and_holds_the_last_line_for_one_tell() -> void:
	assert_null(_step())
	var last_line: Vector2 = squad.pit.rivet_pos
	squad.set_route_map(
		GuardRouteMap.new(Rect2(-30, -30, 60, 60), [Rect2(-1, 4, 2, 2)], null, 0.45)
	)
	squad.pit.rivet_pos += Vector2.RIGHT
	for tick: int in mind.agent.arch.sig.plant_ticks:
		assert_null(_step())
		assert_false(mind.agent.sees)
		assert_eq(gunner.pos, Vector2.ZERO)
		assert_eq(mind.agent.state, EnemyAgent.State.RECOVER)
		assert_eq(gunner.tell_left, 0)
		assert_eq(gunner.burst_left, 0)
	assert_eq(mind.sig.turn_cap(mind), -1.0)
	assert_almost_eq(gunner.facing.angle_to(last_line), 0.0, 0.0001)
	assert_null(_step())
	assert_ne(gunner.pos, Vector2.ZERO)


func test_token_range_and_danger_gate_the_plant() -> void:
	var e: EnemyAgent = mind.agent
	e.token = false
	assert_null(_step())
	assert_eq(gunner.tell_left, 0)
	assert_eq(gunner.burst_left, 0)
	assert_eq(e.vel, Vector2.ZERO)
	e.token = true
	squad.pit.rivet_pos = Vector2.UP * e.arch.attack_m
	assert_null(_step())
	assert_eq(gunner.tell_left, e.arch.sig.plant_ticks)
	squad.pit.rivet_pos = Vector2.UP * (e.arch.attack_m + 1.0)
	assert_null(_step())
	assert_eq(gunner.tell_left, 0)
	squad.pit.rivet_pos = e.pos + Vector2.UP
	assert_null(_step())
	assert_eq(gunner.tell_left, 0)
	assert_ne(e.vel, Vector2.ZERO)


func test_barrel_tracks_the_cannons_flight_time() -> void:
	var e: EnemyAgent = mind.agent
	squad.pit.rivet_pos = Vector2.RIGHT * 10
	squad.pit.rivet_vel = Vector2.UP * 3
	for tick: int in e.arch.sig.plant_ticks:
		assert_null(_step())
	var shot: Shot = _step()
	assert_not_null(shot)
	if shot != null:
		var seconds: float = 10.0 / e.arch.weapon.speed_mps
		var ahead: Vector2 = (
			squad.pit.rivet_pos + squad.pit.rivet_vel * seconds * squad.pit.roster.aim_lead
		)
		assert_almost_eq(shot.vel.angle_to(ahead), 0.0, 0.0001)


func test_recovery_finishes_when_a_visible_target_leaves_range() -> void:
	var e: EnemyAgent = mind.agent
	var last: int = 1 + e.arch.sig.plant_ticks + 4 * e.arch.sig.burst_gap_ticks
	while arena.tick < last:
		@warning_ignore("return_value_discarded")
		_step()
	squad.pit.rivet_pos = Vector2.UP * (e.arch.attack_m + 2.0)
	for tick: int in e.arch.weapon.cooldown_ticks - 1:
		assert_null(_step())
		assert_eq(e.state, EnemyAgent.State.RECOVER)
		assert_eq(gunner.tell_left, 0)
	assert_almost_eq(gunner.pos.length(), e.arch.sig.side_step_m, 0.0001)
	assert_null(_step())
	assert_ne(e.state, EnemyAgent.State.RECOVER)
