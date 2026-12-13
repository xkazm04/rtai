extends GutTest
## n39 unify: BossDuelState, the duel's state in one word for views and sound.

var _arena: CombatArena
var _fight: BossFight
var _stance: BossStance
var _guard: PlayerGuard
var _tick: int = 0


func after_each() -> void:
	LaunchArgs.parse()


func _enrol(flags: PackedStringArray, id: StringName = &"krump") -> BossDefence:
	var bus: EventBus = autofree(EventBus.new())
	var rng: RngRegistry = RngRegistry.new(3)
	_arena = CombatArena.new(CombatTuning.shipped(), bus, rng.stream(&"combat"))
	var spec: BossSpec = BossSpec.shipped(id)
	_fight = BossFight.new(spec, rng.stream(spec.rng), Vector2(2, 0))
	_fight.start()
	_fight.moves = BossMoves.new()
	_fight.brain = BossBrain.new(_fight, rng.stream(&"brain"))
	_arena.rivet.pos = Vector2.ZERO
	_arena.rivet.facing = Vector2.RIGHT
	_guard = PlayerGuard.new()
	_arena.guard = _guard
	LaunchArgs.parse(flags)
	_stance = BossStance.enrol(_arena, _fight)
	DuelParry.arm(_arena, _guard)
	_fight.attack = BossAttack.new()
	_fight.attack.parryable = true
	_fight.attack.shape = BossAttack.Shape.CIRCLE
	_fight.attack.radius_m = 4.0
	_fight.attack.damage = 10.0
	_fight.attack.windup = 30
	_fight.attack.lock = 10
	_fight.attack.recovery = 30
	_fight.attack.punish = 20
	_tick = 0
	return _stance.defence if _stance != null else null


func _step() -> void:
	_tick += 1
	if _stance != null:
		_stance.step(_arena, _fight)
	@warning_ignore("return_value_discarded")
	_fight.step(_tick, Vector2.ZERO, 0.5)


func test_a_tell_reads_tracking_then_planted_then_striking() -> void:
	assert_null(_enrol(["--boss-brain=on"]), "no defence layer without the stack")
	assert_eq(BossDuelState.of(_fight), BossDuelState.IDLE)
	_fight.begin(_fight.attack, Vector2.ZERO)
	_fight.locked = false
	assert_eq(BossDuelState.of(_fight), BossDuelState.TRACKING)
	for i: int in 25:
		_step()
	assert_eq(BossDuelState.of(_fight), BossDuelState.PLANTED)
	for i: int in 6:
		_step()
	assert_eq(BossDuelState.of(_fight), BossDuelState.STRIKING)
	assert_eq(BossDuelState.perfect_age(_fight), -1)
	assert_false(BossDuelState.braced(_fight))


func test_a_landed_blow_recovers_and_a_parried_one_staggers() -> void:
	var d: BossDefence = _enrol(["--duel-stack=on", "--boss=krump"])
	_fight.state = BossFight.State.ACTIVE
	_fight.landed = true
	_fight.cut_short()
	_step()
	assert_eq(BossDuelState.of(_fight), BossDuelState.RECOVERING)
	assert_false(BossParryFlash.perfect(_stance))
	assert_eq(BossDuelState.window_left(_fight), 0)
	_fight.state = BossFight.State.ACTIVE
	for i: int in 4:
		_guard.step(true, true)
	assert_eq(_stance.meet(_arena, _fight, 10.0), 0.0)
	assert_eq(BossDuelState.perfect_age(_fight), 0, "the tick of the perfect parry")
	assert_true(BossParryFlash.perfect(_stance), "the full star")
	_step()
	assert_eq(BossDuelState.of(_fight), BossDuelState.STAGGERED)
	assert_eq(BossDuelState.window_left(_fight), _fight.attack.punish - _fight.t)
	for i: int in 3:
		_step()
	assert_true(d.own.reeling())
	var hold: int = BossDuelRow.shipped(&"krump").perfect_hold
	assert_between(BossDuelState.window_left(_fight), hold, hold + _fight.attack.punish)
	assert_eq(BossDuelState.perfect_age(_fight), 4)
	while _fight.state == BossFight.State.RECOVER:
		_step()
	assert_eq(BossDuelState.of(_fight), BossDuelState.IDLE)


func test_down_is_guard_broken_and_the_brace_overlays() -> void:
	var d: BossDefence = _enrol(["--duel-stack=on", "--boss=krump"])
	_fight.attack.windup = 600
	_fight.state = BossFight.State.WINDUP
	for i: int in d.own.row.brace_hits + 2:
		d.contact(true)
		_step()
	assert_true(BossDuelState.braced(_fight))
	assert_true(_fight.knock_down(40, 1.0))
	assert_eq(BossDuelState.of(_fight), BossDuelState.GUARD_BROKEN)
	assert_eq(BossDuelState.window_left(_fight), 40)
	_step()
	assert_false(BossDuelState.braced(_fight), "a broken guard is never braced")
	_fight.state = BossFight.State.CHECK
	assert_eq(BossDuelState.of(_fight), BossDuelState.CHECKED)


func _parry(guard_ticks: int) -> void:
	_fight.state = BossFight.State.ACTIVE
	for i: int in guard_ticks:
		_guard.step(true, true)
	assert_eq(_stance.meet(_arena, _fight, 10.0), 0.0)


func test_every_parried_boss_reads_parried_for_the_same_ticks_and_tells_nothing_inside() -> void:
	for id: StringName in BossDefenceTable.IDS:
		var d: BossDefence = _enrol(["--duel-stack=on", "--boss=%s" % id], id)
		_fight.attack.recovery = 15  # a jab: shorter than the read
		_fight.attack.punish = 18
		_parry(8)
		assert_eq(d.perfect_parries, 0, "an ordinary timed parry")
		assert_eq(BossDuelState.parried_age(_fight), 0, id)
		assert_almost_eq(BossDuelState.parried_k(_fight), 1.0, 0.001)
		var n: int = 0
		while _fight.state == BossFight.State.RECOVER and n < 200:
			_step()
			n += 1
		assert_between(n, BossDuelState.PARRIED_TICKS, BossDuelState.PARRIED_TICKS + 1, id)
		assert_eq(BossDuelState.parried_age(_fight), -1, "%s: the read is over as he is free" % id)
		assert_eq(BossDuelState.parried_k(_fight), 0.0)


func test_a_long_recovery_is_not_stretched_and_the_base_layers_keep_their_length() -> void:
	var d: BossDefence = _enrol(["--duel-stack=on", "--boss=krump"])
	_fight.attack.recovery = 50
	_parry(8)
	var n: int = 0
	while _fight.state == BossFight.State.RECOVER and n < 200:
		_step()
		n += 1
	assert_eq(n, 50, "longer than the read already: his own length")
	d = _enrol(["--boss-brain=on", "--defence-pays=on", "--stance=on"])
	assert_null(d.own)
	_fight.attack.recovery = 15
	_parry(8)
	assert_eq(BossDuelState.parried_age(_fight), 0, "the read exists without the stack")
	n = 0
	while _fight.state == BossFight.State.RECOVER and n < 200:
		_step()
		n += 1
	assert_eq(n, 15, "no floor without the stack")


func test_opened_is_a_perfect_parry_only_and_the_counter_is_the_first_hit_in_it() -> void:
	var d: BossDefence = _enrol(["--duel-stack=on", "--boss=krump"])
	_parry(8)
	assert_false(d.perfect(_guard.parry, false), "eight ticks into the guard is not perfect")
	assert_false(BossDuelState.opened(_fight), "an ordinary parry staggers, it does not open")
	assert_eq(d.earned, BossDefence.NEVER)
	d.contact(true)
	_step()
	assert_eq(BossDuelState.counter_age(_fight), -1, "no counter without an opening")
	d = _enrol(["--duel-stack=on", "--boss=krump"])
	_fight.state = BossFight.State.ACTIVE
	for i: int in 4:
		_guard.step(true, true)
	assert_true(d.perfect(_guard.parry, false), "the one function that judges it")
	assert_eq(_stance.meet(_arena, _fight, 10.0), 0.0)
	assert_true(BossDuelState.opened(_fight), "from the tick of the perfect parry")
	assert_eq(d.earned, _fight.now(), "the views' perfect tick moves for his own answer too")
	_step()
	assert_true(BossDuelState.opened(_fight))
	assert_eq(BossDuelState.counter_age(_fight), -1)
	d.contact(true)
	_step()
	assert_eq(BossDuelState.counter_age(_fight), 1, "Rivet's first hit in the opening")
	d.contact(true)
	_step()
	assert_eq(BossDuelState.counter_age(_fight), 2, "one counter per opening")
	while _fight.state == BossFight.State.RECOVER:
		_step()
	assert_false(BossDuelState.opened(_fight), "closed when he is free again")
