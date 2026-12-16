extends GutTest

const CARDS = RewireShoe09.Card


func test_offer_and_toggle_leave_cards_and_hull_untouched_until_confirmed() -> void:
	var d := _draft()
	var discard: Array[int] = d.shoe.tray.duplicate()
	d.advance(d.pledge.OPTION, true)
	assert_eq(d.stage, d.Stage.DRAFT)
	assert_true(d.pledge.armed)
	assert_eq(d.pledge.target, discard[0])
	assert_eq(d.hp, d.MAX_HP)
	assert_eq(d.shoe.tray, discard)
	d.advance(d.pledge.OPTION, true)
	d.advance(0, true)
	assert_eq(d.stage, d.Stage.TAKE)
	assert_eq(d.hp, d.MAX_HP)
	assert_eq(d.shoe.tray, discard)
	assert_true(d.pledge.removed.is_empty())
	assert_eq(d.shoe.pile[0], CARDS.BREAKER)


func test_trade_removes_the_quoted_card_and_expires_next_turn() -> void:
	var d := _draft()
	var oldest: int = d.shoe.tray[0]
	var count: int = d.shoe.tray.size()
	d.advance(d.pledge.OPTION, false)
	d.advance(1, true)
	assert_eq(d.hp, d.MAX_HP - d.pledge.HULL)
	assert_eq(d.energy, 4)
	assert_eq(d.shoe.tray.size(), count - 1)
	assert_eq(d.pledge.removed[0], oldest)
	assert_eq(d.shoe.pile[0], CARDS.CELL)
	d.pledge.settle(d, d.tick)
	assert_eq(d.pledge.removed.size(), 1)
	d.reset()
	assert_eq(d.energy, 3)


func test_no_trade_with_empty_discard_stale_price_or_lethal_cost() -> void:
	var d := _draft()
	d.hp = d.pledge.HULL
	d.pledge.toggle(d.hp)
	assert_false(d.pledge.armed)
	d.hp = d.MAX_HP
	d.pledge.toggle(d.hp)
	d.shoe.tray[0] = CARDS.KEY
	d.pledge.settle(d, d.tick)
	assert_true(d.pledge.removed.is_empty())
	d.pledge.offer([])
	d.pledge.toggle(d.hp)
	assert_false(d.pledge.armed)


func _draft() -> RewireClock09:
	var d := RewireClock09.new()
	d.shoe.discard()
	d.shoe.offer()
	d.pledge.offer(d.shoe.tray)
	d.stage = d.Stage.DRAFT
	d.turn = 3
	return d


func test_reply_forecast_matches_resolution_without_mutating_the_shoe() -> void:
	var receipt := RewireForecast09.new()
	var cases: int = 0
	for turn: int in range(1, 17):
		for night: bool in [true, false]:
			for card: int in range(-1, CARDS.size()):
				var t := _test_table(turn, night)
				var hand: Array[int] = t.shoe.hand.duplicate()
				receipt.quote(t, card)
				assert_eq(t.shoe.hand, hand)
				assert_eq(t.hp, 9)
				_resolve(t, card)
				assert_eq([receipt.rivet, receipt.house, receipt.locks], [t.hp, t.dealer, t.vault])
				cases += 1
	assert_eq(cases, 416)


func _test_table(turn: int, night: bool) -> RewireTable09:
	var t := RewireTable09.new()
	t.turn = turn
	t.hp = 9
	t.dealer = 7 + turn
	t.shoe.night = night
	t.vault = turn % 3
	t.block = turn % 5
	t.armor = turn % 4
	t.thorn = turn % 2 == 0
	t.multiply = 2 if turn % 3 == 2 else 1
	t.boost = turn % 2
	return t


func _resolve(t: RewireTable09, card: int) -> void:
	if card >= 0:
		t.cast(card, false)
	for i: int in t.HITS[t.index()]:
		if t.hp <= 0 or t.dealer <= 0 or t.vault >= 3:
			break
		t.clear()
		t.reply(false, i == 0)


func test_key_route_leaves_the_house_alive_even_without_timing_bonuses() -> void:
	for night: bool in [false, true]:
		var d := RewireClock09.new()
		if night:
			d.advance(-1, false, true)
		var pilot := RewirePilot09.new()
		pilot.unlock = true
		pilot.sell_on = -1
		while d.outcome.is_empty() and d.tick < 7500:
			pilot.read(d)
			var allow: bool = d.stage in [d.Stage.HAND, d.Stage.DRAFT]
			d.advance(pilot.option, pilot.tap and allow)
		assert_eq(d.outcome, &"win")
		assert_eq(d.boosts, 0)
		assert_eq(d.vault, 3)
		assert_gt(d.dealer, 0)
