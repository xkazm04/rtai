extends GutTest
## King under --boss-brain (KingDuel, data/tables/king.json): the tier rules of every row the duel
## picks from, its combos and reach, and the answer each exploit meets.

const QUICK: StringName = &"quick"
## n37: followers only the last phase throws (a chain into them is inert before it: the arc).
const LAST_ONLY: Array[StringName] = [&"frenzy_slam"]
const HEAVY: StringName = &"heavy"
## The owner's tell tiers (boss-duels night): seconds and shares of Rivet's health.
const QUICK_TELL_S: Array[float] = [0.45, 0.6]
const HEAVY_TELL_S: float = 0.9
const QUICK_HIT_K: float = 0.15
const MOST_HIT_K: float = 0.3

var _duel: KingDuel = KingDuel.shipped()
var _rivet_hp: float = CombatTuning.shipped().rivet["hp"]


func _fight(phase: int, armed: bool = true) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	if armed:
		(f.moves as KingMoves).arm(f, _duel)
	f.start(phase)
	return f


## Every row the armed fight can pick, once.
func _rows() -> Array[BossAttack]:
	var f: BossFight = _fight(0)
	var out: Array[BossAttack] = []
	for p: BossSpec.Phase in f.spec.phases:
		for id: StringName in p.attacks:
			if not out.has(f.spec.attacks[id]):
				out.append(f.spec.attacks[id])
	return out


func _weight(f: BossFight, id: StringName, habit: StringName) -> float:
	var read: BossRead = BossRead.new()
	var habits: BossHabits = BossHabits.new(BossBrainTable.shipped())
	var plain: float = BossPicker.weight(f.spec.attacks[id], habits)
	match habit:
		BossHabits.KITE:
			read.dist = BossBrainTable.shipped().when["kite_min_m"] + 2.0
		BossHabits.HUG:
			read.dist = BossBrainTable.shipped().when["hug_max_m"] - 1.0
		BossHabits.TURTLE:
			read.guarding = true
		BossHabits.HIDE:
			read.los_blocked = true
	for i: int in 600:
		habits.step(read)
	assert_gt(habits.level(habit), 0.9, "%s learnt" % habit)
	return BossPicker.weight(f.spec.attacks[id], habits) / plain


func test_every_duel_row_keeps_its_tier() -> void:
	var rows: Array[BossAttack] = _rows()
	assert_gt(rows.size(), 10, "the duel has its own rows")
	for a: BossAttack in rows:
		var tell: float = a.windup * SimClock.TICK_DT
		assert_lte(a.damage, _rivet_hp * MOST_HIT_K, "%s: no hit over 30 %%" % a.id)
		if a.damage <= 0.0:
			continue
		assert_true(a.tier == QUICK or a.tier == HEAVY, "%s names its tier" % a.id)
		if a.tier == QUICK:
			assert_between(tell, QUICK_TELL_S[0], QUICK_TELL_S[1], "%s: a quick tell" % a.id)
			assert_lte(a.damage, _rivet_hp * QUICK_HIT_K, "%s: a quick hit" % a.id)
			assert_true(a.blockable or a.parryable, "%s: blocked or parried" % a.id)
		else:
			assert_gte(tell, HEAVY_TELL_S - 0.001, "%s: a heavy tell" % a.id)


func test_every_phase_mixes_quick_and_heavy_and_chains() -> void:
	var f: BossFight = _fight(0)
	for p: BossSpec.Phase in f.spec.phases:
		var tiers: Dictionary[StringName, int] = {QUICK: 0, HEAVY: 0, &"": 0}
		var chains: int = 0
		for id: StringName in p.attacks:
			var a: BossAttack = f.spec.attacks[id]
			tiers[a.tier] += 1
			for next: StringName in a.follows:
				var last: BossSpec.Phase = f.spec.phases[f.spec.phases.size() - 1]
				var later: bool = LAST_ONLY.has(next) and last.attacks.has(next)
				assert_true(p.attacks.has(next) or later, "%s -> %s is in %s" % [id, next, p.id])
				chains += 1
		assert_gt(tiers[QUICK], 0, "%s has a quick blow" % p.id)
		assert_gt(tiers[HEAVY], 0, "%s has a heavy blow" % p.id)
		assert_gt(chains, 0, "%s has a combo" % p.id)


func test_every_phase_reaches_a_far_rivet_and_a_near_one() -> void:
	var f: BossFight = _fight(0)
	var far: float = BossBrainTable.shipped().when["kite_min_m"] + 4.0
	for p: BossSpec.Phase in f.spec.phases:
		var near_n: int = 0
		var far_n: int = 0
		for id: StringName in p.attacks:
			var a: BossAttack = f.spec.attacks[id]
			near_n += 1 if a.damage > 0.0 and a.fits(1.5) else 0
			far_n += 1 if a.damage > 0.0 and a.fits(far) else 0
		assert_gt(near_n, 0, "%s has a blow for a hugging Rivet" % p.id)
		assert_gt(far_n, 0, "%s has a blow for a Rivet at %.0f m" % [p.id, far])


func test_each_exploit_raises_its_answer() -> void:
	var car: BossFight = _fight(0)
	assert_gt(_weight(car, &"hunt_ram", BossHabits.KITE), 2.0, "the ram hunts a kiter")
	assert_gt(_weight(car, &"car_spin", BossHabits.HUG), 2.0, "the spin answers a hugger")
	assert_gt(_weight(car, &"car_spin", BossHabits.TURTLE), 1.5, "the spin answers a turtle")
	var foot: BossFight = _fight(2)
	assert_gt(_weight(foot, &"royal_charge", BossHabits.KITE), 2.0, "the charge hunts a kiter")
	assert_gt(_weight(foot, &"turn_sweep", BossHabits.HUG), 2.0, "the sweep answers a hugger")
	assert_gt(_weight(foot, &"duel_slam", BossHabits.TURTLE), 2.0, "the slam answers a turtle")
	assert_gt(_weight(_fight(1), &"decree_blast", BossHabits.HIDE), 2.0, "the blast finds a hider")
	assert_false(foot.spec.attacks[&"duel_slam"].blockable, "the slam breaks a guard")
	assert_false(car.spec.attacks[&"car_spin"].blockable, "the spin breaks a guard")
