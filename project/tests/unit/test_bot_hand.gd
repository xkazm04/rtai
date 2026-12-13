extends GutTest
## BotHand (features/test_player): one set of hands for street, duel and driving bots.

const SIGHTS: int = 4000


func _hand(id: StringName, seed_v: int = 7) -> BotHand:
	return BotHand.named(id, RngRegistry.new(seed_v).stream(&"bot_hand"))


func test_every_shipped_hand_loads_and_an_unknown_one_is_null() -> void:
	for id: StringName in [&"novice", &"average", &"expert", &"perfect"]:
		var hand: BotHand = _hand(id)
		assert_not_null(hand, String(id))
		assert_eq(hand.id, id)
	assert_null(_hand(&"no_such_hand"))
	var rng: RandomNumberGenerator = RngRegistry.new(1).stream(&"bot_hand")
	assert_null(BotHand.named(&"average", rng, "res://data/tables/bosses.json"))


func test_the_perfect_hand_reacts_at_once_never_fumbles_and_points_true() -> void:
	var hand: BotHand = _hand(&"perfect")
	hand.feel(0.01)
	hand.sees(&"slam", 100)
	assert_true(hand.reacts(&"slam", 100))
	var out: bool = true
	for _i: int in 200:
		out = out and hand.presses()
	assert_true(out)
	assert_eq(hand.aim(Vector2.RIGHT), Vector2.RIGHT)
	assert_eq(hand.stick(0.4), 0.4)


func test_a_tell_is_read_as_often_as_the_row_says_and_never_before_its_time() -> void:
	var hand: BotHand = _hand(&"average")
	var read: int = 0
	var early: int = 0
	var late: int = 0
	for i: int in SIGHTS:
		hand.sees(i, 1000)
		if hand.reacts(i, 1000 + hand.reaction_ticks - 1):
			early += 1
		if hand.reacts(i, 1000 + hand.reaction_ticks + hand.reaction_spread_ticks):
			read += 1
		elif hand.reacts(i, 1000 + 100000):
			late += 1
	assert_eq(early, 0, "no answer before reaction_ticks")
	assert_eq(late, 0, "a read tell is answered within the spread; an unread one never")
	assert_almost_eq(float(read) / float(SIGHTS), hand.read_chance, 0.03)


func test_the_same_seed_gives_the_same_hands_and_a_second_look_rolls_nothing() -> void:
	var a: BotHand = _hand(&"novice", 11)
	var b: BotHand = _hand(&"novice", 11)
	var same: bool = true
	for i: int in 300:
		a.sees(i, i)
		a.sees(i, i + 50)  # seen again: the first roll stands
		b.sees(i, i)
		same = same and a.reacts(i, i + 30) == b.reacts(i, i + 30) and a.presses() == b.presses()
		same = same and a.aim(Vector2.UP) == b.aim(Vector2.UP)
	assert_true(same)


func test_forgetting_a_stimulus_makes_the_next_one_new() -> void:
	var hand: BotHand = _hand(&"expert")
	hand.sees(&"hook", 0)
	hand.forget(&"hook")
	assert_false(hand.reacts(&"hook", 9999), "nothing is seen any more")
	hand.sees(&"hook", 500)
	assert_false(hand.reacts(&"hook", 500 + hand.reaction_ticks - 1))


func test_panic_slows_the_hand_and_fumbles_more_presses() -> void:
	var calm: BotHand = _hand(&"average", 3)
	var scared: BotHand = _hand(&"average", 3)
	scared.feel(0.1)
	assert_true(scared.panicked)
	calm.feel(0.9)
	assert_false(calm.panicked)
	var calm_out: int = 0
	var scared_out: int = 0
	var slower: int = 0
	for i: int in SIGHTS:
		calm_out += 1 if calm.presses() else 0
		scared_out += 1 if scared.presses() else 0
		calm.sees(i, 0)
		scared.sees(i, 0)
		var last: int = calm.reaction_ticks + calm.reaction_spread_ticks
		if calm.reacts(i, last) and not scared.reacts(i, calm.reaction_ticks):
			slower += 1
	assert_almost_eq(1.0 - float(calm_out) / float(SIGHTS), calm.miss_chance, 0.02)
	var want: float = scared.miss_chance + scared.panic_miss_add
	assert_almost_eq(1.0 - float(scared_out) / float(SIGHTS), want, 0.025)
	assert_gt(slower, SIGHTS / 3, "under pressure nothing is answered at the calm hand's best time")


func test_the_aim_and_the_stick_stay_inside_the_rows_error() -> void:
	var hand: BotHand = _hand(&"novice")
	var worst: float = 0.0
	var off_axis: bool = false
	for _i: int in 1000:
		worst = maxf(worst, absf(rad_to_deg(hand.aim(Vector2.RIGHT).angle())))
		var s: float = hand.stick(0.95)
		off_axis = off_axis or s > 1.0 or s < 0.95 - hand.aim_error_deg / 90.0 - 0.0001
	assert_lte(worst, hand.aim_error_deg + 0.001)
	assert_gt(worst, hand.aim_error_deg * 0.8, "the error is used, not zero")
	assert_false(off_axis)
