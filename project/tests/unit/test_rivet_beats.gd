extends GutTest
## n39 rivet: the defence beats on Rivet's body (RivetBeats), as pure state.


func _len(beat: RivetBeats.Beat) -> int:
	var ticks: int = RivetBeats.LENGTH[beat]
	return ticks


func _run(feel: RivetBeats, ticks: int) -> void:
	for i: int in ticks:
		feel.step()


func test_idle_draws_nothing() -> void:
	var feel: RivetBeats = RivetBeats.new()
	assert_eq(RivetBeatPose.push(feel), Vector2.ZERO)
	assert_eq(RivetBeatPose.slide(feel), Vector2.ZERO)
	assert_eq(RivetBeatPose.scale(feel), Vector2.ONE)
	assert_eq(RivetBeatPose.glow(feel), 0.0)
	assert_eq(feel.guard_phase(-1), -1)


func test_block_rocks_him_back_and_settles() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_guard(false, false, Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.BLOCK)
	assert_lt(RivetBeatPose.push(feel).x, -0.15, "leans away from the blow on contact")
	assert_lt(RivetBeatPose.slide(feel).x, -0.05, "and is shoved back")
	assert_lt(RivetBeatPose.scale(feel).y, 1.0, "squashed by it")
	assert_eq(feel.guard_phase(-1), 2, "the cross-block shows at once")
	assert_eq(RivetBeatPose.glow(feel), 0.0, "a plain block lights nothing")
	_run(feel, _len(RivetBeats.Beat.BLOCK))
	assert_eq(feel.beat, RivetBeats.Beat.NONE)
	assert_eq(RivetBeatPose.push(feel), Vector2.ZERO)


func test_parry_flares_the_collar_and_perfect_tops_it() -> void:
	var parry: RivetBeats = RivetBeats.new()
	parry.on_guard(true, false, Vector2.RIGHT)
	assert_eq(parry.beat, RivetBeats.Beat.PARRY)
	var perfect: RivetBeats = RivetBeats.new()
	perfect.on_guard(true, true, Vector2.RIGHT)
	assert_eq(perfect.beat, RivetBeats.Beat.PERFECT)
	assert_gt(RivetBeatPose.glow(parry), 0.5)
	assert_gt(RivetBeatPose.glow(perfect), RivetBeatPose.glow(parry))
	assert_gt(
		RivetBeatPose.scale(perfect).x, RivetBeatPose.scale(parry).x, "the perfect one pops bigger"
	)
	assert_lt(RivetBeatPose.push(parry).x, 0.0, "a parry gives a little")
	assert_gt(RivetBeatPose.push(perfect).x, 0.0, "a perfect one shoves into the blow")


func test_perfect_without_an_opening_just_ends() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_guard(true, true, Vector2.RIGHT)
	_run(feel, _len(RivetBeats.Beat.PERFECT))
	assert_eq(feel.beat, RivetBeats.Beat.NONE)


func test_perfect_with_an_opening_becomes_the_counter_stance() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_guard(true, true, Vector2.RIGHT)
	feel.step()
	feel.on_opening(false, Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.PERFECT, "the pop is not cut short")
	_run(feel, _len(RivetBeats.Beat.PERFECT))
	assert_eq(feel.beat, RivetBeats.Beat.READY)
	_run(feel, 8)
	assert_gt(RivetBeatPose.push(feel).x, 0.2, "he leans at the foe")
	assert_gt(RivetBeatPose.glow(feel), 0.15, "the collar stays lit")
	feel.posed = true
	assert_eq(feel.guard_phase(-1), 1, "standing, he crouches")
	feel.posed = false
	assert_eq(feel.guard_phase(-1), -1, "walking, the walk shows")


func test_a_roll_through_a_blow_pops_then_readies() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_opening(true, Vector2.LEFT)
	assert_eq(feel.beat, RivetBeats.Beat.PERFECT)
	_run(feel, _len(RivetBeats.Beat.PERFECT))
	assert_eq(feel.beat, RivetBeats.Beat.READY)
	assert_lt(feel.dir.x, 0.0)


func test_the_answering_swing_winds_lunges_and_hangs() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_opening(false, Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.READY)
	feel.on_swing(true, false, Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.WIND)
	_run(feel, 5)
	assert_lt(RivetBeatPose.push(feel).x, -0.2, "pulls back first")
	feel.on_swing(false, true, Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.LUNGE)
	_run(feel, _len(RivetBeats.Beat.LUNGE))
	assert_eq(feel.beat, RivetBeats.Beat.READY, "the cut missed: the opening is still live")
	feel.on_swing(true, false, Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.WIND, "so the next swing is an answer too")
	feel.on_swing(false, true, Vector2.RIGHT)
	assert_gt(RivetBeatPose.push(feel).x, 0.3, "then throws his weight in")
	feel.on_finish(Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.IMPACT)
	var at_contact: float = RivetBeatPose.push(feel).x
	_run(feel, RivetBeats.IMPACT_HOLD - 1)
	assert_gt(RivetBeatPose.push(feel).x, 0.35, "and hangs on the contact")
	_run(feel, _len(RivetBeats.Beat.IMPACT))
	assert_eq(feel.beat, RivetBeats.Beat.NONE)
	assert_gt(at_contact, 0.35)


func test_the_opening_runs_out() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_opening(false, Vector2.RIGHT)
	_run(feel, _len(RivetBeats.Beat.READY))
	assert_eq(feel.beat, RivetBeats.Beat.NONE)
	feel.on_swing(true, false, Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.NONE, "a swing after it is a plain swing")


func test_the_answer_landing_closes_the_opening() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_opening(false, Vector2.RIGHT)
	feel.on_finish(Vector2.RIGHT)
	_run(feel, _len(RivetBeats.Beat.IMPACT))
	feel.on_swing(true, false, Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.NONE)


func test_a_plain_swing_is_left_alone() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_swing(true, false, Vector2.RIGHT)
	feel.on_swing(false, true, Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.NONE)


func test_a_new_roll_drops_the_stance() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_opening(false, Vector2.RIGHT)
	feel.drop_ready()
	assert_eq(feel.beat, RivetBeats.Beat.NONE)
	feel.on_guard(true, false, Vector2.RIGHT)
	feel.drop_ready()
	assert_eq(feel.beat, RivetBeats.Beat.PARRY, "only READY is dropped")


func test_the_flag_is_off_by_default() -> void:
	assert_false(RivetBeats.on())
