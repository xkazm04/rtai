extends GutTest
## The duel bot (BossBotStyle `duel`, BossBotDuel): he swings in reach, answers each tell once
## (parry, block or dodge), raises the guard only just before a blow that will reach him, saves
## the guard meter, and fights an add in reach first.

var _arena: CombatArena
var _fight: BossFight
var _duel: BossBotDuel
var _guard: PlayerGuard


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	_arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat"))
	_arena.duel = Duel.make(true, false)
	var spec: BossSpec = BossSpec.shipped(&"king")
	_fight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2(3, 0))
	_fight.start()
	_fight.brain = BossBrain.new(_fight, RngRegistry.new(3).stream(&"t"))
	_guard = PlayerGuard.new()
	_arena.guard = _guard
	_arena.rivet.pos = Vector2.ZERO
	_arena.rivet.facing = Vector2.RIGHT
	_duel = BossBotDuel.new(_arena, _fight, RngRegistry.new(3).stream(BossBotDuel.STREAM))


## A cone blow from the boss at Rivet: `windup` ticks of tell, `t` ticks in.
func _tell(blockable: bool, parryable: bool, t: int = 0) -> BossAttack:
	var a: BossAttack = BossAttack.new()
	a.id = &"jab"
	a.shape = BossAttack.Shape.CONE
	a.range_m = 5.0
	a.arc_deg = 90.0
	a.windup = 30
	a.damage = 10.0
	a.blockable = blockable
	a.parryable = parryable
	_fight.attack = a
	_fight.state = BossFight.State.WINDUP
	_fight.t = t
	_fight.origin = _fight.body.pos
	_fight.aim = Vector2.LEFT
	_fight.landed = false
	return a


func _begin(blockable: bool, parryable: bool) -> void:
	assert_not_null(_tell(blockable, parryable))


func test_swings_in_reach_between_blows_and_not_out_of_reach() -> void:
	_fight.state = BossFight.State.RECOVER
	_fight.attack = _fight.spec.attacks[&"press_slam"]
	assert_true(_duel.swings(_fight, 0), "in reach of a recovering boss")
	assert_false(_duel.swings(_fight, 1), "one press every SWING_EVERY ticks")
	_arena.rivet.pos = Vector2(-10, 0)
	assert_false(_duel.swings(_fight, 0), "out of reach: no whiff")
	assert_true(_duel.fires(_fight), "a long gap: he shoots while he closes")
	_arena.rivet.pos = Vector2.ZERO
	assert_false(_duel.fires(_fight), "in his face the gun is quiet")


func test_blocks_a_blockable_blow_late_and_only_when_it_reaches() -> void:
	var a: BossAttack = _tell(true, false)
	assert_false(_duel.swings(_fight, 1))
	assert_true(_duel.stands(_fight), "a blockable blow is stood up to")
	assert_false(_duel.guards(_fight), "not yet: the guard is no turtle's")
	_fight.t = a.windup - BossBotDuel.BLOCK_EARLY
	assert_true(_duel.guards(_fight), "up just before it lands")
	_arena.rivet.pos = Vector2(-20, 0)
	assert_false(_duel.guards(_fight), "out of its zone: no guard")


func test_the_answer_stands_through_the_active_window() -> void:
	var a: BossAttack = _tell(true, false)
	assert_false(_duel.swings(_fight, 1))
	_fight.t = a.windup - 1
	assert_false(_duel.swings(_fight, 1))
	_guard.strain(_guard.tuning.meter_max * 0.95, true)
	_fight.state = BossFight.State.ACTIVE
	_fight.t = 0
	assert_false(_duel.swings(_fight, 1))
	assert_true(_duel.stands(_fight), "no second thoughts as the blow lands")
	assert_true(_duel.guards(_fight))
	var blocks: int = _duel.answers.get(BossBotDuel.Answer.BLOCK, 0)
	assert_eq(blocks, 1, "one answer per tell")


func test_a_drained_guard_dodges_instead() -> void:
	_guard.strain(_guard.tuning.meter_max * (1.0 - BossBotDuel.METER_SPARE), true)
	_begin(true, false)
	assert_false(_duel.swings(_fight, 1))
	assert_false(_duel.stands(_fight), "the meter cannot pay: BossBot's dodge takes it")
	assert_false(_duel.guards(_fight))


func test_without_the_brain_a_blockable_blow_is_dodged() -> void:
	_fight.brain = null
	_begin(true, false)
	assert_false(_duel.swings(_fight, 1))
	assert_false(_duel.stands(_fight), "--boss-brain off: the guard does not take a boss blow")


func test_parries_most_parryable_blows_with_the_stance_on() -> void:
	_begin(false, true)
	assert_false(_duel.swings(_fight, 1))
	assert_false(_duel.stands(_fight), "--stance off: nothing to parry with")
	_duel.stance = BossStance.new()
	var parried: int = 0
	for i: int in 200:
		var a: BossAttack = _tell(false, true, 0)
		assert_false(_duel.swings(_fight, 1))
		if _duel.stands(_fight):
			parried += 1
			assert_false(_duel.guards(_fight), "the tell's start is too early")
			_fight.t = a.windup - BossBotDuel.PARRY_EARLY
			assert_true(_duel.guards(_fight))
	assert_between(float(parried) / 200.0, BossBotDuel.PARRY_P - 0.1, BossBotDuel.PARRY_P + 0.1)


func test_an_unarmed_parry_window_is_not_trusted() -> void:
	_duel.stance = BossStance.new()
	var rearm: int = StanceTable.shipped().rearm_ticks
	for i: int in 50:
		_guard.step(true, true)
		_fight.state = BossFight.State.IDLE
		assert_false(_duel.swings(_fight, 1), "the guard was just up")
		var a: BossAttack = _tell(false, true)
		a.windup = rearm + BossBotDuel.PARRY_EARLY - 2
		assert_false(_duel.swings(_fight, 1))
		assert_false(_duel.stands(_fight), "the window will not be rearmed in time: he dodges")


func test_a_landed_parry_arms_the_next_raise_once() -> void:
	_duel.stance = BossStance.new()
	var rearm: int = StanceTable.shipped().rearm_ticks
	var trusted: int = 0
	for i: int in 50:
		_guard.step(true, true)
		_fight.state = BossFight.State.IDLE
		assert_false(_duel.swings(_fight, 1))
		_duel.stance.parries += 1
		_guard.step(false, true)
		var a: BossAttack = _tell(false, true)
		a.windup = rearm + BossBotDuel.PARRY_EARLY - 2
		assert_false(_duel.swings(_fight, 1))
		trusted += 1 if _duel.stands(_fight) else 0
	assert_gt(trusted, 25, "a parry that landed waives the wait")


func test_a_heavy_blow_is_left_to_the_dodge() -> void:
	var a: BossAttack = _tell(false, false, BossBot.REACT_TICKS)
	a.tier = &"heavy"
	assert_false(_duel.swings(_fight, 0), "no swing into a blow he must leave")
	assert_false(_duel.stands(_fight))
	var dodged: int = _duel.answers.get(BossBotDuel.Answer.DODGE, 0)
	assert_eq(dodged, 1)


func test_eta_adds_a_charge_run() -> void:
	var a: BossAttack = _tell(false, true, 0)
	assert_eq(BossBotDuel.eta(_fight, Vector2.ZERO, 0.6), a.windup)
	a.shape = BossAttack.Shape.CHARGE
	a.move_mps = 12.0
	a.width_m = 1.0
	_fight.aim = Vector2.LEFT
	_fight.body.pos = Vector2(13, 0)
	assert_gt(BossBotDuel.eta(_fight, Vector2.ZERO, 0.6), a.windup + 40, "the run to him counts")


func test_the_style_binds_only_the_duel_bot() -> void:
	assert_null(BossBotStyle.named("kite").duel)
	var s: BossBotStyle = BossBotStyle.named("duel")
	s.duel = _duel
	assert_almost_eq(s.hold_m(_fight), _fight.body.radius_m + _arena.rivet.radius_m + 0.5, 0.01)
	assert_eq(s.strafe(), BossBotDuel.STRAFE)


func test_a_human_duellist_reads_late_or_not_at_all() -> void:
	_duel.human = BossBotRead.new(RngRegistry.new(11).stream(&"boss_bot"))
	var read: int = 0
	var late: int = 0
	for i: int in 60:
		_fight.state = BossFight.State.IDLE
		_see()  # the tell ends: the reader forgets it
		var a: BossAttack = _tell(true, false)
		_fight.t = 0
		_see()
		late += 1 if _duel.stands(_fight) else 0  # t = 0: nobody has read it yet
		_fight.t = a.windup
		_see()
		read += 1 if _duel.stands(_fight) else 0
	assert_eq(late, 0, "no one answers a tell in its first tick")
	assert_between(read, 25, 55, "about READ_P of the tells are read (%d of 60)" % read)


func _see() -> void:
	assert_not_null(_duel.swings(_fight, 1))
