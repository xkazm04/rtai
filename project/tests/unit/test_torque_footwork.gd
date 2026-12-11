extends GutTest
## Torque's feet under --boss-brain (TorqueFootwork, TorqueHop): the detour round cover, the hop
## that slips to Rivet's flank, and the rebuffed state the views show.

var _t: TorqueTuning = TorqueTuning.shipped()
var _fight: BossFight
var _brain: BossBrain
var _moves: TorqueMoves


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	_fight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	_moves = _fight.moves as TorqueMoves
	_moves.bind(_fight, RngRegistry.new(5))
	_brain = BossBrain.new(_fight, RngRegistry.new(5).stream(&"t"))
	_fight.brain = _brain
	_fight.start()


func _phrase() -> TorquePhrase:
	return TorquePhrase.new(_t, RngRegistry.new(7).stream(&"p"))


func test_a_walk_that_cover_stops_goes_round_it() -> void:
	var feet: TorqueFootwork = TorqueFootwork.new(_t)
	_brain.feed(_fight, Vector2(20.0, 0.0))
	var at: Vector2 = _fight.body.pos
	var calls: int = 0
	while feet.detours == 0 and calls < 100:
		feet.unstick(_fight, _brain, at, 1.7)
		calls += 1
	assert_eq(calls, TorqueFootwork.STUCK_TICKS + 1, "half a second against the car")
	feet.unstick(_fight, _brain, at, 1.7)
	var moved: Vector2 = _fight.body.pos - at
	assert_almost_eq(moved.length(), _t.detour_mps * SimClock.TICK_DT, 0.0001)
	assert_gt(absf(moved.y), absf(moved.x), "sideways round it, a little toward Rivet")
	_brain.feed(_fight, Vector2(_fight.body.pos.x + 2.0, _fight.body.pos.y))
	at = _fight.body.pos
	feet.unstick(_fight, _brain, at, 1.7)
	assert_eq(_fight.body.pos, at, "Rivet in reach: no detour")


func test_a_hop_slips_to_the_flank_four_times_in_ten() -> void:
	assert_eq(_t.hop_side_p, 0.4)
	var p: TorquePhrase = _phrase()
	assert_eq(p.slip(0.0, 65.0), 0.0, "never: straight back")
	var side: int = 0
	for i: int in 200:
		var turn: float = p.slip(_t.hop_side_p, _t.hop_side_deg)
		if turn != 0.0:
			side += 1
			assert_almost_eq(absf(turn), deg_to_rad(65.0), 0.0001)
	assert_between(side, 60, 100, "about 40 %% of 200 hops (got %d)" % side)
	var hop: TorqueHop = TorqueHop.new(_t)
	hop.begin(100, false, deg_to_rad(90.0))
	_brain.feed(_fight, _fight.body.pos + Vector2(2.0, 0.0))
	var from: Vector2 = _fight.body.pos
	hop.fly(_fight, _brain.seen)
	var moved: Vector2 = _fight.body.pos - from
	assert_almost_eq(moved.length(), _t.hop_mps * SimClock.TICK_DT, 0.0001)
	assert_almost_eq(moved.x, 0.0, 0.0001, "a quarter turn off the line back: across it")
	assert_eq(_fight.body.facing, Vector2.RIGHT, "still facing Rivet")


func test_rebuffed_he_is_reeling_and_only_then() -> void:
	_brain.feed(_fight, Vector2(2.0, 0.0))
	@warning_ignore("return_value_discarded")
	_fight.step(1, Vector2(2.0, 0.0), 0.6)
	assert_false(_moves.reeling())
	_moves.phrase.blow_done(0, false, true, false)
	assert_false(_moves.reeling(), "a breath he broke off for: his guard is up")
	_moves.phrase.press()
	_moves.phrase.blow_done(0, false, true, true)
	assert_true(_moves.reeling(), "a turned phrase: open")


func test_the_fight_opens_on_a_beat() -> void:
	assert_eq(_t.intro_ticks, BossAttack.ticks(0.9))
	assert_false(_moves.squaring_up(_fight), "no brain step yet")
	_brain.feed(_fight, Vector2(8.0, 0.0))
	@warning_ignore("return_value_discarded")
	_fight.step(1, Vector2(8.0, 0.0), 0.6)
	assert_true(_moves.squaring_up(_fight))
	var at: Vector2 = _fight.body.pos
	for i: int in _t.intro_ticks:
		@warning_ignore("return_value_discarded")
		_fight.step(2 + i, Vector2(8.0, 0.0), 0.6)
		assert_eq(_fight.state, BossFight.State.IDLE, "nothing starts in the beat")
	assert_eq(_fight.body.pos, at, "and he stands where he stood")
	assert_false(_moves.squaring_up(_fight), "then the fight is on")
