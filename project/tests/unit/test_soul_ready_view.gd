extends GutTest
## n39 ghosts: the "a soul is back" cue (SoulReadyView): which slots returned, and its clock.


func test_a_soul_whose_cooldown_ended_is_returned_by_slot() -> void:
	var was: Dictionary[StringName, bool] = {&"kerf": true, &"ohm": true}
	var now: Dictionary[StringName, int] = {&"ohm": 120}
	var back: PackedInt32Array = SoulReadyView.returned(was, now)
	assert_eq(back, PackedInt32Array([GhostAttacks.GHOSTS.find(&"kerf")]))


func test_two_souls_back_on_one_tick_are_two_slots() -> void:
	var was: Dictionary[StringName, bool] = {&"tonnage": true, &"dent": true, &"ohm": true}
	var now: Dictionary[StringName, int] = {&"ohm": 5}
	assert_eq(SoulReadyView.returned(was, now).size(), 2, "a refund can bring two back at once")


func test_a_soul_that_was_never_cooling_or_still_is_does_not_return() -> void:
	var was: Dictionary[StringName, bool] = {&"ohm": true}
	var now: Dictionary[StringName, int] = {&"ohm": 60, &"kerf": 600}
	assert_eq(SoulReadyView.returned(was, now).size(), 0)


func test_the_ring_lives_for_its_ticks_and_never_before() -> void:
	assert_eq(SoulReadyView.ring_k(-1), 0.0)
	assert_eq(SoulReadyView.ring_k(0), 1.0)
	assert_gt(SoulReadyView.ring_k(SoulReadyView.RING_TICKS - 1), 0.0)
	assert_eq(SoulReadyView.ring_k(SoulReadyView.RING_TICKS), 0.0)


func test_a_soul_back_by_a_paid_refund_opens_no_second_ring() -> void:
	assert_true(SoulReadyView.by_refund(500, 499, 500), "paid on this tick: the closing ring only")
	assert_true(SoulReadyView.by_refund(500, 497, 501), "a skipped frame still finds the payment")
	assert_false(SoulReadyView.by_refund(500, 500, 501), "a payment already seen")
	assert_false(SoulReadyView.by_refund(-1, 10, 11), "never paid: a cooldown that ran out rings")


func test_the_answer_views_clocks_end() -> void:
	assert_eq(SoulAnswerView.ring_k(0), 1.0)
	assert_eq(SoulAnswerView.ring_k(SoulAnswerView.RING_TICKS), 0.0)
	assert_eq(SoulAnswerView.stroke_k(SoulAnswerView.STROKE_TICKS), 0.0)
	assert_eq(SoulAnswerView.stroke_k(-3), 0.0)
	var bolt: PackedVector2Array = SoulAnswerView.bolt(Vector2.ZERO, Vector2(4, 0), 0)
	assert_eq(bolt[0], Vector2.ZERO)
	assert_eq(bolt[bolt.size() - 1], Vector2(4, 0), "the bolt ends on the struck body")
	assert_gt(bolt.size(), 3, "it is a zigzag, not a line")


func test_the_chain_streak_fades() -> void:
	assert_eq(KerfChainView.streak_k(0), 1.0)
	assert_eq(KerfChainView.streak_k(KerfChainView.STREAK_TICKS), 0.0)


func test_the_answering_soul_stands_where_its_strike_lands() -> void:
	var from: Vector2 = Vector2.ZERO
	var to: Vector2 = Vector2(6, 0)
	assert_gt(SoulAnswerBody.stand(&"kerf", from, to).x, to.x, "Kerf is past the body he cut")
	var dent: Vector2 = SoulAnswerBody.stand(&"dent", from, to)
	assert_between(dent.x, 4.0, 6.0, "Dent stops just short of the body he shoved")
	var ohm: Vector2 = SoulAnswerBody.stand(&"ohm", from, to)
	assert_almost_eq(ohm.length(), SoulAnswerBody.OHM_SIDE_M, 0.001, "Ohm casts from Rivet's side")
	var tonnage: Vector2 = SoulAnswerBody.stand(&"tonnage", from, to)
	assert_almost_eq(tonnage.x, SoulAnswerBody.TONNAGE_AHEAD_M, 0.001, "Tonnage stamps in front")


func test_the_answering_body_is_solid_until_its_last_ticks() -> void:
	var attacks: GhostAttacks = GhostAttacks.shipped()
	var puppet: GhostDeploy = GhostDeploy.new(attacks, null)
	puppet.form = &"tonnage"
	var fade: int = ceili(attacks.deploy[&"tonnage"].life_ticks / 3.0)
	assert_eq(SoulAnswerBody.hold_ticks(puppet, SoulAnswerBody.SOUL_TICKS), fade, "no fade yet")
	assert_eq(SoulAnswerBody.hold_ticks(puppet, SoulAnswerBody.FADE_TICKS), fade)
	assert_lt(SoulAnswerBody.hold_ticks(puppet, 3), fade, "fading over the last ticks")
	assert_eq(SoulAnswerBody.hold_ticks(puppet, 0), 0)
