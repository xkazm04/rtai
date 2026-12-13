extends GutTest
## n39 --squad-tactics, round 2: cops that arrive in the middle of a fight (a cruiser's crew,
## a later wave) join the squad layer the plan after they spawn, and a fight with every part
## of the layer on steps without a script error.

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-40, -30, 80, 60), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse(["--squad-tactics=on"])


func after_each() -> void:
	LaunchArgs.parse()


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(map)
	arena.squad_ai.pit.bounds = Rect2(-40, -30, 80, 60)
	arena.rivet.pos = Vector2.ZERO
	return arena


func _slotted(arena: CombatArena, crew: Array[Fighter]) -> int:
	var n: int = 0
	for h: Fighter in crew:
		n += int(arena.squad_ai.pit.tactics.slots.slotted(h.id))
	return n


func test_a_crew_that_arrives_mid_fight_takes_slots_with_the_rest() -> void:
	var arena: CombatArena = _arena()
	assert_not_null(arena.squad_ai.pit.tactics)
	var first: Array[Fighter] = []
	for i: int in 3:
		first.append(arena.squad_ai.spawn_member(arena, Vector2(8, -2 + 2 * i), &"patrol_cop"))
	for tick: int in 2 * SquadSlots.PLAN_TICKS + 1:
		arena.step(tick)
	assert_eq(_slotted(arena, first), 3)
	var crew: Array[Fighter] = []
	for i: int in 2:
		crew.append(arena.squad_ai.spawn_member(arena, Vector2(-9, -1 + 2 * i), &"patrol_cop"))
	for tick: int in range(2 * SquadSlots.PLAN_TICKS + 1, 4 * SquadSlots.PLAN_TICKS + 1):
		arena.step(tick)
	assert_eq(_slotted(arena, crew), 2, "the crew is in the ring one plan later")
	var seen: Dictionary[int, bool] = {}
	var slots: SquadSlots = arena.squad_ai.pit.tactics.slots
	for h: Fighter in first + crew:
		seen[roundi(fposmod(slots.bearing(h.id), TAU) * 100.0)] = true
	assert_eq(seen.size(), 5, "five members, five bearings")


func test_a_mixed_fight_runs_ten_seconds_with_every_kind() -> void:
	var arena: CombatArena = _arena()
	var kinds: Array[StringName] = [
		&"patrol_cop",
		&"patrol_cop",
		&"patrol_cop",
		&"riot_cop",
		&"riot_cop",
		&"swat",
		&"swat",
		&"robot_gunner",
		&"robot_thug",
		&"contractor",
		&"rocket_trooper",
		&"sentry_turret",
		&"shield_robot",
	]
	for i: int in kinds.size():
		@warning_ignore("return_value_discarded")
		arena.squad_ai.spawn_member(arena, Vector2(14 + (i % 4), -5.0 + i * 0.8), kinds[i])
	for tick: int in 600:
		arena.step(tick)
		if tick == 300:
			for h: Fighter in arena.hostiles.slice(0, 7):
				h.hp = 0.0
			@warning_ignore("return_value_discarded")
			arena.squad_ai.spawn_member(arena, Vector2(-12, 0), &"patrol_cop")
	assert_gt(arena.tick, 0)
	assert_true(arena.squad_ai.fallen() >= 0.5, "half the wave went down on the way")
