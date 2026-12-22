extends GutTest
## n43 run: a block's crowd is bought with the composer's own budget, prices and unlocks.


func _block(crowd: StringName, goal: StringName, wave: int) -> RouteBlock:
	var block: RouteBlock = RouteBlock.new()
	block.wave = wave
	block.crowd = RouteTable.shared().crowd(crowd)
	block.goal = RouteTable.shared().goal(goal)
	return block


func _composer() -> GauntletComposer:
	return GauntletComposer.shipped(RngRegistry.new(7))


func _cost(composer: GauntletComposer, roster: Array[StringName]) -> int:
	var total: int = 0
	for id: StringName in roster:
		total += composer.price(id)
	return total


func test_a_weighted_crowd_stays_in_its_budget_and_its_kinds() -> void:
	var composer: GauntletComposer = _composer()
	for id: StringName in [&"riot_line", &"rifle_team", &"machine_crew"]:
		for wave: int in range(7, 20):
			var block: RouteBlock = _block(id, &"clear", wave)
			var roster: Array[StringName] = RouteRoster.compose(composer, block)
			assert_gt(roster.size(), 3)
			assert_lte(
				_cost(composer, roster), roundi(composer.budget(wave) * block.crowd.budget_k)
			)
			for kind: StringName in roster:
				assert_true(block.crowd.weights.has(kind))
				assert_true(composer.unlocked(kind, wave))


func test_a_short_shift_is_smaller_than_a_double_shift() -> void:
	var composer: GauntletComposer = _composer()
	for wave: int in range(2, 15):
		var short: Array[StringName] = RouteRoster.compose(
			composer, _block(&"short_shift", &"clear", wave)
		)
		var double: Array[StringName] = RouteRoster.compose(
			composer, _block(&"double_shift", &"clear", wave)
		)
		assert_lt(short.size(), double.size())


func test_the_goals_people_come_first_and_no_gun_walks_in_late() -> void:
	var composer: GauntletComposer = _composer()
	var call: Array[StringName] = RouteRoster.compose(composer, _block(&"beat", &"caller", 9))
	assert_eq(call[0], &"swat")
	assert_false(call.has(RouteRoster.GUN))
	assert_eq(RouteRoster.caller(composer, 2), &"patrol_cop")
	var guns: Array[StringName] = RouteRoster.compose(composer, _block(&"beat", &"guns", 9))
	assert_eq(guns.slice(0, 2), [RouteRoster.GUN, RouteRoster.GUN])
	assert_eq(guns.count(RouteRoster.GUN), 2)


func test_the_card_and_the_street_field_the_same_people() -> void:
	var block: RouteBlock = _block(&"double_shift", &"hold", 8)
	var seen: Array[StringName] = RouteRoster.compose(_composer(), block)
	assert_eq(RouteRoster.compose(_composer(), block), seen)
