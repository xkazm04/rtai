extends GutTest
## The fuzzer (dev/fuzz): a fault put in on purpose is found by random play, cut down to a short
## tape, and that tape breaks the same rule on its last tick when it is played again.

const LIMIT: int = 1500
const CASES: int = 6
const BUDGET: int = 14000

var _guard: TestStateGuard
var _errors: FuzzErrors


## Swinging out of a dash soon after a hit mends him past his full health: the kind of fault that
## needs three things at once, and that no scripted fight does.
class DashSwing:
	extends ArenaHook

	func step(stage: ArenaStage, _tick: int) -> void:
		var arena: CombatArena = stage.arena
		var dash: bool = stage.pilot.motion.phase == PlayerMotion.Phase.DASH
		if dash and stage.pilot.melee.busy() and arena.tick - arena.rivet.hurt_tick < 90:
			arena.rivet.hp = arena.rivet.max_hp + 5.0


## A foe mended past his health, and one with endless health.
class BadBodies:
	extends ArenaHook

	func step(stage: ArenaStage, tick: int) -> void:
		var foes: Array[Fighter] = stage.arena.hostiles
		if foes.size() < 2:
			return
		if tick % 2 == 0:
			foes[0].hp = foes[0].max_hp + 5.0
		foes[1].hp = INF


## A blow with no wind-up, from across the street.
class SuckerPunch:
	extends ArenaHook

	func step(stage: ArenaStage, _tick: int) -> void:
		var arena: CombatArena = stage.arena
		for foe: Fighter in arena.hostiles:
			var mind: SquadMind = arena.squad_ai.minds.get(foe.id)
			if mind == null or not mind.agent.arch.weapon.melee or foe.swing_tick >= 0:
				continue
			if foe.pos.distance_to(arena.rivet.pos) > 6.0:
				arena.damage(arena.rivet, 1.0, foe.id, mind.agent.arch.weapon.id, &"melee")


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())
	_errors = FuzzErrors.new()


func after_all() -> void:
	_guard.restore(get_tree())


func _trial(seed: int, planted: ArenaHook) -> FuzzTrial:
	var c: WaveCase = WaveCase.new()
	c.seed = seed
	c.planted = planted
	return FuzzTrial.new(c, _errors)


func _bot(seed: int) -> GauntletPilot:
	var bot: FuzzMutant = FuzzMutant.new()
	bot.configure(&"average", &"random", seed)
	return bot


func test_a_planted_fault_is_found_cut_down_and_breaks_again_from_its_tape() -> void:
	var found: FuzzTrial = null
	var want: String = ""
	for seed: int in range(1, CASES + 1):
		var trial: FuzzTrial = _trial(seed, DashSwing.new())
		trial.live(_bot(seed), LIMIT)
		for f: FuzzFault in trial.faults:
			if f.signature() == "hp_over:rivet" and found == null:
				found = trial
				want = f.signature()
	assert_not_null(found, "random play does it within %d runs" % CASES)
	if found == null:
		return
	var from: int = found.fault(want).tick
	var shrink: FuzzShrink = FuzzShrink.new(found, want, _errors, BUDGET)
	var cut: FuzzTrial = shrink.run()
	assert_not_null(cut, "it fails again from its own tape")
	assert_lt(cut.words.size(), from * 3 / 4, "cut from %d ticks" % from)
	assert_eq(cut.fault(want).tick, cut.words.size() - 1, "and breaks on its last tick")
	var again: FuzzTrial = _trial(found.case.seed, DashSwing.new())
	again.taped(cut.words, cut.choices, true, want)
	assert_not_null(again.fault(want), "the short tape breaks the rule again")
	var healed: FuzzTrial = _trial(found.case.seed, null)
	healed.taped(cut.words, cut.choices, true, want)
	assert_null(healed.fault(want), "and with the fault taken out it does not")
	gut.p("cut %d ticks to %d in %d replays" % [from, cut.words.size(), shrink.replays])


func test_the_rules_name_what_broke_once_a_run() -> void:
	var trial: FuzzTrial = _trial(3, BadBodies.new())
	trial.live(_bot(3), 300)
	var rules: Array[StringName] = []
	for f: FuzzFault in trial.faults:
		rules.append(f.rule)
	assert_has(rules, &"hp_over")
	assert_has(rules, &"not_finite")
	var signatures: Dictionary[String, bool] = {}
	for f: FuzzFault in trial.faults:
		assert_false(signatures.has(f.signature()), "%s told twice" % f.signature())
		signatures[f.signature()] = true


func test_a_blow_nobody_could_see_coming_breaks_two_rules() -> void:
	var trial: FuzzTrial = _trial(4, SuckerPunch.new())
	trial.case.start_wave = 9  # robots with fists
	trial.live(_bot(4), 600)
	var rules: Array[StringName] = []
	for f: FuzzFault in trial.faults:
		rules.append(f.rule)
	assert_has(rules, &"no_tell")
	assert_has(rules, &"far_blow")
	var first: FuzzFault = trial.faults[0]
	var again: FuzzTrial = _trial(4, SuckerPunch.new())
	again.case.start_wave = 9
	again.taped(trial.words.slice(0, first.tick + 1), trial.choices, true, "")
	assert_not_null(again.fault(first.signature()), "a fault told by a signal has its own tick")


func test_a_run_knows_nothing_of_the_runs_before_it() -> void:
	RunMemory.keep("fuzz_test", {"n": 1})
	var trial: FuzzTrial = _trial(6, null)
	trial.live(_bot(6), 60)
	assert_eq(RunMemory.of("fuzz_test"), {}, "each trial starts like a new launch")
	trial.carried = {"fuzz_test": {"n": 2}}
	var tape: Dictionary = trial.to_log().to_dict()
	var had: Dictionary = tape.get("carried", {})
	assert_eq(had, trial.carried, "a tape says what it had")
	assert_eq(RunMemory.of("fuzz_test"), {"n": 2})
	RunMemory.restore({})


func test_a_rule_says_when_it_had_nothing_to_look_at() -> void:
	var trial: FuzzTrial = _trial(7, null)
	trial.live(_bot(7), 60)
	assert_eq(trial.looks[&"boss_no_tell"], 0, "no boss, so nothing is proved of his tells")
	assert_gt(trial.looks[&"in_wall"], 0)
	assert_eq(trial.looks.size(), FuzzCoverage.RULES.size())


func test_watching_a_run_does_not_change_it() -> void:
	var trial: FuzzTrial = _trial(5, null)
	trial.live(_bot(5), 600)
	var again: FuzzTrial = _trial(5, null)
	again.taped(trial.words, trial.choices, false, "")
	assert_eq(again.final_hash, trial.final_hash)
	assert_eq(again.ticks, trial.ticks)
