extends GutTest
## n39 unify: under --duel-stack a perfect parry and a stream of hits have one owner per boss.

const STACK: PackedStringArray = ["--duel-stack=on", "--boss=king"]

var _arena: CombatArena
var _fight: BossFight
var _stance: BossStance
var _guard: PlayerGuard
var _tick: int = 0


func after_each() -> void:
	LaunchArgs.parse()


func _enrol(id: StringName, flags: PackedStringArray, own_moves: bool = false) -> BossDefence:
	var bus: EventBus = autofree(EventBus.new())
	var rng: RngRegistry = RngRegistry.new(3)
	_arena = CombatArena.new(CombatTuning.shipped(), bus, rng.stream(&"combat"))
	var spec: BossSpec = BossSpec.shipped(id)
	_fight = BossFight.new(spec, rng.stream(spec.rng), Vector2(2, 0))
	_fight.start()
	if not own_moves:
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
	_fight.attack.recovery = 30
	_fight.attack.punish = 20
	_fight.state = BossFight.State.ACTIVE
	_tick = 0
	return _stance.defence


func _step() -> void:
	_tick += 1
	_stance.step(_arena, _fight)
	@warning_ignore("return_value_discarded")
	_fight.step(_tick, Vector2.ZERO, 0.5)


func _parry(guard_ticks: int) -> void:
	for i: int in guard_ticks:
		_guard.step(true, true)
	assert_eq(_stance.meet(_arena, _fight, 10.0), 0.0)


func _recovery_ticks() -> int:
	var n: int = 0
	while _fight.state == BossFight.State.RECOVER and n < 400:
		_step()
		n += 1
	return n


func test_without_the_stack_the_shared_layer_owns_everything() -> void:
	var d: BossDefence = _enrol(&"king", ["--boss-brain=on", "--defence-pays=on"])
	assert_null(d.own)
	_parry(4)
	_step()
	_step()
	assert_eq(_fight.state, BossFight.State.DOWN, "the n38 opening, untouched")


func test_a_perfect_parry_on_a_boss_that_answers_it_himself_holds_his_recovery_open() -> void:
	var d: BossDefence = _enrol(&"krump", STACK)
	var row: BossDuelRow = BossDuelRow.shipped(&"krump")
	assert_eq(row.perfect, BossDuelRow.OWN, "this test reads Krump's row")
	_parry(5)
	var plain: int = _recovery_ticks()
	assert_eq(d.perfect_parries, 0)
	d = _enrol(&"krump", STACK)
	_parry(4)
	assert_eq(d.perfect_parries, 1)
	_step()
	_step()
	assert_eq(_fight.state, BossFight.State.RECOVER, "no shared knock-down: his own answer plays")
	assert_false(d.riposte)
	_step()
	_step()
	assert_true(d.own.reeling())
	assert_eq(d.own.paid, 1)
	assert_gt(_fight.hurt(1.0), 1.0 - 0.001, "held inside the punish window")
	assert_eq(_recovery_ticks() + 4, plain + row.perfect_hold, "exactly the row's hold longer")


func test_a_perfect_parry_costs_his_stance_the_rows_factor_and_is_read_once() -> void:
	var d: BossDefence = _enrol(&"krump", STACK)
	var row: BossDuelRow = BossDuelRow.shipped(&"krump")
	_parry(4)
	assert_eq(d.own.take_k(), 1.0, "BossStance.meet already took the factor")
	var cost: float = BossAttack.opt(_fight.spec.stance, "parry", 0.0)
	assert_gt(cost, 0.0)
	assert_almost_eq(_stance._owed, cost * row.perfect_k, 0.001)
	d = _enrol(&"krump", STACK)
	_parry(5)
	assert_almost_eq(_stance._owed, cost, 0.001, "an ordinary parry costs what it did")


func test_a_boss_with_a_reel_of_his_own_has_it_lengthened() -> void:
	var d: BossDefence = _enrol(&"king", STACK, true)
	var king: KingMoves = _fight.moves as KingMoves
	var row: BossDuelRow = BossDuelRow.shipped(&"king")
	assert_eq(row.perfect, BossDuelRow.OWN, "this test reads the King's row")
	_fight.cut_short()
	assert_true(d.own.pays(_fight, false))
	for i: int in 3:
		_step()
	assert_eq(_fight.state, BossFight.State.RECOVER)
	assert_between(king.wits.stagger.left, row.perfect_hold - 2, row.perfect_hold)
	assert_true(king.wits.stagger.reeling(), "the pose is his stagger")
	assert_false(d.own.reeling(), "his stagger holds the clock, not a second hold on top")


func test_a_perfect_roll_earns_the_hold_only_when_the_blow_then_misses() -> void:
	var d: BossDefence = _enrol(&"krump", STACK)
	_fight.cut_short()
	_fight.was_met = true
	_fight.landed = true
	assert_true(d.own.pays(_fight, true), "his own rules judge a roll, never the shared opening")
	for i: int in 4:
		_step()
	assert_false(d.own.reeling(), "the blow outlasted the roll and landed: nothing earned")
	assert_eq(d.own.paid, 0)
	d = _enrol(&"krump", STACK)
	_fight.cut_short()
	_fight.was_met = true
	assert_true(d.own.pays(_fight, true))
	for i: int in 4:
		_step()
	assert_true(d.own.reeling(), "he swung through the roll and missed: over-committed")
	assert_true(BossDefenceOwn.answers(d))
	assert_false(BossDefenceOwn.answers(null))


func test_the_stream_owner_is_the_rows() -> void:
	var d: BossDefence = _enrol(&"king", STACK)
	assert_true(d.own.stream == (BossDuelRow.shipped(&"king").stream == BossDuelRow.OWN))
	d.own.stream = true
	_fight.state = BossFight.State.IDLE
	for i: int in 12:
		d.contact(true)
		_step()
	assert_false(d.braced, "his own stance block answers: no shared brace")
	assert_eq(d.braces, 0)
	d = _enrol(&"king", STACK)
	d.own.stream = false
	_fight.state = BossFight.State.IDLE
	for i: int in 12:
		d.contact(true)
		_step()
	assert_true(d.braced, "the shared brace answers")


func test_a_window_rivet_earned_never_braces_and_wears_the_bosses_own_stance() -> void:
	var d: BossDefence = _enrol(&"king", STACK)
	d.own.stream = false
	_fight.state = BossFight.State.IDLE
	for i: int in 6:
		d.contact(true)
		_step()
	assert_true(d.braced)
	_fight.state = BossFight.State.ACTIVE
	_fight.landed = true
	_fight.cut_short()
	_step()
	assert_true(d.braced, "his blow landed: no window, the brace stays up")
	assert_false(d.own.his_stance(_fight))
	_fight.state = BossFight.State.ACTIVE
	_fight.landed = false
	_fight.cut_short()
	_step()
	assert_false(d.braced, "he swung at nothing: the brace is down for the punish window")
	assert_true(d.own.his_stance(_fight))
	for i: int in 6:
		d.contact(true)
		_step()
	assert_false(d.braced, "hits in the earned window never raise it")
	_fight.t = _fight.attack.punish + 1
	assert_false(d.own.his_stance(_fight), "past the punish window the brace owns a stream again")
