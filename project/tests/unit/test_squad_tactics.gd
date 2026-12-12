extends GutTest
## n39 --squad-tactics: slots around Rivet (SquadSlots), lines of fire (SquadLanes), the flag.

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _pit() -> EnemyPit:
	var pit: EnemyPit = EnemyPit.new(EnemyRoster.shipped(EnemyRoster.TABLE, true), null)
	pit.bounds = Rect2(-30, -30, 60, 60)
	pit.rivet_pos = Vector2.ZERO
	return pit


func _clump(pit: EnemyPit, n: int, id: StringName = &"patrol_cop") -> Array[EnemyAgent]:
	var out: Array[EnemyAgent] = []
	for i: int in n:
		var e: EnemyAgent = pit.spawn(id, Vector2(8.0, -1.0 + 0.5 * i))
		e.sees = true
		e.enter(EnemyAgent.State.ENGAGE)
		out.append(e)
	return out


func test_flag_is_off_by_default_and_the_squad_has_no_tactics() -> void:
	assert_false(SquadTactics.enabled())
	assert_null(ArenaSquad.new(map).pit.tactics)


func test_own_flag_and_the_umbrella_turn_it_on_and_off_wins() -> void:
	LaunchArgs.parse(["--squad-tactics=on"])
	assert_true(SquadTactics.enabled())
	assert_not_null(ArenaSquad.new(map).pit.tactics)
	LaunchArgs.parse(["--n39=on"])
	assert_true(SquadTactics.enabled())
	LaunchArgs.parse(["--n39=on", "--squad-tactics=off"])
	assert_false(SquadTactics.enabled())


func test_a_clump_gets_distinct_bearings_spread_round_rivet() -> void:
	var pit: EnemyPit = _pit()
	var foes: Array[EnemyAgent] = _clump(pit, 4)
	var slots: SquadSlots = SquadSlots.new()
	slots.plan(pit, map)
	var seen: Dictionary[int, bool] = {}
	for e: EnemyAgent in foes:
		assert_true(slots.slotted(e.id))
		seen[roundi(fposmod(slots.bearing(e.id), TAU) / (TAU / 4.0)) % 4] = true
	assert_eq(seen.size(), 4, "four members, four quarters")


func test_one_member_keeps_the_old_orbit() -> void:
	var pit: EnemyPit = _pit()
	var e: EnemyAgent = _clump(pit, 1)[0]
	var slots: SquadSlots = SquadSlots.new()
	slots.plan(pit, map)
	assert_false(slots.slotted(e.id))
	assert_eq(slots.strafe(e, pit, 9.0), EnemyBrain.strafe(e, pit.rivet_pos, 9.0))


func test_a_blind_or_distant_member_gets_no_slot() -> void:
	var pit: EnemyPit = _pit()
	var foes: Array[EnemyAgent] = _clump(pit, 4)
	foes[0].sees = false
	foes[1].pos = Vector2(SquadSlots.RANGE_M + 1.0, 0.0)
	var slots: SquadSlots = SquadSlots.new()
	slots.plan(pit, map)
	assert_false(slots.slotted(foes[0].id))
	assert_false(slots.slotted(foes[1].id))
	assert_true(slots.slotted(foes[2].id))


func test_no_slot_lies_past_the_street_edge() -> void:
	var pit: EnemyPit = _pit()
	pit.bounds = Rect2(-30, -1.0, 60, 31)  # the kerb runs 1 m north of Rivet
	var foes: Array[EnemyAgent] = _clump(pit, 5)
	var slots: SquadSlots = SquadSlots.new()
	slots.plan(pit, map)
	for e: EnemyAgent in foes:
		var at: Vector2 = Vector2.from_angle(slots.bearing(e.id)) * SquadSlots.PROBE_M
		assert_true(pit.bounds.has_point(at), "slot %s inside the street" % at)


func test_strafe_walks_the_arc_toward_the_slot_and_holds_the_ring() -> void:
	var pit: EnemyPit = _pit()
	var foes: Array[EnemyAgent] = _clump(pit, 2)
	var slots: SquadSlots = SquadSlots.new()
	slots.plan(pit, map)
	for e: EnemyAgent in foes:
		var out: Vector2 = e.pos - pit.rivet_pos
		var err: float = angle_difference(out.angle(), slots.bearing(e.id))
		if absf(err) < 0.5:
			continue
		var v: Vector2 = slots.strafe(e, pit, out.length())
		var turn: float = out.cross(v)  # > 0: the bearing grows
		assert_gt(turn * signf(err), 0.0, "member %d walks toward its slot" % e.id)
		assert_almost_eq(v.dot(out.normalized()), 0.0, 0.01, "no radial drift on the ring")


func test_plan_is_deterministic() -> void:
	var a: EnemyPit = _pit()
	var b: EnemyPit = _pit()
	var fa: Array[EnemyAgent] = _clump(a, 6)
	var fb: Array[EnemyAgent] = _clump(b, 6)
	var sa: SquadSlots = SquadSlots.new()
	var sb: SquadSlots = SquadSlots.new()
	sa.plan(a, map)
	sb.plan(b, map)
	for i: int in 6:
		assert_eq(sa.bearing(fa[i].id), sb.bearing(fb[i].id))
		assert_eq(sa.runs(fa[i].id), sb.runs(fb[i].id))


func test_at_most_a_third_of_the_wave_runs_and_only_gunmen() -> void:
	var pit: EnemyPit = _pit()
	var foes: Array[EnemyAgent] = _clump(pit, 4)
	foes.append_array(_clump(pit, 2, &"riot_cop"))
	var slots: SquadSlots = SquadSlots.new()
	slots.plan(pit, map)
	var runners: int = 0
	for e: EnemyAgent in foes:
		if slots.runs(e.id):
			runners += 1
			assert_false(e.melee(), "a runner carries a gun")
	assert_between(runners, 1, 2)


func test_a_runner_s_waypoint_is_one_step_round_and_keeps_its_distance() -> void:
	var pit: EnemyPit = _pit()
	var foes: Array[EnemyAgent] = _clump(pit, 6)
	var slots: SquadSlots = SquadSlots.new()
	slots.plan(pit, map)
	for e: EnemyAgent in foes:
		if not slots.runs(e.id):
			continue
		var p: Vector2 = slots.waypoint(e, pit)
		var turned: float = absf(angle_difference(e.pos.angle(), p.angle()))
		assert_between(turned, 0.1, SquadSlots.RUN_STEP_RAD + 0.001)
		assert_gte(p.length(), SquadSlots.RUN_MIN_M - 0.001)


func test_a_runner_runs_until_it_arrives() -> void:
	var pit: EnemyPit = _pit()
	var foes: Array[EnemyAgent] = _clump(pit, 6)
	var slots: SquadSlots = SquadSlots.new()
	slots.plan(pit, map)
	var runner: EnemyAgent = null
	for e: EnemyAgent in foes:
		runner = e if slots.runs(e.id) and runner == null else runner
	assert_not_null(runner)
	runner.pos = Vector2.from_angle(slots.bearing(runner.id) + 0.5) * 8.0
	pit.tick = SquadSlots.PLAN_TICKS
	slots.plan(pit, map)
	assert_true(slots.runs(runner.id), "0.5 rad short: still running")


func test_a_mate_on_the_line_blocks_the_round_and_the_shooter_steps_away() -> void:
	var pit: EnemyPit = _pit()
	var shooter: EnemyAgent = pit.spawn(&"patrol_cop", Vector2(8, 0))
	var mate: EnemyAgent = pit.spawn(&"riot_cop", Vector2(3, 0.2))
	var tactics: SquadTactics = SquadTactics.new()
	assert_eq(SquadLanes.blocker(shooter, pit), mate)
	assert_false(tactics.may_fire(shooter, pit))
	var step: Vector2 = SquadLanes.sidestep(shooter, pit)
	assert_lt(step.y, 0.0, "the mate stands at +y: step to -y")
	assert_almost_eq(step.length(), shooter.arch.strafe_mps, 0.001)


func test_a_mate_beside_or_behind_rivet_blocks_nothing() -> void:
	var pit: EnemyPit = _pit()
	var shooter: EnemyAgent = pit.spawn(&"patrol_cop", Vector2(8, 0))
	var beside: EnemyAgent = pit.spawn(&"riot_cop", Vector2(3, 1.5))
	var behind: EnemyAgent = pit.spawn(&"riot_cop", Vector2(-3, 0))
	assert_not_null(beside)
	assert_not_null(behind)
	assert_null(SquadLanes.blocker(shooter, pit))
	assert_true(SquadTactics.new().may_fire(shooter, pit))
	assert_eq(SquadLanes.sidestep(shooter, pit), Vector2.ZERO)


func test_a_dead_mate_blocks_nothing() -> void:
	var pit: EnemyPit = _pit()
	var shooter: EnemyAgent = pit.spawn(&"patrol_cop", Vector2(8, 0))
	var mate: EnemyAgent = pit.spawn(&"riot_cop", Vector2(3, 0))
	mate.enter(EnemyAgent.State.DEAD)
	assert_null(SquadLanes.blocker(shooter, pit))
