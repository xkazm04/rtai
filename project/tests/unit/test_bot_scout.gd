extends GutTest
## wk 02 CL-04: --pick=scout adds pick_values.scout bonuses for a weapon that answers the next boss
## (or the next wave's main robot); greedy is unchanged.

const HAND: Array[StringName] = [&"stat_damage_10", &"weapon_chainsaw", &"ghost_tonnage"]


func after_each() -> void:
	DamageResist.mode = &""


func _picker(mode: StringName) -> BotPick:
	DamageResist.mode = &"on"
	var pilot: GauntletTestPlayer = GauntletTestPlayer.new()
	pilot.configure(&"average", mode, 7)
	return pilot._picker


func _intel(next_wave: int) -> Dictionary:
	var composer: GauntletComposer = GauntletComposer.shipped(RngRegistry.new(7))
	return {
		"boss": BossIntel.next_boss(composer, next_wave),
		"robot": BossIntel.main_robot(composer.compose(next_wave)),
	}


func test_at_pick_wave_four_scout_takes_the_chainsaw_and_greedy_takes_tonnage() -> void:
	var intel: Dictionary = _intel(5)
	assert_eq(_picker(&"scout").pick(HAND, 4, &"", intel), &"weapon_chainsaw")
	assert_eq(_picker(&"greedy").pick(HAND, 4, &"", intel), &"ghost_tonnage")


func test_at_pick_wave_one_both_take_tonnage() -> void:
	var intel: Dictionary = _intel(2)
	var boss: StringName = intel["boss"]
	assert_eq(boss, &"")
	assert_eq(_picker(&"scout").pick(HAND, 1, &"", intel), &"ghost_tonnage")
	assert_eq(_picker(&"greedy").pick(HAND, 1, &"", intel), &"ghost_tonnage")


func test_scout_bonus_values_come_from_the_table() -> void:
	var picker: BotPick = _picker(&"scout")
	var boss: Dictionary = {"boss": GauntletComposer.BOSS}
	assert_eq(picker.scout_bonus(&"chainsaw", boss), 7.0)
	assert_eq(picker.scout_bonus(&"pistol", boss), 0.0)
	assert_eq(picker.scout_bonus(&"plasma_rifle", {"robot": &"shield_robot"}), 2.0)
	assert_eq(picker.scout_bonus(&"chainsaw", {}), 0.0)
