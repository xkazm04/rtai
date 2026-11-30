extends GutTest
## n34 foes F1: FoePress lets a squad gun reload while its holder is gated, keeps the tell.

var rng: RandomNumberGenerator
var arena: CombatArena
var guard: Fighter
var mind: SquadMind
var map: GuardRouteMap = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])
	rng = RngRegistry.new(12).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	arena.squad_ai.pit.roster.own_weapons = false
	guard = arena.squad_ai.spawn_member(arena, Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	arena.squad_ai.assign(arena)
	mind = arena.squad_ai.minds[guard.id]
	mind.agent.arch.danger_m = 0.0


func after_each() -> void:
	LaunchArgs.parse()


func _gated_steps(n: int) -> void:
	mind.agent.token = false
	for i: int in n:
		assert_null(arena.squad_ai.step(guard, arena, rng))


func test_trigger_mode_keeps_the_cooldown_while_gated() -> void:
	arena.squad_ai.pit.roster.gun_reload = false
	guard.cooldown = 5
	_gated_steps(3)
	assert_eq(guard.cooldown, 5)


func test_always_mode_reloads_while_gated() -> void:
	arena.squad_ai.pit.roster.gun_reload = true
	guard.cooldown = 5
	_gated_steps(3)
	assert_eq(guard.cooldown, 2)
	_gated_steps(4)
	assert_eq(guard.cooldown, 0, "never below zero")


func test_a_paused_burst_does_not_reload() -> void:
	arena.squad_ai.pit.roster.gun_reload = true
	guard.cooldown = 5
	guard.burst_left = 2
	_gated_steps(2)
	assert_eq(mind.paused_rounds, 2)
	assert_eq(guard.cooldown, 5)


func test_the_tell_still_comes_before_the_first_round() -> void:
	arena.squad_ai.pit.roster.gun_reload = true
	guard.cooldown = 3
	guard.burst_gap = 0
	_gated_steps(3)
	assert_eq(guard.cooldown, 0)
	mind.agent.token = true
	assert_null(arena.squad_ai.step(guard, arena, rng), "the arm tick fires nothing")
	assert_eq(mind.agent.state, EnemyAgent.State.WINDUP)
	assert_not_null(arena.squad_ai.step(guard, arena, rng))
	assert_eq(mind.agent.state, EnemyAgent.State.FIRE)


func test_flag_overrides_the_table() -> void:
	var roster: EnemyRoster = arena.squad_ai.pit.roster
	roster.gun_reload = true
	roster.ranged_panic_scale = 1.0
	LaunchArgs.parse(["--foe-press=off"])
	assert_false(FoePress.reload_always(roster))
	assert_eq(FoePress.panic_scale(roster), 1.0)
	roster.gun_reload = false
	LaunchArgs.parse(["--foe-press=on"])
	assert_true(FoePress.reload_always(roster))
	assert_eq(FoePress.panic_scale(roster), FoePress.ON_PANIC_SCALE)
	roster.ranged_panic_scale = 0.25
	assert_eq(FoePress.panic_scale(roster), 0.25, "on never lengthens a shorter table retreat")
	LaunchArgs.parse([])
	assert_false(FoePress.reload_always(roster))
	assert_eq(FoePress.panic_scale(roster), 0.25)


func test_stage_cap_restores_the_trigger_reload() -> void:
	var roster: EnemyRoster = EnemyRoster.new()
	roster.gun_reload = true
	roster.ranged_panic_scale = 0.5
	roster.max_shooters = 2
	assert_false(roster.gun_reload)
	assert_eq(roster.ranged_panic_scale, 1.0)


func test_press_on_halves_only_the_ranged_retreat() -> void:
	LaunchArgs.parse(["--foe-press=on"])
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	assert_eq(_retreat_ticks(roster, &"patrol_cop"), 90)
	assert_eq(_retreat_ticks(roster, &"riot_cop"), 180)
	LaunchArgs.parse(["--foe-press=off"])
	assert_eq(_retreat_ticks(roster, &"patrol_cop"), 180)


func _retreat_ticks(roster: EnemyRoster, kind: StringName) -> int:
	var pit: EnemyPit = EnemyPit.new(roster, null)
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 3, Vector2(6, 0), 100.0)
	var m: SquadMind = SquadMind.new(h, roster.archetype(kind))
	m.agent.sees = true
	pit.tick = 1
	@warning_ignore("return_value_discarded")
	m.velocity(pit, map, 1.0)
	return m.agent.timer + 1
