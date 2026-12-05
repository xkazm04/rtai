extends GutTest
## --boss-brain: a boss's blow meets Rivet's guard (BossGuard), a downed boss can be finished
## (BossFinish, --stance=on), and the boss bot's styles (BossBotStyle).

var _arena: CombatArena
var _fight: BossFight
var _brain: BossBrain
var _guard: PlayerGuard
var _table: BossBrainTable = BossBrainTable.shipped()


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	_arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat"))
	_arena.duel = Duel.make(true, false)
	var spec: BossSpec = BossSpec.shipped(&"king")
	_fight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2(3, 0))
	_fight.start()
	_brain = BossBrain.new(_fight, RngRegistry.new(3).stream(&"t"))
	_fight.brain = _brain
	_guard = PlayerGuard.new()
	_arena.guard = _guard
	_arena.rivet.pos = Vector2.ZERO
	_arena.rivet.facing = Vector2.RIGHT
	_guard.step(true, true)


func _blow(id: StringName, blockable: bool) -> BossAttack:
	var a: BossAttack = _fight.spec.attacks[id]
	a.blockable = blockable
	return a


func test_a_blocked_blow_chips_and_drains_the_guard() -> void:
	var a: BossAttack = _blow(&"coin_fan", true)
	var hit: float = BossGuard.meet(_arena, _fight, a, a.damage)
	assert_almost_eq(hit, a.damage * _table.chip_k, 0.001)
	var drained: float = a.damage * _table.drain_per_hp / _guard.tuning.meter_max
	assert_almost_eq(_guard.meter(), 1.0 - drained, 0.001)
	assert_eq(_brain.blocked, 1)
	assert_eq(_guard.melee_blocks, 1, "the guard's own block count: its spark plays")
	a.guard_drain = 7.0
	assert_eq(BossGuard.drain(a, _table), 7.0, "a row's guard_drain overrides")


func test_a_heavy_blow_breaks_the_guard_and_lands_in_full() -> void:
	var a: BossAttack = _blow(&"ram", false)
	assert_eq(a.tier, &"heavy")
	assert_eq(BossGuard.meet(_arena, _fight, a, a.damage), a.damage)
	assert_true(_guard.broken())
	assert_eq(_brain.guard_breaks, 1)


func test_the_guard_must_be_up_and_face_the_boss() -> void:
	var a: BossAttack = _blow(&"coin_fan", true)
	_arena.rivet.facing = Vector2.LEFT
	assert_eq(BossGuard.meet(_arena, _fight, a, a.damage), a.damage)
	_arena.rivet.facing = Vector2.RIGHT
	_guard.lower()
	assert_eq(BossGuard.meet(_arena, _fight, a, a.damage), a.damage)
	assert_eq(_guard.meter(), 1.0)


func test_without_the_brain_the_guard_is_ignored_as_today() -> void:
	var a: BossAttack = _blow(&"coin_fan", true)
	_fight.brain = null
	assert_eq(BossGuard.meet(_arena, _fight, a, a.damage), a.damage)
	assert_eq(_guard.meter(), 1.0)


func test_a_late_hit_is_no_blow() -> void:
	var a: BossAttack = _blow(&"coin_fan", true)
	_fight.late_hit = 5.0
	assert_eq(BossGuard.meet(_arena, _fight, a, 5.0), 5.0)


func _num(key: String) -> float:
	return BossAttack.opt(_fight.spec.stance, key, 0.0)


func _swing(melee: PlayerMelee) -> void:
	melee.combo.starts += 1
	_brain.finish.step(_arena, _fight, melee)


func test_a_finisher_needs_a_downed_boss() -> void:
	var melee: PlayerMelee = PlayerMelee.new()
	_brain.finish.step(_arena, _fight, melee)
	_swing(melee)
	assert_false(_brain.finish.active(), "he stands: a swing is a swing")
	assert_true(_fight.knock_down(150, _num("down_k")))
	_arena.rivet.facing = Vector2.LEFT
	_swing(melee)
	assert_false(_brain.finish.active(), "facing away")
	_arena.rivet.facing = Vector2.RIGHT
	_swing(melee)
	assert_true(_brain.finish.active())


func test_a_finisher_takes_finish_hp_and_rivet_cannot_be_hurt() -> void:
	var melee: PlayerMelee = PlayerMelee.new()
	_brain.finish.step(_arena, _fight, melee)
	assert_true(_fight.knock_down(150, _num("down_k")))
	_swing(melee)
	var before: float = _fight.body.hp
	var a: BossAttack = _fight.spec.attacks[&"ram"]
	assert_false(_arena.rivet.exposed)
	assert_eq(BossGuard.meet(_arena, _fight, a, a.damage), 0.0, "no blow lands on him")
	for i: int in _table.finish_hit:
		_brain.finish.step(_arena, _fight, melee)
	assert_almost_eq(before - _fight.body.hp, _num("finish_hp"), 0.001)
	assert_eq(_brain.finish.count, 1)
	assert_lte(_fight.down_ticks, _fight.t + _table.finish_tail, "he rises soon after")
	while _brain.finish.active():
		_brain.finish.step(_arena, _fight, melee)
	_swing(melee)
	assert_false(_brain.finish.active(), "one finisher per break")


func test_every_shipped_boss_with_a_stance_can_be_finished() -> void:
	for id: StringName in [&"king", &"servo"]:
		var spec: BossSpec = BossSpec.shipped(id)
		assert_gt(BossAttack.opt(spec.stance, "most", 0.0), 0.0, "%s has a stance" % id)
		assert_gt(BossAttack.opt(spec.stance, "finish_hp", 0.0), 0.0)


func test_bot_styles() -> void:
	assert_null(BossBotStyle.named(""), "no style: the bot as it was")
	assert_null(BossBotStyle.named("brawl"))
	var kite: BossBotStyle = BossBotStyle.named("kite")
	assert_gt(kite.hold_m(_fight), _table.when["kite_min_m"], "a kiter the brain reads as one")
	assert_gt(kite.fire_m(), kite.hold_m(_fight))
	var orbit: BossBotStyle = BossBotStyle.named("orbit")
	assert_between(orbit.hold_m(_fight), 7.0, 10.0)
	var hug: BossBotStyle = BossBotStyle.named("hug")
	var spot: Vector2 = _fight.body.pos - _fight.body.facing * 10.0
	assert_gt(hug.steer(Vector2.ZERO, _fight, spot).dot(_fight.body.facing), 0.0)
	var duel: BossBotStyle = BossBotStyle.named("duel")
	_fight.attack = _blow(&"coin_fan", true)
	_fight.state = BossFight.State.WINDUP
	assert_true(duel.stands(_fight, false) and duel.guards(_fight, false), "blocks a blockable")
	_fight.attack = _blow(&"ram", false)
	assert_false(duel.stands(_fight, true), "a heavy blow is dodged")
	_fight.attack = _fight.spec.attacks[&"charge"]
	assert_true(duel.stands(_fight, true), "parries a parryable with --stance")
	assert_false(duel.stands(_fight, false))
	assert_true(BossBotStyle.named("turtle").guards(_fight, false))
