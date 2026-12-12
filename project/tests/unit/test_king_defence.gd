extends GutTest
## n38 gap 4, the King's side: a parried or rolled blow staggers him (KingStagger: his recovery
## held in its punish window), and a stream of close hits while he is free is broken out of with
## his shrug (KingShrug, bosses.json royal_shrug). Numbers: king.json `defence`.

const R: float = 0.45


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(9).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.brain = BossBrain.new(f, RngRegistry.new(9).stream(&"king_defence_test"))
	f.start(1)
	f.brain.seen.rel = Vector2(2, 0)
	f.brain.seen.dist = 2.0
	return f


func _wits(f: BossFight) -> KingWits:
	return (f.moves as KingMoves).wits


func _step(f: BossFight, tick: int) -> void:
	@warning_ignore("return_value_discarded")
	f.step(tick, f.body.pos + f.brain.seen.rel, R)


## The crush's recovery begins; `parried`: its active window ended early (a parry ends it).
func _recover(f: BossFight, parried: bool, rolled: bool = false) -> BossAttack:
	var a: BossAttack = f.spec.attacks[&"press_crush"]
	f.attack = a
	f.state = BossFight.State.ACTIVE
	f.t = 1 if parried else a.active
	f.landed = false
	f.was_met = rolled
	_wits(f).watch(f)  # its last active tick seen
	f.state = BossFight.State.RECOVER
	f.t = 1
	return a


func test_the_shipped_numbers() -> void:
	var d: Dictionary = KingDuel.shipped().defence
	var s: KingStagger = KingStagger.new(BossAttack.opt_object(d, "stagger"))
	assert_eq(s.parried_t, 48, "0.8 s")
	assert_eq(s.rolled_t, 24, "0.4 s")
	var sh: KingShrug = KingShrug.new(BossAttack.opt_object(d, "shrug"))
	assert_eq(sh.hits, 4)
	assert_eq(sh.within, 90)
	assert_eq(sh.row, &"royal_shrug")
	var row: BossAttack = BossSpec.shipped(&"king").attacks[&"royal_shrug"]
	assert_true(row.parryable and row.blockable, "told and answerable: guard it or parry it")


func test_a_parried_blow_holds_him_in_its_punish_window() -> void:
	var f: BossFight = _fight()
	var a: BossAttack = _recover(f, true)
	_wits(f).watch(f)
	assert_eq(_wits(f).met, KingMemory.PARRIED)
	assert_true(_wits(f).stagger.reeling())
	assert_eq(_wits(f).stagger.staggers, 1)
	for i: int in a.recovery + 10:
		_step(f, 200 + i)
	assert_eq(f.state, BossFight.State.RECOVER, "the recovery outlasts its own length")
	assert_lte(f.t, a.punish, "and he is still in its punish window")
	var before: float = f.body.hp
	var dealt: float = f.hurt(10.0)
	assert_almost_eq(dealt, 10.0 * a.punish_k, 0.001)
	assert_lt(f.body.hp, before)
	for i: int in 60:
		_step(f, 400 + i)
	assert_ne(f.state, BossFight.State.RECOVER, "and it ends")


func test_a_roll_through_the_blow_leaves_him_overcommitted() -> void:
	var f: BossFight = _fight()
	var a: BossAttack = _recover(f, false, true)
	assert_true(a.parryable)
	_wits(f).watch(f)
	assert_eq(_wits(f).stagger.left, KingStagger.new({"rolled_s": 0.4}).rolled_t)
	assert_eq(_wits(f).stagger.overcommits, 1)


func test_a_blocked_or_landed_blow_leaves_no_window() -> void:
	var f: BossFight = _fight()
	var a: BossAttack = _recover(f, false)
	assert_true(a.parryable)
	f.landed = true
	_wits(f).watch(f)
	assert_false(_wits(f).stagger.reeling())


func test_a_stream_of_close_hits_is_broken_out_of() -> void:
	var f: BossFight = _fight()
	var sh: KingShrug = _wits(f).shrug
	assert_false(sh.tick(f, false), "the first look sets the hurt clock")
	for i: int in 3:
		f.body.hurt_tick = 10 + i * 10
		assert_false(sh.tick(f, false))
	f.body.hurt_tick = 40
	assert_true(sh.tick(f, false), "the fourth hit in 1.5 s")
	assert_eq(f.state, BossFight.State.WINDUP)
	assert_eq(f.attack.id, &"royal_shrug")
	assert_eq(sh.breakouts, 1)


func test_no_break_out_from_a_stagger_from_far_or_inside_the_cooldown() -> void:
	var f: BossFight = _fight()
	var sh: KingShrug = _wits(f).shrug
	assert_false(sh.tick(f, true))
	for i: int in 4:
		f.body.hurt_tick = 10 + i * 10
		assert_false(sh.tick(f, true), "hits in an earned window never count")
	f.brain.seen.dist = 8.0
	for i: int in 4:
		f.body.hurt_tick = 100 + i * 10
		assert_false(sh.tick(f, false), "a gun from 8 m is not a stream he shrugs off")
	assert_eq(sh.breakouts, 0)


func test_a_landed_blow_gives_back_its_place_in_the_burst() -> void:
	var r: KingRhythm = KingRhythm.new({"string_max": 3.0, "breath_s": 1.0, "landed_free": true})
	r.blow()
	r.blow()
	r.landed()  # the second blow landed: no breath is earned by it
	r.blow()
	assert_false(r.ends(false), "two blows of three count: he presses on")
	r.blow()
	assert_true(r.ends(false), "the third that counts ends the burst")
	var plain: KingRhythm = KingRhythm.new({"string_max": 3.0, "breath_s": 1.0})
	plain.blow()
	plain.landed()
	assert_eq(plain.string, 1, "without the switch a hit counts as before")


func test_the_shipped_rhythm_presses_on_a_hit() -> void:
	var on: bool = KingDuel.shipped().rhythm.get("landed_free", false) == true
	assert_true(on)


func test_a_blow_blocked_in_its_active_window_is_remembered_as_blocked() -> void:
	var f: BossFight = _fight()
	var w: KingWits = _wits(f)
	f.attack = f.spec.attacks[&"press_jab"]
	f.state = BossFight.State.WINDUP
	f.t = 1
	w.watch(f)
	f.state = BossFight.State.ACTIVE
	f.t = f.attack.active
	f.landed = true  # a block still chips: the blow counts as landed in the fight
	w.watch(f)
	f.brain.blocked += 1  # BossGuard.meet on the active window's last tick
	w.watch(f)
	f.state = BossFight.State.RECOVER
	f.t = 1
	var string: int = w.rhythm.string
	w.watch(f)
	assert_eq(w.met, KingMemory.BLOCKED, "n37 scored it as landed: the block was seen a tick late")
	assert_eq(
		w.rhythm.string,
		maxi(string - 1, 0),
		"a block does not earn his breath: only a parry or a dodge"
	)
