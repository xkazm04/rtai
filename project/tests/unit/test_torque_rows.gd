extends GutTest
## Torque's bosses.json row obeys the night's rules: every blow is told in its tier (quick:
## 0.45-0.6 s, at most 15 % of Rivet's hp, blockable or parryable; heavy: 0.9 s or more), no hit
## over 30 %, every way of exploiting the fight has a row that answers it, the combos name real
## rows, and he can be broken and finished.

const QUICK_S: Array[float] = [0.45, 0.6]
const HEAVY_S: float = 0.9
const QUICK_SHARE: float = 0.15
const MOST_SHARE: float = 0.3
const EXPLOITS: Array[StringName] = [&"kite", &"orbit", &"turtle", &"hide", &"hug", &"roll_spam"]

var _spec: BossSpec = BossSpec.shipped(&"torque")
var _rivet_hp: float = CombatTuning.shipped().rivet["hp"]


func test_torque_ships() -> void:
	assert_not_null(_spec)
	assert_true(BossSpec.ids().has(&"torque"))
	assert_true(BossMoves.make(_spec.script_path) is TorqueMoves)
	assert_true(BossView.make(&"torque") is TorqueBodyView)
	assert_lt(_spec.radius_m, float(CombatTuning.shipped().rivet["radius_m"]), "under Rivet's size")
	assert_false(_spec.brain.is_empty(), "built for --boss-brain")


func test_every_blow_is_told_in_its_tier() -> void:
	for id: StringName in _spec.attacks:
		var a: BossAttack = _spec.attacks[id]
		var tell_s: float = float(a.windup) * SimClock.TICK_DT
		assert_lte(a.damage, _rivet_hp * MOST_SHARE, "%s: no hit over 30 %%" % id)
		if a.damage <= 0.0:
			continue
		assert_true(a.tier in [&"quick", &"heavy"], "%s: a blow names its tier" % id)
		if a.tier == &"quick":
			assert_between(tell_s, QUICK_S[0] - 0.001, QUICK_S[1] + 0.001, "%s: quick tell" % id)
			assert_lte(a.damage, _rivet_hp * QUICK_SHARE, "%s: quick damage" % id)
			assert_true(a.blockable or a.parryable, "%s: block or parry" % id)
		else:
			assert_gte(tell_s, HEAVY_S - 0.001, "%s: heavy tell" % id)


func test_every_exploit_has_an_answer() -> void:
	for habit: StringName in EXPLOITS:
		var best: float = 0.0
		for id: StringName in _spec.attacks:
			var k: float = _spec.attacks[id].answers.get(habit, 0.0)
			best = maxf(best, k)
		assert_gt(best, 1.0, "a row answers %s" % habit)


func test_the_guard_is_broken_by_a_heavy_blow_and_a_whiff_is_punished() -> void:
	var punch: BossAttack = _spec.attacks[&"rivet_punch"]
	assert_eq(punch.tier, &"heavy")
	assert_false(punch.blockable, "a turtle's guard breaks on it")
	var vs_turtle: float = punch.answers.get(&"turtle", 0.0)
	assert_gt(vs_turtle, 1.0)
	var punishers: Array[StringName] = []
	for id: StringName in _spec.attacks:
		if &"whiff" in _spec.attacks[id].punishes:
			punishers.append(id)
	assert_true(punishers.has(&"jab") and punishers.has(&"lunge"), "close and from range")


func test_combos_and_phases_name_real_rows() -> void:
	var chained: int = 0
	for id: StringName in _spec.attacks:
		for next: StringName in _spec.attacks[id].follows:
			assert_true(_spec.attacks.has(next), "%s follows into %s" % [id, next])
			chained += 1
	assert_gt(chained, 6, "he fights in combos")
	for p: BossSpec.Phase in _spec.phases:
		for id: StringName in p.attacks:
			assert_true(_spec.attacks.has(id), "phase %s: %s" % [p.id, id])
	assert_false(
		_spec.phases[_spec.phases.size() - 1].attacks.has(&"rivet_burst"), "the fever is all melee"
	)


func test_gaps_are_short_and_he_can_be_broken_and_finished() -> void:
	for p: BossSpec.Phase in _spec.phases:
		assert_lte(float(p.gap) * SimClock.TICK_DT, 0.6, "phase %s: a duel's gap" % p.id)
	assert_gt(BossAttack.opt(_spec.stance, "most", 0.0), 0.0)
	assert_gt(BossAttack.opt(_spec.stance, "finish_hp", 0.0), 0.0)
	assert_gt(BossAttack.opt(_spec.stance, "parry", 0.0), 0.0, "a parry costs him stance")


func test_the_only_reach_is_the_burst_and_the_guard_takes_it() -> void:
	var burst: BossAttack = _spec.attacks[&"rivet_burst"]
	assert_true(burst.blockable)
	for id: StringName in _spec.attacks:
		if id != &"rivet_burst" and _spec.attacks[id].damage > 0.0:
			assert_lte(_spec.attacks[id].max_m, 14.0, "%s is not a ranged attack" % id)
