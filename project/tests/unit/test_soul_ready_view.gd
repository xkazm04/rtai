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
