extends GutTest
## n35 types T5: the bot holds the carried weapon its target is weakest to.


func before_each() -> void:
	DamageResist.mode = &"on"
	BotTypePick.mode = &"on"


func after_each() -> void:
	DamageResist.mode = &""
	BotTypePick.mode = &""


func _slot(id: StringName, index: int, melee: bool, reach: float) -> BotView.Slot:
	var s: BotView.Slot = BotView.Slot.new()
	s.id = id
	s.index = index
	s.melee = melee
	s.reach = reach
	return s


func _slots() -> Array[BotView.Slot]:
	return [
		_slot(&"katana", 1, true, 1.6),
		_slot(&"chainsaw", 2, true, 1.6),
		_slot(&"plasma_sword", 3, true, 1.6),
		_slot(&"pistol", 4, false, 40.0),
		_slot(&"plasma_rifle", 5, false, 30.0),
	]


func test_close_picks_the_counter_blade() -> void:
	var slots: Array[BotView.Slot] = _slots()
	assert_eq(BotTypePick.pick(slots, slots[0], 1.0, 1.6, &"shield_robot").id, &"plasma_sword")
	assert_eq(BotTypePick.pick(slots, slots[0], 1.0, 1.6, &"war_machine").id, &"chainsaw")
	assert_eq(BotTypePick.pick(slots, slots[0], 1.0, 1.6, &"robot_thug").id, &"chainsaw")


func test_far_picks_a_reaching_gun_only() -> void:
	var slots: Array[BotView.Slot] = _slots()
	slots.remove_at(2)  # no plasma sword: the chainsaw (2.5) is under 2 x the plasma rifle (5.0)
	assert_eq(BotTypePick.pick(slots, slots[2], 10.0, 1.6, &"shield_robot").id, &"plasma_rifle")
	# out of the rifle's reach only the pistol (0.6) shoots: the chainsaw (2.5) is worth the run
	assert_eq(BotTypePick.pick(slots, slots[2], 35.0, 1.6, &"shield_robot").id, &"chainsaw")
	slots.remove_at(1)
	assert_eq(BotTypePick.pick(slots, slots[1], 35.0, 1.6, &"shield_robot").id, &"pistol")


func test_a_counter_blade_wins_at_range() -> void:
	var slots: Array[BotView.Slot] = _slots()
	# shield robot: the plasma rifle (5.0) skips the plate as the sword does: keep shooting
	assert_eq(BotTypePick.pick(slots, slots[3], 10.0, 1.6, &"shield_robot").id, &"plasma_rifle")
	# war machine: chainsaw 6.0 >= 2 x the plasma rifle 1.2: close in
	assert_eq(BotTypePick.pick(slots, slots[3], 10.0, 1.6, &"war_machine").id, &"chainsaw")
	# thug: chainsaw 3.0 >= 2 x the plasma rifle 1.0 (the pistol 0.85 is no better)
	assert_eq(BotTypePick.pick(slots, slots[4], 10.0, 1.6, &"robot_thug").id, &"chainsaw")
	# gunner: the plasma rifle 1.2 beats the pistol 0.9; the katana 1.5 is under 2 x 1.2
	assert_eq(BotTypePick.pick(slots, slots[3], 10.0, 1.6, &"robot_gunner").id, &"plasma_rifle")


func test_a_small_edge_keeps_the_reach_rule() -> void:
	var slots: Array[BotView.Slot] = _slots()
	# gunner: slash 1.5 vs rend 1.5 vs plasma 1.2: no blade beats the katana by MARGIN
	assert_eq(BotTypePick.pick(slots, slots[0], 1.0, 1.6, &"robot_gunner").id, &"katana")
	# humans carry no resist row: every k is 1
	assert_eq(BotTypePick.pick(slots, slots[3], 10.0, 1.6, &"patrol_cop").id, &"pistol")


func test_off_untyped_kind_and_no_slots_keep_the_choice() -> void:
	var slots: Array[BotView.Slot] = _slots()
	assert_eq(BotTypePick.pick(slots, slots[0], 1.0, 1.6, &"").id, &"katana")
	var empty: Array[BotView.Slot] = []
	assert_null(BotTypePick.pick(empty, null, 1.0, 1.6, &"shield_robot"))
	BotTypePick.mode = &"off"
	assert_eq(BotTypePick.pick(slots, slots[0], 1.0, 1.6, &"shield_robot").id, &"katana")


func test_k_of_a_null_slot_is_the_claw_and_a_plate_skip_doubles() -> void:
	assert_almost_eq(BotTypePick.k_of(null, &"shield_robot"), 0.7, 1e-6)
	var saw: BotView.Slot = _slot(&"chainsaw", 1, true, 1.6)
	assert_almost_eq(BotTypePick.k_of(saw, &"shield_robot"), 2.5, 1e-6)
	assert_almost_eq(BotTypePick.k_of(saw, &"war_machine"), 6.0, 1e-6)
	var sword: BotView.Slot = _slot(&"plasma_sword", 2, true, 1.6)
	assert_almost_eq(BotTypePick.k_of(sword, &"shield_robot"), 5.0, 1e-6)


func test_the_launch_flag_needs_damage_types() -> void:
	BotTypePick.mode = &""
	DamageResist.mode = &""
	LaunchArgs.parse([])
	assert_false(BotTypePick.on())
	LaunchArgs.parse(["--bot-switch=on"])
	assert_true(BotTypePick.on())
	LaunchArgs.parse(["--bot-switch=on", "--damage-types=off"])
	assert_false(BotTypePick.on())
	LaunchArgs.parse([])


func test_a_blade_at_exactly_twice_the_best_gun_wins() -> void:
	var slots: Array[BotView.Slot] = [
		_slot(&"pistol", 1, false, 40.0),
		_slot(&"rocket_launcher", 2, false, 40.0),
		_slot(&"chainsaw", 3, true, 1.6),
	]
	# thug: rocket blast 1.5 beats the pistol 0.85; the chainsaw rend 3.0 = 2 x 1.5
	assert_eq(BotTypePick.pick(slots, slots[0], 10.0, 1.6, &"robot_thug").id, &"chainsaw")
	slots.remove_at(2)
	assert_eq(BotTypePick.pick(slots, slots[0], 10.0, 1.6, &"robot_thug").id, &"rocket_launcher")
