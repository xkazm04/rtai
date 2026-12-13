extends GutTest
## n39 rivet: what his defence did, told to his beats (RivetBeatGuard): a perfect deflect or
## block pops without the duel's signal, a plain one rocks him, the street's pay opens the answer.


func test_a_perfect_block_the_duel_never_signalled_is_the_deflect() -> void:
	var feel: RivetBeats = RivetBeats.new()
	var guard: PlayerGuard = PlayerGuard.new()
	var def: RivetBeatGuard = RivetBeatGuard.new()
	def.bind(guard)
	guard.step(true, true)
	guard.strain(0.0, true)
	assert_true(def.poll(feel, guard, Vector2.RIGHT))
	assert_eq(feel.beat, RivetBeats.Beat.PERFECT)
	assert_false(def.poll(feel, guard, Vector2.RIGHT), "once")


func test_a_held_block_rocks_him_and_a_round_weighs_less() -> void:
	var feel: RivetBeats = RivetBeats.new()
	var guard: PlayerGuard = PlayerGuard.new()
	var def: RivetBeatGuard = RivetBeatGuard.new()
	for i: int in 10:
		guard.step(true, true)
	guard.strain(0.0, true)
	assert_true(def.poll(feel, guard, Vector2.RIGHT))
	assert_eq(feel.beat, RivetBeats.Beat.BLOCK)
	assert_eq(feel.weight, 1.0, "a slab")
	feel.start(RivetBeats.Beat.NONE)
	guard.deflects += 1
	assert_true(def.poll(feel, guard, Vector2.RIGHT))
	assert_eq(feel.weight, RivetBeatGuard.LIGHT, "a round")


func test_the_streets_pay_makes_his_next_swing_the_answer() -> void:
	var feel: RivetBeats = RivetBeats.new()
	var guard: PlayerGuard = PlayerGuard.new()
	var def: RivetBeatGuard = RivetBeatGuard.new()
	guard.step(true, true)
	guard.strain(0.0, true)
	guard.perfect.paid += 1
	assert_true(def.poll(feel, guard, Vector2.RIGHT))
	assert_eq(feel.beat, RivetBeats.Beat.PERFECT)
	assert_gt(feel.open_left, 0, "the opening is live behind the deflect")


func test_the_duels_signal_tells_a_perfect_parry_from_a_plain_one() -> void:
	var feel: RivetBeats = RivetBeats.new()
	var guard: PlayerGuard = PlayerGuard.new()
	var def: RivetBeatGuard = RivetBeatGuard.new()
	guard.step(true, true)
	def.parried(feel, guard, Vector2.LEFT)
	assert_eq(feel.beat, RivetBeats.Beat.PERFECT)
	for i: int in 8:
		guard.step(true, true)
	def.parried(feel, guard, Vector2.LEFT)
	assert_eq(feel.beat, RivetBeats.Beat.PARRY)
	def.parried(feel, null, Vector2.LEFT)
	assert_eq(feel.beat, RivetBeats.Beat.PARRY, "no guard: never perfect")


func test_no_boss_defence_no_roll_beat() -> void:
	var feel: RivetBeats = RivetBeats.new()
	var def: RivetBeatGuard = RivetBeatGuard.new()
	assert_false(def.rolled(feel, Duel.make(true, false), Vector2.RIGHT))
	assert_eq(feel.beat, RivetBeats.Beat.NONE)
