extends GutTest
## n37: the King's rhythm (strings and breaths), memory (what worked comes back) and the
## reactions each phase owns (KingRhythm, KingMemory, KingWits; king.json).

const RHYTHM: Dictionary = {
	"string_max": 3.0, "breath_s": 1.0, "breath_keep_m": 5.5, "breath_mps": 3.0, "press_hp": 0.35
}
const MEMORY: Dictionary = {
	"landed": 0.5,
	"blocked": -0.1,
	"parried": -0.6,
	"missed": -0.25,
	"keep": 0.9,
	"k": 0.8,
	"min": 0.4,
	"max": 1.8,
}


func _fight(phase: int) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.brain = BossBrain.new(f, RngRegistry.new(5).stream(&"king_wits_test"))
	f.start(phase)
	return f


func test_a_burst_ends_at_its_cap_and_he_breathes() -> void:
	var r: KingRhythm = KingRhythm.new(RHYTHM)
	r.blow()
	assert_false(r.ends(false), "one blow is not a burst")
	r.blow()
	assert_false(r.ends(false))
	r.blow()
	assert_true(r.ends(false), "the third blow ends it, chained or not")
	assert_eq(r.left, 60, "a breath of 1 s")
	assert_eq(r.string, 0)
	var breathed: int = 0
	while r.breathing():
		breathed += 1
	assert_eq(breathed, 60)


func test_he_does_not_breathe_while_rivet_is_hurt() -> void:
	var r: KingRhythm = KingRhythm.new(RHYTHM)
	for i: int in 3:
		r.blow()
	assert_true(r.ends(true), "the burst still ends")
	assert_eq(r.left, 0, "but he presses")
	assert_eq(r.breaths, 0)


func test_in_a_breath_he_backs_off_to_his_distance_and_circles() -> void:
	var r: KingRhythm = KingRhythm.new(RHYTHM)
	var near: Vector2 = r.step_dir(Vector2.RIGHT, 3.0, 1.0)
	assert_lt(near.x, -0.8, "inside 5.5 m he gives ground")
	assert_ne(near.y, 0.0, "and circles")
	var far: Vector2 = r.step_dir(Vector2.RIGHT, 7.0, 1.0)
	assert_eq(far.x, 0.0, "at his distance he only circles")
	assert_almost_eq(far.length(), 0.6, 0.0001)


func test_a_phase_lays_its_own_rhythm_over_the_fights() -> void:
	var r: KingRhythm = KingRhythm.new(RHYTHM)
	r.set_from({"string_max": 4.0, "breath_s": 0.5})
	assert_eq(r.string_max, 4)
	assert_eq(r.breath, 30)
	assert_eq(r.breath_keep_m, 5.5, "what the phase does not say stays")
	assert_false(KingRhythm.new().on(), "no numbers: no rhythm")


func test_memory_drops_what_rivet_beats_and_brings_back_what_lands() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var jab: BossAttack = spec.attacks[&"press_jab"]
	var slam: BossAttack = spec.attacks[&"duel_slam"]
	var jab_w: float = jab.weight
	var slam_w: float = slam.weight
	var m: KingMemory = KingMemory.new(MEMORY)
	m.note(spec, jab, KingMemory.PARRIED)
	assert_almost_eq(m.factor(&"press_jab"), 1.0 - 0.8 * 0.6, 0.0001)
	assert_almost_eq(jab.weight, jab_w * 0.52, 0.0001, "a parried jab comes less")
	m.note(spec, slam, KingMemory.LANDED)
	assert_almost_eq(slam.weight, slam_w * 1.4, 0.0001, "a slam that landed comes back")
	assert_almost_eq(m.score[&"press_jab"], -0.6 * 0.9, 0.0001, "and the jab's score fades")
	for i: int in 5:
		m.note(spec, jab, KingMemory.PARRIED)
	assert_almost_eq(jab.weight, jab_w * 0.4, 0.0001, "never under the floor")
	for i: int in 8:
		m.note(spec, slam, KingMemory.LANDED)
	assert_almost_eq(slam.weight, slam_w * 1.8, 0.0001, "never over the cap")
	assert_eq(m.tally[KingMemory.PARRIED], 6)


func test_memory_reads_the_outcome_in_order() -> void:
	assert_eq(KingMemory.outcome(true, true, true), KingMemory.PARRIED)
	assert_eq(KingMemory.outcome(true, false, true), KingMemory.BLOCKED)
	assert_eq(KingMemory.outcome(true, false, false), KingMemory.LANDED)
	assert_eq(KingMemory.outcome(false, false, false), KingMemory.MISSED)
	var off: KingMemory = KingMemory.new()
	var spec: BossSpec = BossSpec.shipped(&"king")
	var w: float = spec.attacks[&"press_jab"].weight
	off.note(spec, spec.attacks[&"press_jab"], KingMemory.PARRIED)
	assert_eq(spec.attacks[&"press_jab"].weight, w, "without numbers nothing moves")


func test_each_phase_owns_its_reactions() -> void:
	var car: BossFight = _fight(0)
	var moves: Array[StringName] = []
	for row: BossReactions.Row in car.brain.reactions.rows:
		moves.append(row.move)
		assert_true(car.spec.phases[0].attacks.has(row.move), "%s is a row of the car" % row.move)
	assert_false(moves.has(&"press_jab"), "no plate jab from the throne")
	var foot: BossFight = _fight(1)
	for row: BossReactions.Row in foot.brain.reactions.rows:
		assert_true(foot.spec.phases[1].attacks.has(row.move), "%s is a row on foot" % row.move)


func test_after_a_full_string_he_breathes_and_still_answers_an_opening() -> void:
	var f: BossFight = _fight(1)
	var km: KingMoves = f.moves as KingMoves
	var rivet: Vector2 = f.body.pos + Vector2(3.0, 0.0)
	f.body.facing = Vector2.RIGHT
	for i: int in 3:
		km.wits.rhythm.blow()
	f.brain.chain_from = &"press_jab_b"
	f.attack = f.spec.attacks[&"duel_slam"]
	f.state = BossFight.State.RECOVER
	f.t = 5
	km.wits.watch(f)
	f.state = BossFight.State.IDLE
	f.t = 3  # a daze ate the first ticks of his freedom: the string still ends here
	km.wits.watch(f)
	var base_gap: float = BossAttack.opt(f.spec.brain, "gap_s", 0.0)
	var from: Vector2 = f.body.pos
	f.brain.idle(f, rivet)
	assert_eq(f.brain.chain_from, &"", "the string is over")
	assert_eq(f.state, BossFight.State.IDLE, "no blow")
	assert_almost_eq(BossAttack.opt(f.spec.brain, "gap_s", 0.0), 1.0, 0.02, "the gap is the breath")
	for i: int in 20:
		f.t += 1
		f.brain.idle(f, rivet)
	assert_lt(f.body.pos.x, from.x, "he gives ground")
	assert_eq(f.state, BossFight.State.IDLE)
	f.brain.open(RivetRead.WHIFF)  # Rivet whiffs in his face: answered, breath or not
	f.t += 1
	f.brain.idle(f, rivet)
	assert_eq(f.state, BossFight.State.WINDUP, "an opening is still punished")
	@warning_ignore("return_value_discarded")
	f.step(1, rivet, 0.6)
	assert_almost_eq(
		BossAttack.opt(f.spec.brain, "gap_s", 0.0), base_gap, 0.0001, "the gap is back"
	)


func test_a_parried_jab_turns_his_answer_to_a_wind_up_into_the_slam() -> void:
	var f: BossFight = _fight(1)
	var km: KingMoves = f.moves as KingMoves
	var row: BossReactions.Row = null
	for r: BossReactions.Row in f.brain.reactions.rows:
		if r.on == &"windup":
			row = r
	assert_eq(row.move, &"press_jab", "a wind-up gets the jab")
	var jab: BossAttack = f.spec.attacks[&"press_jab"]
	f.attack = jab
	f.state = BossFight.State.ACTIVE
	f.t = 2
	km.wits.watch(f)
	f.landed = true
	f.state = BossFight.State.RECOVER  # cut short: parried
	f.t = 1
	km.wits.watch(f)
	assert_eq(
		row.move, &"duel_slam", "parried: the next wind-up is answered by a blow no parry takes"
	)
	assert_eq(km.wits.swaps, 1)
	for i: int in 8:  # other blows land; the memory of the parry fades
		km.wits.memory.note(f.spec, f.spec.attacks[&"duel_slam"], KingMemory.LANDED)
	km.wits._adapt(f.brain)
	assert_eq(row.move, &"press_jab", "and back to the jab once it has faded")
