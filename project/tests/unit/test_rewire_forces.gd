extends GutTest

const CARD = RewireShoe09.Card


func test_breaker_pushes_and_changes_the_reachable_melee_and_ranged_cards() -> void:
	var d := RewireTable09.new()
	var g: RewireGrid09 = d.grid
	assert_true(g.legal(CARD.BREAKER, g.hero))
	var before: Vector2i = g.house
	var landing: Vector2i = g.displacement(CARD.BREAKER, g.hero)
	var forecast := RewireForecast09.new()
	forecast.quote(d, CARD.BREAKER)
	assert_eq(g.house, before)
	assert_eq(forecast.grid.house, landing)
	d.cast(CARD.BREAKER, false)
	assert_eq(g.house, Vector2i(2, 0))
	assert_true(g.legal(CARD.ROLL, g.hero))
	assert_false(g.legal(CARD.PUNCH, g.hero))
	assert_eq(g.pushes, 1)
	assert_gte(g.order(before), g.STEP)
	assert_lt(g.order(landing), 0)
	d.reply(false, true)
	assert_eq([forecast.rivet, forecast.house], [d.hp, d.dealer])


func test_a_pinned_breaker_pierces_and_adds_rim_damage_without_leaving_the_board() -> void:
	var d := RewireTable09.new()
	d.grid.hero = Vector2i(2, 0)
	d.grid.house = Vector2i(3, 0)
	d.armor = 10
	var amount: int = d.preview(CARD.BREAKER)
	assert_eq(amount, 11 + 3 + d.grid.EDGE_HIT)
	d.cast(CARD.BREAKER, false)
	assert_eq(d.dealer, d.DEALER_HP - amount)
	assert_eq(d.armor, 10)
	assert_eq(d.grid.jams, 1)
	assert_eq(d.grid.house, Vector2i(3, 0))


func test_magnet_steals_armour_and_closes_the_shortest_route() -> void:
	var d := RewireTable09.new()
	var g: RewireGrid09 = d.grid
	d.armor = 5
	d.cast(CARD.MAGNET, false)
	assert_eq(d.armor, 0)
	assert_eq(d.block, 9)
	assert_eq(g.pulls, 1)
	assert_eq(g.house, Vector2i.ZERO)
	assert_false(g.legal(CARD.ROLL, g.hero))
	assert_lt(g.order(g.house), 0)
	var origin := Vector2i(1, 0)
	assert_lt(g.order(origin), 0)
	g.charge()
	assert_eq(g.costs[origin], 3)
	assert_false(g.route(origin).has(g.house))
	d.cast(CARD.MAGNET, false)
	assert_eq(g.pulls, 1)
	assert_ne(g.house, g.hero)


func test_every_shove_or_pull_stays_on_the_board_and_never_occupies_rivet() -> void:
	var g := RewireGrid09.new()
	var count: int = 0
	for source: Vector2i in g.tiles:
		for target: Vector2i in g.tiles:
			if source == target:
				continue
			g.house = target
			var initial: int = g.distance(source, target)
			var down: Vector2i = g.displacement(CARD.MAGNET, source)
			var away: Vector2i = g.displacement(CARD.BREAKER, source)
			assert_eq(g.distance(source, down), maxi(1, initial - 1))
			assert_true(g.tiles.has(away))
			assert_true(g.tiles.has(down))
			assert_true(away == target or g.distance(source, away) == initial + 1)
			count += 1
	assert_eq(count, g.tiles.size() * (g.tiles.size() - 1))


func test_dealer_reacts_to_the_weapon_instead_of_the_card_cursor() -> void:
	var shot := RewireTable09.new()
	var blow := RewireTable09.new()
	shot.cast(CARD.ROLL, false)
	blow.cast(CARD.PUNCH, false)
	shot.reset()
	blow.reset()
	assert_eq(shot.grid.response, -1)
	assert_eq(blow.grid.response, 1)
	var close: int = shot.grid.distance(shot.grid.hero, shot.grid.house)
	var far: int = blow.grid.distance(blow.grid.hero, blow.grid.house)
	assert_lt(close, far)
	shot.reset()
	assert_eq(shot.grid.response, 0)


func test_charged_dealer_and_a_late_hand_raise_every_hit_including_reversals() -> void:
	var d := RewireTable09.new()
	d.turn = 6
	assert_eq(d.stakes(), 0)
	d.turn = 7
	assert_eq(d.stakes(), 1)
	d.turn = 11
	assert_eq(d.stakes(), 2)
	var basic: int = d.total()
	d.grid.house = d.grid.PORTS[1]
	var boosted: int = basic + d.grid.POWER * d.HITS[d.index()]
	assert_eq(d.total(), boosted)
	assert_eq(d.preview(CARD.REWIRE), boosted)
	var ticket := RewireForecast09.new()
	ticket.quote(d, CARD.REWIRE)
	d.cast(CARD.REWIRE, false)
	for i: int in d.HITS[d.index()]:
		d.reply(false, i == 0)
	assert_eq([ticket.rivet, ticket.house], [d.hp, d.dealer])
	assert_eq(d.dealer, d.DEALER_HP - boosted)


func test_knocking_the_dealer_off_gold_reduces_the_preview_and_actual_price() -> void:
	var d := RewireTable09.new()
	d.grid.hero = Vector2i.ZERO
	d.grid.house = Vector2i(1, 1)
	var before: int = d.intent()
	var ticket := RewireForecast09.new()
	ticket.quote(d, CARD.BREAKER)
	d.cast(CARD.BREAKER, false)
	assert_eq(d.intent(), before - d.grid.POWER)
	d.reply(false, true)
	assert_eq([ticket.rivet, ticket.house], [d.hp, d.dealer])


func test_move_and_shoot_labels_match_actual_hits_from_every_possible_landing() -> void:
	var d := RewireTable09.new()
	d.grid.charge()
	d.multiply = 2
	d.boost = 3
	var seen: int = 0
	for p: Vector2i in d.grid.costs:
		if d.grid.order(p) < 0:
			continue
		for card: int in [CARD.PUNCH, CARD.BREAKER, CARD.ROLL]:
			if not d.grid.legal(card, p):
				continue
			var from: int = d.preview(card, false, p)
			var clone := RewireTable09.new()
			clone.grid.copy_from(d.grid)
			clone.multiply = d.multiply
			clone.boost = d.boost
			assert_true(clone.grid.go(clone.grid.order(p)))
			clone.cast(card, false)
			assert_eq(clone.change, from)
			seen += 1
	assert_eq(d.grid.walked, 0)
	assert_gt(seen, 35)


func test_a_lethal_first_hit_clears_the_contact_on_the_unused_salvo_ticks() -> void:
	var d := RewireClock09.new()
	d.turn = 3
	d.hp = 1
	d.advance(d.END_TURN, true)
	for i: int in d.COUNTER:
		d.advance(-1, false)
	assert_eq(d.change, 1)
	assert_eq(d.hp, 0)
	for i: int in d.AGAIN:
		d.advance(-1, false)
	assert_eq(d.change, 0)
	assert_eq(d.absorbed, 0)
	assert_eq(d.hp, 0)


func test_an_unreachable_draft_does_not_quote_a_rim_hit() -> void:
	var d := RewireClock09.new()
	d.grid.hero = Vector2i(-1, 0)
	d.grid.house = Vector2i(3, -2)
	assert_false(d.grid.legal(CARD.BREAKER, d.grid.hero))
	assert_eq(d.preview(CARD.BREAKER), 11)
	assert_eq(d.preview(CARD.BREAKER, false, Vector2i(2, -2)), 18)


func test_rule_switch_reopens_the_first_movement_decision() -> void:
	var d := RewireClock09.new()
	d.advance(-1, false)
	d.advance(-1, false, true)
	assert_true(d.shoe.night)
	assert_eq(d.age, 0)
	assert_eq(d.tick, 2)
	var pilot := RewirePilot09.new()
	pilot.read(d)
	assert_gte(d.grid.order(pilot.hover), d.grid.STEP)
	assert_eq(d.plays, 0)
