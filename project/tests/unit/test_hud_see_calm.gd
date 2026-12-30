extends GutTest
## n45 card-steady: when the city's health card turns see-through (HudSeeCalm): not for a passer,
## at once for Rivet or a blow coming, held so long that no spell is short, and calmly back.

const CARD: Rect2 = Rect2(14.0, 540.0, 324.0, 100.0)
const PX: float = 32.0


func _run(c: HudSeeCalm, gap: float, ticks: int, urgent: bool = false) -> void:
	for i: int in ticks:
		c.step(gap, urgent, 1)


func _fighter(at_px: Vector2) -> Fighter:
	var f: Fighter = Fighter.new()
	f.max_hp = 100.0
	f.hp = 100.0
	f.pos = at_px / PX
	return f


func _world() -> Transform2D:
	return Transform2D.IDENTITY.scaled(Vector2.ONE * PX)


func test_a_man_walking_past_does_not_move_it() -> void:
	var c: HudSeeCalm = HudSeeCalm.new()
	for i: int in 10:
		_run(c, 0.0, HudSeeCalm.ENTER_TICKS - 1)
		_run(c, 200.0, 2)
	assert_false(c.see)
	assert_eq(c.alpha, 1.0)


func test_one_who_stays_turns_it_and_a_step_out_does_not_turn_it_back() -> void:
	var c: HudSeeCalm = HudSeeCalm.new()
	_run(c, 0.0, HudSeeCalm.ENTER_TICKS)
	assert_true(c.see)
	_run(c, 0.0, int(HudSeeCalm.OUT_TICKS))
	assert_almost_eq(c.alpha, HudSee.SEE_A, 0.001)
	for i: int in 10:  # in and out, tick by tick
		_run(c, 300.0, 1)
		_run(c, 0.0, 1)
	_run(c, HudSeeCalm.FREE_PX - 1.0, HudSeeCalm.HOLD_TICKS * 2)
	assert_true(c.see, "close to the card keeps it see-through")
	assert_almost_eq(c.alpha, HudSee.SEE_A, 0.001)


func test_it_comes_back_after_the_hold_and_slowly() -> void:
	var c: HudSeeCalm = HudSeeCalm.new()
	_run(c, 0.0, 40)
	_run(c, 300.0, HudSeeCalm.HOLD_TICKS - 1)
	assert_true(c.see)
	_run(c, 300.0, 1)
	assert_false(c.see)
	_run(c, 300.0, int(HudSeeCalm.BACK_TICKS) - 2)
	assert_lt(c.alpha, 1.0, "an ease, not a cut")
	_run(c, 300.0, 2)
	assert_eq(c.alpha, 1.0)


func test_a_blow_coming_or_rivet_turns_it_at_once() -> void:
	var c: HudSeeCalm = HudSeeCalm.new()
	c.step(0.0, true, 1)
	assert_true(c.see)
	assert_lt(c.alpha, 1.0)


func test_a_paused_fight_holds_it_and_a_reset_brings_it_solid() -> void:
	var c: HudSeeCalm = HudSeeCalm.new()
	_run(c, 0.0, 40)
	for i: int in 600:
		c.step(300.0, false, 0)
	assert_true(c.see)
	c.reset()
	assert_false(c.see)
	assert_eq(c.alpha, 1.0)


func test_only_drawn_living_bodies_count_and_a_striking_one_is_urgent() -> void:
	var rivet: Fighter = _fighter(Vector2(711.0, 400.0))
	var foe: Fighter = _fighter(Vector2(150.0, 600.0))
	var foes: Array[Fighter] = [foe]
	var under: Vector2 = HudSeeCalm.of_bodies(CARD, _world(), rivet, foes)
	assert_eq(under, Vector2(0.0, 0.0), "standing under it: not urgent")
	foe.swing_left = 5
	assert_eq(HudSeeCalm.of_bodies(CARD, _world(), rivet, foes).y, 1.0, "a blow coming")
	foe.hp = 0.0
	assert_gt(HudSeeCalm.of_bodies(CARD, _world(), rivet, foes).x, 100.0, "the dead do not")


func test_rivet_under_the_card_is_urgent() -> void:
	var rivet: Fighter = _fighter(Vector2(180.0, 600.0))
	var under: Vector2 = HudSeeCalm.of_bodies(CARD, _world(), rivet, [] as Array[Fighter])
	assert_eq(under, Vector2(0.0, 1.0))
