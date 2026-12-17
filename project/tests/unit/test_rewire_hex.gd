extends GutTest

const CARD = RewireShoe09.Card


func test_every_hex_round_trips_at_center_and_cannot_cut_through_the_dealer() -> void:
	var g := RewireGrid09.new()
	assert_eq(g.tiles.size(), 29)
	assert_eq(RewireCircuit09.pick(g, Vector2.ZERO), g.EMPTY)
	g.charge()
	assert_lt(g.order(g.hero), 0)
	assert_lt(g.order(g.house), 0)
	for cell: Vector2i in g.tiles:
		assert_eq(RewireCircuit09.pick(g, RewireCircuit09.cell(cell)), cell)
		if g.order(cell) < 0:
			continue
		var path: Array[Vector2i] = g.route(cell)
		assert_eq(path[0], g.hero)
		assert_eq(path[-1], cell)
		assert_false(path.has(g.house))
		assert_eq(g.costs[cell], path.size() - 1)
		for j: int in range(1, path.size()):
			assert_eq(g.distance(path[j - 1], path[j]), 1)
	assert_eq(g.costs[Vector2i(2, 0)], 4)


func test_cannot_walk_into_the_house_jump_an_edge_or_reuse_a_spent_move() -> void:
	var d := RewireClock09.new()
	var g: RewireGrid09 = d.grid
	var option: int = g.order(Vector2i(-3, 0))
	d.advance(g.STEP + g.tiles.find(g.house), true)
	d.advance(999, true)
	assert_eq(g.walked, 0)
	assert_eq(d.plays, 0)
	d.advance(option, true)
	assert_eq(g.left, 0)
	assert_eq(g.walked, 2)
	assert_eq(d.stage, d.Stage.STEP)
	for i: int in g.STRIDE * 2:
		d.advance(0, true)
	assert_eq(d.stage, d.Stage.HAND)
	assert_false(g.go(option))
	assert_eq(d.plays, 0)
	assert_eq(d.energy, 3)
	assert_eq(g.hero, Vector2i(-3, 0))
	var punch: int = d.shoe.hand.find(CARD.PUNCH)
	d.advance(punch, true)
	assert_true(d.range_error)
	assert_eq(d.energy, 3)
	assert_eq(d.plays, 0)
	assert_true(d.shoe.tray.is_empty())
	var dash: int = d.shoe.hand.find(CARD.DASH)
	d.advance(dash, true)
	for i: int in d.PLAY_TIME:
		d.advance(-1, false)
	assert_eq(g.left, 2)
	assert_true(g.go(g.order(Vector2i(-1, 0))))
	assert_true(g.legal(CARD.PUNCH, g.hero))


func test_shots_and_melee_have_distinct_range_bands_and_bonuses() -> void:
	var g := RewireGrid09.new()
	var hand: Vector2i = g.house - Vector2i.RIGHT
	assert_false(g.legal(CARD.ROLL, hand))
	assert_true(g.legal(CARD.ROLL, g.hero))
	assert_true(g.legal(CARD.ROLL, Vector2i(-3, 0)))
	assert_false(g.legal(CARD.ROLL, Vector2i(-6, 0)))
	assert_true(g.legal(CARD.PUNCH, hand))
	assert_eq(g.bonus(CARD.PUNCH, hand), 3)
	assert_false(g.legal(CARD.BREAKER, Vector2i(-3, 0)))
	assert_eq(g.bonus(CARD.ROLL, Vector2i(-1, -1)), g.POWER)
	assert_eq(g.bonus(CARD.PUNCH, Vector2i(1, 1)), g.POWER + 3)


func test_move_and_shoot_forecast_uses_only_public_state_and_matches_real_play() -> void:
	var d := RewireClock09.new()
	var target := Vector2i(-1, -1)
	var quote := RewireForecast09.new()
	quote.quote(d, CARD.ROLL, target)
	assert_true(quote.valid)
	assert_eq(d.grid.left, d.grid.GAIT)
	assert_eq(d.grid.walked, 0)
	assert_eq(d.grid.hero, Vector2i(-1, 0))
	assert_true(d.grid.exposed(d.grid.hero))
	assert_false(d.grid.exposed(target))
	assert_true(d.grid.go(d.grid.order(target)))
	d.cast(CARD.ROLL, false)
	d.reply(false, true)
	assert_eq(quote.rivet, d.hp)
	assert_eq(quote.house, d.dealer)
	assert_eq(d.hp, d.MAX_HP - d.intent() + d.grid.COVER)
	assert_eq(d.grid.slugs, 1)
	quote.quote(d, CARD.ROLL, d.grid.house)
	assert_false(quote.valid)


func test_cover_only_affects_first_shot_and_does_not_count_as_a_counter() -> void:
	var d := RewireTable09.new()
	d.turn = 3
	d.vault = 1
	d.thorn = true
	assert_true(d.grid.go(d.grid.order(Vector2i(-1, 1))))
	for i: int in 3:
		d.reply(false, i == 0)
	assert_eq(d.hp, d.MAX_HP - 6)
	assert_eq(d.dealer, d.DEALER_HP)
	assert_eq(d.vault, 1)


func test_dealer_repositions_without_passing_through_rivet() -> void:
	var g := RewireGrid09.new()
	for i: int in range(2, 40):
		var last: Vector2i = g.house
		if i % 2 == 0:
			var next: Vector2i = g.costs.keys()[1]
			assert_true(g.go(g.order(next)))
		g.next(i, i % 8)
		assert_eq(g.anchor, g.hero)
		assert_true(g.exposed(g.hero))
		assert_eq(g.slide[0], last)
		assert_eq(g.slide[-1], g.house)
		assert_ne(g.house, last)
		assert_false(g.slide.has(g.hero))
		assert_lte(g.slide.size(), 3)
		assert_eq(g.left, g.GAIT)


func test_controller_can_move_without_spending_an_attack_or_opening_the_deck() -> void:
	var d := RewireClock09.new()
	var pad := RewireInput09.new()
	_press(d, pad, &"melee")
	assert_true(pad.aiming)
	_press(d, pad, &"ui_left")
	_press(d, pad, &"ui_accept")
	assert_eq(d.stage, d.Stage.STEP)
	assert_eq(d.grid.hero, Vector2i(-2, 0))
	assert_eq(d.grid.left, 1)
	assert_eq(d.plays, 0)
	assert_false(pad.aiming)
	assert_false(pad.inspect)


func _press(d: RewireClock09, pad: RewireInput09, name: StringName) -> void:
	var press := InputEventAction.new()
	press.action = name
	press.pressed = true
	pad.listen(press)
	pad.read(d, null, null)
	d.advance(pad.option, pad.tap, pad.change_rules)


func test_pilot_demonstrates_both_attack_ranges_and_a_real_flank() -> void:
	var d := RewireClock09.new()
	var pilot := RewirePilot09.new()
	while d.tick < 10800 and d.outcome.is_empty():
		pilot.read(d)
		d.advance(pilot.option, pilot.tap)
	assert_eq(d.outcome, &"win")
	assert_gt(d.grid.walked, 4)
	assert_gt(d.grid.blows, 0)
	assert_gt(d.grid.slugs, 0)
	assert_gt(d.skips, 0)


func test_four_way_cursor_reaches_every_destination_even_beside_a_blocker() -> void:
	var g := RewireGrid09.new()
	var pad := RewireInput09.new()
	var checks: int = 0
	for start: Vector2i in g.tiles:
		for dir: Vector2i in g.NEIGHBORS:
			if not g.tiles.has(start + dir):
				continue
			for budget: int in [1, 2, 4]:
				g._spread(start, start + dir, budget)
				var found: Array[Vector2i] = [start]
				var i: int = 0
				while i < found.size():
					for axis: Vector2 in [Vector2.UP, Vector2.LEFT, Vector2.DOWN, Vector2.RIGHT]:
						pad.hover = found[i]
						pad._shift(g, axis)
						if not found.has(pad.hover):
							found.append(pad.hover)
					i += 1
				assert_eq(found.size(), g.costs.size())
				checks += 1
	assert_gt(checks, 300)


func test_up_leaves_end_turn_even_without_a_playable_card() -> void:
	var d := RewireClock09.new()
	var pad := RewireInput09.new()
	d.energy = 0
	_press(d, pad, &"ui_down")
	_press(d, pad, &"ui_up")
	assert_eq(d.pick, 0)
	d.shoe.discard()
	_press(d, pad, &"ui_down")
	_press(d, pad, &"ui_up")
	assert_true(pad.inspect)
	assert_eq(d.plays, 0)
