extends GutTest
## General Krump's rows (bosses.json `krump`, krump.json): the owner's tell tiers hold for every
## blow, and every way of exploiting the fight has a row that answers it.

const QUICK_TELL_S: Vector2 = Vector2(0.45, 0.6)
const HEAVY_TELL_S: float = 0.9
const QUICK_HP_K: float = 0.15
const MOST_HP_K: float = 0.3

var _spec: BossSpec = BossSpec.shipped(&"krump")
var _table: KrumpTable = KrumpTable.shipped()
var _rivet_hp: float = CombatTuning.shipped().rivet["hp"]


func test_every_row_keeps_its_tier() -> void:
	assert_gt(_spec.attacks.size(), 0)
	for id: StringName in _spec.attacks:
		var a: BossAttack = _spec.attacks[id]
		var tell_s: float = a.windup * SimClock.TICK_DT
		assert_true(a.tier in [&"quick", &"heavy"], "%s has a tier" % id)
		assert_lte(a.damage, _rivet_hp * MOST_HP_K, "%s: no hit over 30 %%" % id)
		if a.tier == &"quick":
			assert_between(tell_s, QUICK_TELL_S.x - 0.001, QUICK_TELL_S.y + 0.001, "%s tell" % id)
			assert_lte(a.damage, _rivet_hp * QUICK_HP_K, "%s: a quick blow is light" % id)
			assert_true(a.blockable or a.parryable, "%s can be blocked or parried" % id)
		else:
			assert_gte(tell_s, HEAVY_TELL_S - 0.001, "%s: a heavy blow is told" % id)


func test_his_own_hazards_keep_the_tiers_too() -> void:
	assert_lte(_table.shield_damage, _rivet_hp * QUICK_HP_K, "a returned round is a quick blow")
	assert_lte(_table.strike_damage, _rivet_hp * MOST_HP_K)
	assert_gte(_table.strike_tell * SimClock.TICK_DT, HEAVY_TELL_S - 0.001, "a shell is told")


func test_every_phase_lists_rows_that_exist() -> void:
	for p: BossSpec.Phase in _spec.phases:
		for id: StringName in p.attacks:
			assert_true(_spec.attacks.has(id), "%s lists %s" % [p.id, id])
	for id: StringName in _spec.attacks:
		for next: StringName in _spec.attacks[id].follows:
			assert_true(_spec.attacks.has(next), "%s chains into %s" % [id, next])


func test_each_exploit_has_an_answer_in_the_suit_and_on_foot() -> void:
	var suit: Array[StringName] = [&"kite", &"orbit", &"turtle", &"hug", &"roll_spam", &"hide"]
	var foot: Array[StringName] = [&"kite", &"orbit", &"turtle", &"hug", &"roll_spam"]
	for habit: StringName in suit:
		assert_true(_answers(_spec.phases[0], habit), "the suit answers %s" % habit)
	for habit: StringName in foot:
		assert_true(_answers(_spec.phases[-1], habit), "the general answers %s" % habit)


func test_a_combo_of_quick_blows_ends_in_a_heavy_one() -> void:
	for first: StringName in [&"fist_jab", &"sabre_cut"]:
		var a: BossAttack = _spec.attacks[first]
		assert_eq(a.tier, &"quick")
		var second: BossAttack = _spec.attacks[a.follows.keys()[0]]
		assert_eq(second.tier, &"quick")
		var heavy: bool = false
		for id: StringName in second.follows:
			heavy = heavy or _spec.attacks[id].tier == &"heavy"
		assert_true(heavy, "%s -> %s -> a heavy blow" % [first, second.id])


func test_the_last_stand_is_a_small_fast_man() -> void:
	assert_eq(_spec.phases[-1].id, KrumpMoves.LAST_STAND)
	assert_lt(_table.general_radius_m, _spec.radius_m * 0.5)
	var walk: float = CombatTuning.shipped().rivet["walk_mps"]
	assert_gt(BossAttack.opt(_table.general_brain, "move_mps", 0.0), walk, "Rivet cannot walk away")


func _answers(p: BossSpec.Phase, habit: StringName) -> bool:
	for id: StringName in p.attacks:
		if _spec.attacks[id].answers.get(habit, 0.0) > 0.0:
			return true
	return false


func test_phase_two_adds_the_fist_combo() -> void:
	assert_false(&"fist_cross" in _spec.phases[0].attacks, "phase 1: single jabs")
	assert_true(&"fist_cross" in _spec.phases[1].attacks)
	assert_true(_spec.attacks[&"fist_jab"].follows.has(&"fist_cross"))


func test_the_airstrike_is_for_a_kiter_or_a_hider() -> void:
	var strike: BossAttack = _spec.attacks[KrumpMoves.AIRSTRIKE]
	var calm: BossHabits = BossHabits.new()
	var base: float = BossPicker.weight(strike, calm)
	for id: StringName in _spec.phases[0].attacks:
		if _spec.attacks[id].fits(10.0) and id != strike.id:
			assert_lt(base, BossPicker.weight(_spec.attacks[id], calm), "rare against a duellist")
	for habit: StringName in [BossHabits.KITE, BossHabits.HIDE]:
		var h: BossHabits = BossHabits.new()
		var seen: BossRead = BossRead.new()
		seen.dist = h.table.when["kite_min_m"] + 4.0
		seen.los_blocked = habit == BossHabits.HIDE
		for i: int in 600:
			h.step(seen)
		assert_gt(h.level(habit), 0.9)
		assert_gt(BossPicker.weight(strike, h), base * 5.0, "%s calls it in" % habit)
		if habit != BossHabits.HIDE:
			continue
		for id: StringName in _spec.phases[0].attacks:
			if _spec.attacks[id].fits(seen.dist) and id != strike.id:
				var other: float = BossPicker.weight(_spec.attacks[id], h)
				assert_gt(BossPicker.weight(strike, h), other, "over cover it outweighs %s" % id)
