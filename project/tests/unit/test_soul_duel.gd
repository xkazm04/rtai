extends GutTest
## n39 ghosts, round 2: the soul's hold on a boss (SoulDuel). A paid perfect parry of the
## boss's own blow holds his recovery clock hold_ticks longer inside its punish window; a blow
## that was not his, or a window that is not open, earns nothing.

var _fight: BossFight
var _duel: SoulDuel
var _tuning: SoulsN39
var _tick: int = 0


func before_each() -> void:
	var rng: RngRegistry = RngRegistry.new(3)
	var spec: BossSpec = BossSpec.shipped(&"krump")
	_fight = BossFight.new(spec, rng.stream(spec.rng), Vector2(2, 0))
	_fight.start()
	_fight.moves = BossMoves.new()
	_fight.attack = BossAttack.new()
	_fight.attack.shape = BossAttack.Shape.CIRCLE
	_fight.attack.radius_m = 4.0
	_fight.attack.damage = 10.0
	_fight.attack.windup = 30
	_fight.attack.lock = 10
	_fight.attack.recovery = 40
	_fight.attack.punish = 20
	_duel = SoulDuel.new()
	_tuning = SoulsN39.shipped()
	_tick = 0


func _step() -> void:
	_tick += 1
	_duel.step_on(_fight)
	@warning_ignore("return_value_discarded")
	_fight.step(_tick, Vector2.ZERO, 0.5)


func _until(state: BossFight.State) -> void:
	for i: int in 200:
		if _fight.state == state:
			return
		_step()
	fail_test("never reached the state")


## Ticks his recovery lasts from now (he must be striking).
func _recovery_ticks() -> int:
	_until(BossFight.State.RECOVER)
	var n: int = 0
	while _fight.state == BossFight.State.RECOVER and n < 400:
		_step()
		n += 1
	return n


func test_a_parry_of_his_blow_holds_his_recovery_hold_ticks_longer() -> void:
	_fight.begin(_fight.attack, Vector2.ZERO)
	_until(BossFight.State.ACTIVE)
	var plain: int = _recovery_ticks()
	_fight.begin(_fight.attack, Vector2.ZERO)
	_until(BossFight.State.ACTIVE)
	assert_true(_duel.begin_on(_fight, _tuning), "he is striking: the parried blow is his")
	assert_eq(_recovery_ticks(), plain + _tuning.duel_hold_ticks)
	assert_eq(_duel.held_ticks, _tuning.duel_hold_ticks)
	assert_eq(_duel.left, 0)
	assert_eq(_duel.holds, 1)


func test_the_clock_only_stands_inside_the_punish_window() -> void:
	_fight.begin(_fight.attack, Vector2.ZERO)
	_until(BossFight.State.ACTIVE)
	assert_true(_duel.begin_on(_fight, _tuning))
	_until(BossFight.State.RECOVER)
	var seen: Dictionary[int, bool] = {}
	while _duel.left > 0 and _fight.state == BossFight.State.RECOVER:
		_step()
		seen[_fight.t] = true
	for t: int in seen:
		assert_lte(t, _fight.attack.punish + 1, "never held past the punish window")


func test_no_hold_for_a_parry_that_was_not_of_his_blow() -> void:
	assert_false(_duel.begin_on(_fight, _tuning), "he is idle: some add's round was parried")
	_fight.begin(_fight.attack, Vector2.ZERO)
	assert_eq(_fight.state, BossFight.State.WINDUP)
	assert_false(_duel.begin_on(_fight, _tuning), "his blow has not come yet")
	assert_false(_duel.begin_on(null, _tuning), "the street has no boss fight")
	assert_eq(_duel.holds, 0)


func test_a_hold_is_lost_when_the_recovery_ends_or_never_comes() -> void:
	_fight.begin(_fight.attack, Vector2.ZERO)
	_until(BossFight.State.ACTIVE)
	assert_true(_duel.begin_on(_fight, _tuning))
	_until(BossFight.State.RECOVER)
	_step()
	_fight.state = BossFight.State.IDLE
	_step()
	assert_eq(_duel.left, 0, "he left the recovery: nothing is owed any more")
	_fight.begin(_fight.attack, Vector2.ZERO)
	_until(BossFight.State.ACTIVE)
	assert_true(_duel.begin_on(_fight, _tuning))
	_fight.state = BossFight.State.WINDUP
	for i: int in _tuning.duel_wait_ticks + 1:
		_duel.step_on(_fight)
	assert_eq(_duel.left, 0, "the soul does not wait for ever")


func test_a_paid_parry_that_holds_the_boss_shows_one_teal_ring() -> void:
	# Round 4: in a duel the chain round the boss is that parry's ring; Rivet's ring stays away.
	assert_true(SoulAnswerView.shows_ring(100, false, 100), "the street: Rivet's closing ring")
	assert_false(SoulAnswerView.shows_ring(100, true, 100), "a hold began: the chain only")
	assert_false(SoulAnswerView.shows_ring(100, true, 110))
	assert_false(SoulAnswerView.shows_ring(-1, false, 5), "never paid")
	assert_false(SoulAnswerView.shows_ring(100, false, 100 + SoulAnswerView.RING_TICKS))


func test_the_chain_closes_holds_and_springs_open() -> void:
	assert_eq(SoulDuelView.chain(0, -1), Vector2(1.0, 1.0))
	assert_eq(SoulDuelView.chain(SoulDuelView.CLOSE_TICKS, -1), Vector2(0.0, 1.0))
	assert_eq(SoulDuelView.chain(40, SoulDuelView.OPEN_TICKS), Vector2(2.0, 0.0))


func test_the_riding_mote_comes_back_in_and_stays_on_its_orbit() -> void:
	assert_eq(SoulRideView.back_k(0), 0.0)
	assert_eq(SoulRideView.back_k(SoulRideView.BACK_TICKS), 1.0)
	for tick: int in SoulRideView.TURN_TICKS:
		assert_lte(SoulRideView.orbit(tick).length(), SoulRideView.ORBIT_M + 0.001)
	assert_eq(SoulRideView.orbit(0), SoulRideView.orbit(SoulRideView.TURN_TICKS))
