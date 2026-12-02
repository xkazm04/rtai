extends GutTest
## wk 04 AI-02: a ranged member's close strike (FoeClose) instead of turning its back on a rush.

const WIND: int = 18

var _arena: CombatArena
var _h: Fighter
var _mind: SquadMind


func before_each() -> void:
	_arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(4).stream(&"combat"))
	_arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [], null, 0.45)
	_arena.squad_ai = ArenaSquad.new(_arena.guard_map)
	_arena.squad_ai.pit.roster.close.answer = true
	_arena.squad_ai.pit.roster.close.damage = 2.0
	_arena.rivet.hp = 100.0
	_arena.rivet.max_hp = 100.0
	_h = _arena.squad_ai.spawn_member(_arena, Vector2.ZERO, &"patrol_cop")
	_mind = _arena.squad_ai.mind_for(_h)
	_mind.agent.facing = Vector2.RIGHT
	_mind.agent.sees = true


func _step(tick: int) -> bool:
	_arena.tick = tick
	var squad: ArenaSquad = _arena.squad_ai
	return squad.gaits.close.step(_mind, _h, _arena, _arena.guard_map, squad.pit)


func test_the_shipped_table_runs_and_a_stage_cap_resets_to_run() -> void:
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	assert_false(roster.close.answer, "close_answer ships as run (today)")
	for id: StringName in [&"patrol_cop", &"swat", &"contractor"]:
		var arch: EnemyRoster.Archetype = roster.archetype(id)
		assert_true(arch.alt_weapon.melee, String(id))
		assert_gte(arch.alt_telegraph_ticks, WIND, "every close strike winds up 18 ticks or more")
	roster.close.answer = true
	roster.max_shooters = 2
	assert_false(roster.close.answer, "the prologue and the pits keep the run")


func test_the_strike_starts_only_inside_danger_m_facing_rivet_and_not_in_panic() -> void:
	_arena.rivet.pos = _h.pos + Vector2(5.0, 0.0)
	assert_false(_step(10), "outside danger_m")
	_arena.rivet.pos = _h.pos + Vector2(-3.0, 0.0)
	assert_false(_step(11), "Rivet behind its back")
	_arena.rivet.pos = _h.pos + Vector2(3.0, 0.0)
	_mind.motion = EnemyAgent.State.PANIC
	assert_false(_step(12), "a panic run is not answered")
	_mind.motion = EnemyAgent.State.ENGAGE
	_arena.squad_ai.pit.roster.close.answer = false
	assert_false(_step(13), "run: today's behaviour")
	_arena.squad_ai.pit.roster.close.answer = true
	assert_true(_step(14))
	assert_true(_arena.squad_ai.gaits.close.striking(_h.id))


func test_the_wind_up_precedes_the_blow_and_no_round_until_tick_36() -> void:
	_arena.rivet.pos = _h.pos + Vector2(1.2, 0.0)
	var hp: float = _arena.rivet.hp
	for t: int in WIND:
		assert_true(_step(100 + t))
		assert_eq(_h.swing_left, WIND - t, "wind-up at %d" % t)
		assert_eq(_mind.agent.state, EnemyAgent.State.WINDUP)
		assert_eq(_arena.rivet.hp, hp, "no damage during the wind-up")
	_arena.rivet.pos = _h.pos + Vector2(1.2, 0.0)
	assert_true(_step(100 + WIND))
	assert_eq(_arena.squad_ai.gaits.close.blow_tick(_h.id), 100 + WIND)
	assert_almost_eq(_arena.rivet.hp, hp - 2.0, 0.001, "the blow lands on tick 18")
	assert_almost_eq(
		_arena.rivet.pos.x - _h.pos.x, 1.2 + 1.2, 0.001, "knocked back 1.2 m that tick"
	)
	for t: int in range(WIND + 1, FoeClose.END):
		assert_true(_step(100 + t), "recovery at %d" % t)
	assert_false(_arena.squad_ai.gaits.close.striking(_h.id))
	assert_eq(_mind.agent.gait.mode, FoeGait.Mode.FIGHT)
	assert_false(_mind.agent.gait.may_fire(100 + FoeClose.END - 1))
	assert_false(_step(100 + FoeClose.END), "the alt cooldown holds the next strike")


func test_a_rivet_who_steps_aside_after_the_aim_locks_is_missed() -> void:
	_arena.rivet.pos = _h.pos + Vector2(1.2, 0.0)
	var hp: float = _arena.rivet.hp
	for t: int in FoeClose.AIM_LOCK:
		assert_true(_step(200 + t))
	_arena.rivet.pos = _h.pos + Vector2(1.2, 1.5)
	for t: int in range(FoeClose.AIM_LOCK, WIND + 1):
		assert_true(_step(200 + t))
	assert_eq(_arena.rivet.hp, hp, "the locked strike misses the sidestep")


func test_the_ranged_tell_stays_down_while_a_close_strike_winds_up() -> void:
	_arena.rivet.pos = _h.pos + Vector2(1.2, 0.0)
	assert_true(_step(300))
	assert_eq(RangedTell.left(_h, _arena), 0)
