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
	assert_eq(call[0], &"patrol_cop", "a caller looks the same in every wave")
	assert_false(call.has(RouteRoster.GUN))
	var guns: Array[StringName] = RouteRoster.compose(composer, _block(&"beat", &"guns", 9))
	assert_eq(guns.slice(0, 2), [RouteRoster.GUN, RouteRoster.GUN])
	assert_eq(guns.count(RouteRoster.GUN), 2)


func test_the_card_and_the_street_field_the_same_people() -> void:
	var block: RouteBlock = _block(&"double_shift", &"hold", 8)
	var seen: Array[StringName] = RouteRoster.compose(_composer(), block)
	assert_eq(RouteRoster.compose(_composer(), block), seen)


## The number on a card is who stands there on the way in, whatever the goal.
func test_a_card_counts_the_first_group() -> void:
	var composer: GauntletComposer = _composer()
	for id: StringName in [&"clear", &"caller", &"hold", &"guns"]:
		var block: RouteBlock = _block(&"beat", id, 9)
		var roster: Array[StringName] = RouteRoster.compose(composer, block)
		var there: Array[StringName] = RouteRoster.at_first(block, roster)
		var wave: RouteLiveWave = RouteLiveWave.new(roster.duplicate(), 99, RouteGoal.new(block))
		assert_eq(there, wave.kinds().slice(0, wave.goal.release(wave, 0)), String(id))


func test_a_long_blow_is_a_held_pose() -> void:
	var rig: CutRig = autofree(CutRig.new())
	assert_false(RiotAttackCard.held(rig))
	rig.clips.strike(rig, 0.3, 0.1, 0.3, 0)
	assert_false(RiotAttackCard.held(rig), "a blow is no pose")
	rig.clips.strike(rig, RiotAttackCard.HELD_S * 2.0, 0.0, 0.0, 0)
	assert_true(RiotAttackCard.held(rig))
	assert_eq(RiotAttackCard.row_at(rig.clips.strike_t, rig.clips.strike_ph), 0)
	rig.clips.strike_t = INF
	rig.clips.sample(rig, 0.016)
	assert_eq(rig.strike_arm, -1, "let go, the arm comes down")
