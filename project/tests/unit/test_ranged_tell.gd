extends GutTest

var _arena: CombatArena
var _h: Fighter
var _mind: SquadMind


func before_each() -> void:
	LaunchArgs.parse(["--ranged-tell=on"])
	_arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(11).stream(&"combat"))
	_arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [], null, 0.45)
	_arena.squad_ai = ArenaSquad.new(_arena.guard_map)
	_arena.rivet.pos = Vector2.RIGHT * 9.0
	_arena.tick = 100
	_h = _arena.squad_ai.spawn_member(_arena, Vector2.ZERO, &"patrol_cop")
	_h.pos = Vector2.ZERO
	_mind = _arena.squad_ai.mind_for(_h)
	_mind.agent.sees = true
	_mind.agent.token = true


func after_each() -> void:
	LaunchArgs.parse()


func test_pistol_warns_for_last_30_ticks_including_chamber_and_burst_start() -> void:
	for cooldown: int in [29, 28, 13, 0]:
		_h.cooldown = cooldown
		assert_eq(RangedTell.left(_h, _arena), 0 if cooldown == 29 else cooldown + 2)
	_h.burst_left = 2
	_mind.agent.state = EnemyAgent.State.WINDUP
	assert_eq(RangedTell.left(_h, _arena), 1)
	_h.burst_left = 1
	_mind.agent.state = EnemyAgent.State.FIRE
	assert_eq(RangedTell.left(_h, _arena), 0)
	_h.burst_left = 0
	_mind.agent.shot_tick = _arena.tick
	assert_eq(RangedTell.left(_h, _arena), 0)


func test_drops_aim_on_lost_slot_sight_range_or_gait() -> void:
	_h.cooldown = 1
	_mind.agent.token = false
	assert_eq(RangedTell.left(_h, _arena), 0)
	_mind.agent.token = true
	_mind.agent.sees = false
	assert_eq(RangedTell.left(_h, _arena), 0)
	_mind.agent.sees = true
	_arena.rivet.pos = Vector2.RIGHT * (_mind.agent.arch.attack_m + 0.1)
	assert_eq(RangedTell.left(_h, _arena), 0)
	_arena.rivet.pos = Vector2.RIGHT * _mind.agent.arch.attack_m
	_mind.agent.gait.mode = FoeGait.Mode.TRAVEL
	assert_eq(RangedTell.left(_h, _arena), 0)
	_mind.agent.gait.mode = FoeGait.Mode.FIGHT
	_mind.stun_until = _arena.tick + 1
	assert_eq(RangedTell.left(_h, _arena), 0)
	_mind.stun_until = _arena.tick
	_mind.paused_rounds = 1
	assert_eq(RangedTell.left(_h, _arena), 0)
	_mind.paused_rounds = 0
	assert_eq(RangedTell.left(_h, _arena), 3)
	LaunchArgs.parse(["--ranged-tell=off"])
	assert_eq(RangedTell.left(_h, _arena), 0)


func test_short_rifle_raises_existing_sheet_in_both_halves() -> void:
	var h: Fighter = _arena.squad_ai.spawn_member(_arena, Vector2.ZERO, &"contractor")
	var m: SquadMind = _arena.squad_ai.mind_for(h)
	m.agent.sees = true
	m.agent.token = true
	_arena.guard_tell = GuardTell.new()
	h.cooldown = 34
	assert_eq(RangedTell.left(h, _arena), 36)
	assert_eq(FoeCastView.attack_row(h, _arena), 0)
	h.cooldown = _arena.squad_ai.pit.roster.aim_lock_ticks - 2
	assert_eq(FoeCastView.attack_row(h, _arena), 1)
	LaunchArgs.parse(["--ranged-tell=off"])
	assert_eq(FoeCastView.attack_row(h, _arena), -1)


func test_shotgun_deadline_respects_order_pump_reach_and_discharge() -> void:
	var shotgun: PrologueShotgun = PrologueShotgun.new()
	var h: Fighter = _arena.squad_ai.spawn_member(_arena, Vector2.ZERO, &"sergeant_mulroney")
	h.pos = Vector2.ZERO
	var arch: EnemyRoster.Archetype = _arena.squad_ai.pit.roster.archetype(h.archetype)
	assert_eq(shotgun.aim_due(130), 130)
	PrologueCommandView.aim_mark(h, _arena, arch, 131)
	assert_eq(FoeCastView.attack_row(h, _arena), -1)
	PrologueCommandView.aim_mark(h, _arena, arch, 130)
	assert_eq(RangedTell.left(h, _arena), 30)
	assert_eq(FoeCastView.attack_row(h, _arena), 0)
	_arena.tick = 130
	shotgun.step(_arena, h, arch.weapon, _arena.tick)
	FoeCastView.set_pump(h, shotgun.pump_progress(_arena.tick), true)
	assert_eq(FoeCastView.attack_row(h, _arena), 1)
	assert_eq(shotgun.aim_due(150), 178)
	assert_eq(shotgun.aim_due(190), 190)
	_arena.tick = 160
	_arena.rivet.pos.x = arch.weapon.reach_m + 0.1
	PrologueCommandView.aim_mark(h, _arena, arch, 178)
	assert_false(h.has_meta(RangedTell.SCRIPT_DUE))
	_arena.rivet.pos.x = arch.weapon.reach_m
	PrologueCommandView.aim_mark(h, _arena, arch, 178)
	assert_eq(RangedTell.left(h, _arena), 18)
	h.hp = 0
	assert_eq(RangedTell.left(h, _arena), 0)


func test_prologue_rifles_forecast_their_own_staggered_slot_or_volley() -> void:
	var fire: PrologueSquadFire = PrologueSquadFire.new()
	var rifle: EnemyWeapon = _arena.squad_ai.pit.roster.weapons[&"rifle"]
	assert_eq(fire.rifle_due(1, 84, rifle, -1, false), 85)
	assert_eq(fire.rifle_due(1, 85, rifle, -1, false), 85)
	assert_eq(fire.rifle_due(1, 86, rifle, -1, false), 193)
	assert_eq(fire.rifle_due(2, 60, rifle, -1, false), 62)
	assert_eq(fire.rifle_due(1, 80, rifle, 93, true), 93)
	assert_eq(fire.rifle_due(1, 80, rifle, 93, false), 193)


func test_explicit_squad_shotgun_aims_before_its_one_tick_slot() -> void:
	var boss: Fighter = _arena.squad_ai.spawn_member(_arena, Vector2.ZERO, &"sergeant_mulroney")
	var agent: EnemyAgent = _arena.squad_ai.mind_for(boss).agent
	agent.sees = true
	agent.token = false
	boss.cooldown = 30
	assert_eq(RangedTell.left(boss, _arena), 30)
	boss.cooldown = 31
	assert_eq(RangedTell.left(boss, _arena), 0)
	boss.cooldown = 1
	assert_eq(FoeCastView.attack_row(boss, _arena), 0)
	boss.cooldown = 0
	assert_eq(RangedTell.left(boss, _arena), 0)


func test_a_street_trigger_stops_warning_while_the_arena_cannot_step_it() -> void:
	_h.cooldown = 13
	_h.brain_owned = true
	assert_eq(RangedTell.left(_h, _arena), 0)
	_h.brain_owned = false
	_arena.rivet.hp = 0
	assert_eq(RangedTell.left(_h, _arena), 0)


func test_a_wall_on_the_post_steer_firing_line_cancels_the_glint() -> void:
	_arena.guard_map = GuardRouteMap.new(
		Rect2(-20, -20, 40, 40), [Rect2(3.0, -0.5, 1.0, 1.0)], null, 0.45
	)
	_h.cooldown = 13
	_h.pos = Vector2(0, 4)
	_mind.agent.pos = Vector2.ZERO
	assert_true(_arena.guard_map.clear_line(_h.pos, _arena.rivet.pos))
	assert_eq(RangedTell.left(_h, _arena), 0, "the trigger used the steered position")
	_mind.agent.pos = _h.pos
	assert_eq(RangedTell.left(_h, _arena), 15)


func test_second_burst_keeps_the_glint_through_the_first_rounds_retained_gap() -> void:
	var rng: RandomNumberGenerator = RngRegistry.new(11).stream(&"combat")
	_h.cooldown = 0
	_h.burst_left = 1
	assert_not_null(FoeOwnGun.trigger(_h, _mind, _arena, _arena.squad_ai.pit, rng))
	assert_eq(_h.burst_gap, 15)
	_h.cooldown = 13
	for left: int in range(30, 0, -1):
		assert_eq(RangedTell.left(_h, _arena), left, "ticks until the second burst's first round")
		var shot: Shot = FoeOwnGun.trigger(_h, _mind, _arena, _arena.squad_ai.pit, rng)
		assert_eq(shot != null, left == 1)
	assert_eq(RangedTell.left(_h, _arena), 0)


func test_shouldering_through_the_gait_settle_counts_concurrent_reload_once() -> void:
	_mind.agent.gait.settle_until_tick = _arena.tick + 15
	_h.cooldown = 0
	assert_eq(RangedTell.left(_h, _arena), 16, "arm on settle tick, first round one tick later")
	_h.cooldown = 18
	assert_eq(RangedTell.left(_h, _arena), 20, "reload continues during settling")
	LaunchArgs.parse(["--ranged-tell=on", "--foe-press=off"])
	assert_eq(
		RangedTell.left(_h, _arena), 0, "14 gated ticks + 18 reload + 2 is outside the 30 tick tell"
	)
	_h.cooldown = 3
	assert_eq(RangedTell.left(_h, _arena), 19)


func test_a_paused_burst_still_warns_while_its_first_round_is_chambered() -> void:
	_mind.agent.gait.settle_until_tick = _arena.tick + 15
	_h.cooldown = 96
	_h.burst_gap = 1
	_mind.paused_rounds = 2
	assert_eq(RangedTell.left(_h, _arena), 16)
	_mind.paused_rounds = 1
	assert_eq(RangedTell.left(_h, _arena), 0, "the middle of a volley gets no new opening tell")
