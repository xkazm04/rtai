extends GutTest
## n39 squad, round 4 (`--bot-hand=on`): the gauntlet bot reads tells through BotHand.


func after_each() -> void:
	LaunchArgs.parse()


func _profile(id: StringName) -> BotProfile:
	var p: BotProfile = BotProfile.new()
	p.id = id
	return p


func test_off_there_is_no_hand() -> void:
	LaunchArgs.parse([])
	assert_null(BotDefenceHand.make(_profile(&"average"), RngRegistry.new(1)))


func test_on_the_hand_is_the_bots_own_row_and_reads_a_tell_once() -> void:
	LaunchArgs.parse(["--bot-hand=on"])
	var hand: BotHand = BotDefenceHand.make(_profile(&"perfect"), RngRegistry.new(1))
	assert_not_null(hand)
	assert_eq(hand.id, &"perfect")
	assert_true(BotDefenceHand.ready(hand, 7, 100, true), "the machine answers the same tick")
	BotDefenceHand.forget_gone(hand, {7: true}, {})
	assert_false(hand.reacts(7, 101), "the tell ended: forgotten")
	var slow: BotHand = BotDefenceHand.make(_profile(&"novice"), RngRegistry.new(1))
	assert_false(BotDefenceHand.ready(slow, 7, 100, true), "a person is late")
	var me: BotView.Player = BotView.Player.new()
	me.hp = 10.0
	BotDefenceHand.feel(slow, me)
	assert_true(slow.panicked, "low health is pressure")
