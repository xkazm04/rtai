extends GutTest

var rng: RandomNumberGenerator
var arena: CombatArena
var squad: ArenaSquad
var rifle: Fighter
var mind: SquadMind


func before_each() -> void:
	LaunchArgs.parse(["--foe-sig=contractor"])
	rng = RngRegistry.new(33).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	squad.pit.rivet_pos = Vector2(2, 3)
	rifle = squad.spawn_member(arena, Vector2.ZERO, &"contractor")
	rifle.pos = squad.pit.rivet_pos + Vector2.RIGHT * 12
	rifle.facing = Vector2.LEFT
	rifle.cooldown = 0
	mind = squad.mind_for(rifle)
	mind.agent.token = true


func after_each() -> void:
	LaunchArgs.parse()


func _step() -> Shot:
	arena.tick += 1
	squad.pit.tick = arena.tick
	return squad.step(rifle, arena, rng)


func _expected(radius: float, side: float) -> Vector2:
	return squad.pit.rivet_pos + (Vector2.RIGHT * radius).rotated(deg_to_rad(40.0) * side)


func test_two_bursts_and_a_gun_up_shift_between_them() -> void:
	var first: Vector2 = rifle.pos
	var rounds: int = 0
	for tick: int in 30:
		if _step() != null:
			rounds += 1
		assert_eq(rifle.pos, first)
		if rounds == 3:
			break
	assert_eq(rounds, 3)
	var goal: Vector2 = _expected(10.5, mind.agent.strafe_sign)
	var fastest: float = 0.0
	for tick: int in 300:
		var before: Vector2 = rifle.pos
		var shot: Shot = _step()
		if before.distance_to(goal) <= 0.5:
			assert_true(mind.sig.may_fire(mind, arena.tick))
			assert_eq(rifle.burst_left, 3)
			for gap_tick: int in rifle.burst_gap:
				assert_null(_step())
			assert_not_null(_step())
			assert_lt(rifle.pos.distance_to(goal), 0.5)
			break
		assert_null(shot)
		assert_eq(rifle.burst_left, 0)
		assert_false(mind.sig.may_fire(mind, arena.tick))
		assert_almost_eq(mind.agent.goal.distance_to(goal), 0.0, 0.0001)
		assert_eq(mind.motion, EnemyAgent.State.FLANK)
		assert_false(FoeGaitDrive.gun_down(arena, rifle))
		assert_almost_eq(
			rifle.facing.angle_to(rifle.pos.direction_to(squad.pit.rivet_pos)), 0.0, 0.001
		)
		fastest = maxf(fastest, before.distance_to(rifle.pos) / SimClock.TICK_DT)
	assert_almost_eq(fastest, 2.4, 0.001)
	assert_eq(mind.agent.shot_tick, arena.tick, "the next burst released from the new spot")


func test_spot_clamps_short_radius_and_keeps_in_band_radius() -> void:
	for pair: Vector2 in [Vector2(6, 8.5), Vector2(9, 9)]:
		rifle.pos = squad.pit.rivet_pos + Vector2.RIGHT * pair.x
		mind.agent.pos = rifle.pos
		var spot: Vector2 = FoeSigShift._next_spot(mind.agent, squad.pit, arena.guard_map)
		assert_almost_eq(spot.distance_to(_expected(pair.y, mind.agent.strafe_sign)), 0.0, 0.0001)


func test_blocked_side_reverses_and_two_blocked_sides_hold() -> void:
	var start: Vector2 = rifle.pos
	var boxes: Array[Rect2] = []
	for sign_side: float in [mind.agent.strafe_sign, -mind.agent.strafe_sign]:
		var middle: Vector2 = squad.pit.rivet_pos.lerp(_expected(10.5, sign_side), 0.5)
		boxes.append(Rect2(middle - Vector2.ONE * 0.25, Vector2.ONE * 0.5))
		var map: GuardRouteMap = GuardRouteMap.new(Rect2(-30, -30, 60, 60), boxes, null, 0.45)
		mind.agent.pos = start
		var expected: Vector2 = _expected(10.5, -sign_side) if boxes.size() == 1 else start
		var spot: Vector2 = FoeSigShift._next_spot(mind.agent, squad.pit, map)
		assert_almost_eq(spot.distance_to(expected), 0.0, 0.0001)


func test_token_loss_pauses_a_burst_without_starting_a_shift() -> void:
	rifle.burst_left = 2
	assert_not_null(_step())
	mind.agent.token = false
	assert_null(_step())
	assert_eq(mind.paused_rounds, 1)
	assert_null(_step())
	assert_eq(mind.motion, EnemyAgent.State.ENGAGE)
	assert_true(mind.sig.may_fire(mind, arena.tick))
	mind.agent.token = true
	for gap_tick: int in rifle.burst_gap:
		assert_null(_step())
	assert_not_null(_step())
	assert_null(_step())
	assert_false(mind.sig.may_fire(mind, arena.tick))


func test_danger_and_blindness_hand_back_a_live_shift() -> void:
	for blind: bool in [false, true]:
		mind.agent.sees = true
		mind.agent.pos = rifle.pos
		squad.pit.rivet_pos = rifle.pos + Vector2.LEFT * 10
		squad.pit.tick += 1
		mind.agent.shot_tick = squad.pit.tick - 1
		assert_gt(mind.sig.velocity(mind, squad.pit, arena.guard_map).length(), 0.0)
		assert_false(mind.sig.may_fire(mind, squad.pit.tick))
		squad.pit.tick += 1
		mind.agent.sees = not blind
		if not blind:
			squad.pit.rivet_pos = rifle.pos + Vector2.RIGHT
		assert_eq(mind.sig.velocity(mind, squad.pit, arena.guard_map), Vector2.INF)
		assert_true(mind.sig.may_fire(mind, squad.pit.tick))
		assert_true(mind.plan_pending)


func test_signature_off_keeps_default_movement_and_trigger() -> void:
	LaunchArgs.parse(["--foe-sig=none"])
	var off: SquadMind = SquadMind.new(rifle, mind.agent.arch, squad.pit.roster)
	assert_null(off.sig)
	var defaults: FoeSig = FoeSig.new()
	assert_eq(defaults.velocity(off, squad.pit, arena.guard_map), Vector2.INF)
	assert_true(defaults.may_fire(off, squad.pit.tick))
