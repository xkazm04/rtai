extends GutTest
## Kronk's rows (bosses.json `kronk`, `kronk_cultist`) against the boss-duels tell tiers: a quick
## blow is told in 0.45-0.6 s, costs at most 15 % of Rivet's hp and can be blocked or parried; a
## heavy blow is told for 0.9 s or more; nothing takes over 30 %. And every exploit has an
## answer, every distance has a row, the chains and the stance exist.

const QUICK_MIN_S: float = 0.45
const QUICK_MAX_S: float = 0.6
const QUICK_HP_K: float = 0.15
const HEAVY_MIN_S: float = 0.9
const MOST_HP_K: float = 0.3

var _spec: BossSpec = BossSpec.shipped(&"kronk")
var _hp: float = CombatTuning.shipped().rivet["hp"]


func test_kronk_loads_with_his_moves_and_two_phases() -> void:
	assert_not_null(_spec)
	assert_eq(_spec.phases.size(), 2)
	assert_true(BossMoves.make(_spec.script_path) is KronkMoves)
	assert_false(_spec.brain.is_empty(), "he moves by the brain block")
	for p: BossSpec.Phase in _spec.phases:
		assert_eq(p.adds_archetype, &"kronk_cultist")
		for id: StringName in p.attacks:
			assert_true(_spec.attacks.has(id), "phase %s names %s" % [p.id, id])
	assert_not_null(BossSpec.shipped(&"kronk_cultist"))


func test_every_row_keeps_its_tier() -> void:
	var rows: Array[BossAttack] = []
	rows.append_array(_spec.attacks.values())
	rows.append_array(BossSpec.shipped(&"kronk_cultist").attacks.values())
	for a: BossAttack in rows:
		var tell_s: float = a.windup * SimClock.TICK_DT
		assert_lte(a.damage, _hp * MOST_HP_K, "%s takes over 30 %%" % a.id)
		assert_true(a.tier in [&"quick", &"heavy"], "%s has no tier" % a.id)
		if a.tier == &"quick":
			assert_between(tell_s, QUICK_MIN_S, QUICK_MAX_S, "%s tell" % a.id)
			assert_lte(a.damage, _hp * QUICK_HP_K, "%s is a quick blow" % a.id)
			assert_true(a.blockable or a.parryable, "%s can be blocked or parried" % a.id)
		else:
			assert_gte(tell_s, HEAVY_MIN_S, "%s is a heavy blow" % a.id)


func test_every_exploit_has_an_answer() -> void:
	for habit: StringName in [&"kite", &"orbit", &"turtle", &"hide", &"hug", &"roll_spam"]:
		var best: float = 0.0
		for a: BossAttack in _spec.attacks.values():
			var k: float = a.answers.get(habit, 0.0)
			best = maxf(best, k)
		assert_gte(best, 2.0, "no row answers %s" % habit)


## The answer to a turtle breaks the guard (heavy, not blockable); the answers to range reach it.
func test_the_answers_have_the_shape_for_it() -> void:
	var slam: BossAttack = _spec.attacks[&"magnet_slam"]
	assert_false(slam.blockable)
	assert_eq(slam.tier, &"heavy")
	var far_m: float = BossBrainTable.shipped().when["kite_min_m"] + 5.0
	for id: StringName in [&"magnet_pull", &"scrap_hurl"]:
		var a: BossAttack = _spec.attacks[id]
		assert_true(a.fits(far_m), "%s reaches a kiter" % id)
		assert_gte(a.range_m, far_m)
		assert_gt(a.lead, 0, "%s leads Rivet's motion" % id)
		var roll: Dictionary = (
			DataTable.open("res://data/tables/rivet_motion.json", "gtai.rivet-motion/1").raw["roll"]
		)
		var to: float = roll["iframe_to"]
		var from: float = roll["iframe_from"]
		var iframes: int = roundi(to - from) + 1
		assert_gt(a.active, iframes, "%s outlasts a roll's i-frames" % id)


func test_no_distance_is_left_without_a_row() -> void:
	for phase: BossSpec.Phase in _spec.phases:
		for m: int in 40:
			var n: int = 0
			for id: StringName in phase.attacks:
				n += 1 if _spec.attacks[id].fits(float(m)) else 0
			assert_gte(n, 2, "%d m in %s has %d rows" % [m, phase.id, n])


func test_the_quick_blows_chain_into_a_heavy_one() -> void:
	var jab: BossAttack = _spec.attacks[&"claw_jab"]
	var back: BossAttack = _spec.attacks[&"claw_back"]
	assert_true(jab.follows.has(&"claw_back"))
	assert_true(back.follows.has(&"magnet_slam"))
	assert_true(_spec.attacks[&"magnet_pull"].follows.has(&"crane_sweep"), "a blow after the pull")
	assert_true(&"roll_end" in back.punishes)
	assert_true(&"whiff" in jab.punishes)


func test_he_has_a_stance_and_a_finisher() -> void:
	assert_gt(BossAttack.opt(_spec.stance, "most", 0.0), 0.0)
	assert_gt(BossAttack.opt(_spec.stance, "finish_hp", 0.0), 0.0)
	var blade: float = BossAttack.opt(_spec.stance, "melee_k", 0.0)
	assert_gt(blade, BossAttack.opt(_spec.stance, "gun_k", 0.0), "a blade breaks him faster")
