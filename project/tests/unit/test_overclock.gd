extends GutTest
## Weekend lab: the Overclock meter (--overclock): what moves it, what it changes, what it pays.

var _arena: CombatArena
var _clock: Overclock
var _t: OverclockTuning


func before_each() -> void:
	_arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(4).stream(&"combat"))
	_arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [], null, 0.45)
	_arena.squad_ai = ArenaSquad.new(_arena.guard_map)
	_arena.duel = Duel.make(false, true)
	_arena.rivet.max_hp = 100.0
	_arena.rivet.hp = 100.0
	_arena.tick = 10000
	_clock = _arena.duel.clock
	_t = _clock.tuning


func _beat(id: StringName, times: int = 1) -> void:
	for i: int in times:
		_arena.duel.beat(_arena, id)


func _raise_to(level: int) -> void:
	for i: int in 400:
		if _clock.level() >= level:
			return
		_beat(Duel.FINISH)


func _hurt(amount: float) -> void:
	_arena.rivet.hp -= amount
	_arena.duel.beat(_arena, Duel.HURT, amount)


func test_kills_alone_climb_and_a_recent_wound_slows_them() -> void:
	_beat(Duel.KILL)
	var clean: float = _clock.charge()
	assert_gt(clean, 0.0)
	_arena.tick += 1
	_hurt(0.01)
	var before: float = _clock.charge()
	_beat(Duel.KILL)
	assert_lt(_clock.charge() - before, clean, "a kill right after a wound charges less")
	_arena.tick += _t.clean_ticks
	_beat(Duel.KILL, 100)
	assert_gt(_clock.level(), 0, "kills alone reach a level with --stance off")


func test_the_better_beats_outpay_a_clean_kill() -> void:
	for id: StringName in [Duel.PARRY, Duel.STANCE_BREAK, Duel.FINISH]:
		assert_gt(_t.gain[id], _t.gain[Overclock.KILL_CLEAN], String(id))


func test_a_level_up_keeps_a_cushion_and_the_top_level_holds() -> void:
	_raise_to(1)
	assert_eq(_clock.level(), 1)
	assert_almost_eq(_clock.charge(), _t.rise_charge, 0.001)
	assert_eq(_clock.turned, 1)
	_raise_to(OverclockTuning.MAX_LEVEL)
	_beat(Duel.FINISH, 50)
	assert_eq(_clock.level(), OverclockTuning.MAX_LEVEL)
	assert_almost_eq(_clock.charge(), 1.0, 0.001)


func test_one_burst_costs_one_level() -> void:
	_raise_to(3)
	_hurt(60.0)
	assert_eq(_clock.level(), 2, "a hard hit drops one level")
	_hurt(39.0)
	assert_eq(_clock.level(), 2, "the next round of the same burst cannot drop another")
	_arena.tick += _t.grace_ticks
	_hurt(0.5)
	assert_eq(_clock.level(), 1, "after the grace the empty charge drops again")


func test_death_drops_it_hard() -> void:
	_raise_to(3)
	_hurt(100.0)
	assert_eq(_clock.level(), 3 - _t.death_levels)
	assert_eq(_clock.why, Overclock.DEATH)
	assert_eq(_clock.charge(), 0.0)


func test_hits_win_back_part_of_a_loss_and_never_more() -> void:
	_hurt(20.0)
	var pool: float = _clock.reclaim.pool
	assert_almost_eq(pool, 20.0 * _t.share[0], 0.001)
	_beat(Duel.KILL)
	assert_almost_eq(_arena.rivet.hp, 80.0 + minf(_t.per_kill, pool), 0.001)
	_beat(Duel.KILL, 50)
	assert_almost_eq(_arena.rivet.hp, 80.0 + pool, 0.001, "never more than the pool")


func test_a_landed_hit_heals_and_the_pool_fades() -> void:
	_arena.duel.step(_arena)
	_hurt(40.0)
	var foe: Fighter = _arena.spawn_guard(Vector2(5, 0))
	foe.max_hp = 50.0
	foe.hp = 50.0
	_arena.damage(foe, 1.0, _arena.rivet.id, &"gloria")
	_arena.duel.step(_arena)
	assert_almost_eq(_arena.rivet.hp, 60.0 + _t.per_hit, 0.001)
	for i: int in _t.hold_ticks + ceili(40.0 / _t.fade_per_tick):
		_arena.duel.step(_arena)
	assert_eq(_clock.reclaim.pool, 0.0)


func test_the_share_and_the_pay_grow_with_the_level() -> void:
	for i: int in OverclockTuning.MAX_LEVEL:
		assert_gt(_t.share[i + 1], _t.share[i])
		assert_gt(_t.pay_k[i + 1], _t.pay_k[i])
		assert_gte(_t.press[i + 1], _t.press[i])
		assert_gte(_t.gap_cut[i + 1], _t.gap_cut[i])


func test_a_cleared_wave_pays_by_the_level_held() -> void:
	var purse: RunPurse = RunPurse.shipped()
	var kinds: Array[StringName] = [&"swat", &"swat", &"swat", &"swat"]
	var tiers: Dictionary[StringName, int] = {&"swat": 4}
	var cold: int = purse.credit({}, kinds, tiers)
	purse.clock = _clock
	assert_eq(purse.credit({}, kinds, tiers), cold, "level 0 pays today's scrap")
	_raise_to(3)
	assert_eq(purse.credit({}, kinds, tiers), roundi(cold * _t.pay_k[3]))


func test_the_squad_presses_by_level_and_keeps_every_tell() -> void:
	var foe: Fighter = _arena.squad_ai.spawn_member(_arena, Vector2(8, 0), &"patrol_cop")
	var mind: SquadMind = _arena.squad_ai.mind_for(foe)
	var tell: int = mind.agent.arch.telegraph_ticks
	_arena.duel.step(_arena)
	assert_eq(mind.press, 0.0)
	_raise_to(3)
	foe.cooldown = tell + 60
	for i: int in 400:
		_arena.tick += 1
		_arena.duel.step(_arena)
	assert_almost_eq(mind.press, _t.press[3], 0.001)
	assert_eq(foe.cooldown, tell + 1, "the rest shortens only down to the tell")


func test_gunmen_answer_a_rush_from_its_level() -> void:
	assert_false(Overclock.answers_rush(_arena))
	_raise_to(_t.rush_answer_level)
	assert_true(Overclock.answers_rush(_arena))
	_arena.duel = null
	assert_false(Overclock.answers_rush(_arena), "off: today's behaviour")


func test_the_state_is_hashed() -> void:
	var before: StreamPeerBuffer = StreamPeerBuffer.new()
	_arena.duel.write_state(before)
	_beat(Duel.KILL)
	var after: StreamPeerBuffer = StreamPeerBuffer.new()
	_arena.duel.write_state(after)
	assert_ne(before.data_array, after.data_array)
