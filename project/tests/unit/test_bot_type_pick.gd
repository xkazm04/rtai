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
	assert_eq(BotTypePick.pick(slots, slots[3], 10.0, 1.6, &"shield_robot").id, &"plasma_rifle")
	assert_eq(BotTypePick.pick(slots, slots[3], 35.0, 1.6, &"shield_robot").id, &"pistol")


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
