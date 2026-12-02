extends GutTest
## wk 02 CL-07: before a boss wave the hand holds a counter when none is carried.

const RESERVE: Dictionary = {
	"boss": &"war_machine", "boss_wave": 5, "face": &"front", "ignore_min_wave": true, "wave": 4
}
const NONE: Array[StringName] = []


func before_each() -> void:
	DamageResist.mode = &"on"


func after_each() -> void:
	DamageResist.mode = &""
	BossCounter.mode = &""


func test_the_hand_before_wave_five_holds_the_chainsaw_when_nothing_answers_the_machine() -> void:
	for seed_value: int in range(1, 21):
		var draw: GauntletDraw = GauntletDraw.new(RngRegistry.new(seed_value))
		var hand: Array[StringName] = draw.offer(4, [], NONE, RESERVE)
		assert_has(hand, &"weapon_chainsaw", "seed %d" % seed_value)
		assert_eq(hand.size(), 3)


func test_a_carried_chainsaw_adds_no_counter_and_spends_no_ticket() -> void:
	var held: Array[StringName] = [&"chainsaw"]
	for seed_value: int in range(1, 11):
		var plain: GauntletDraw = GauntletDraw.new(RngRegistry.new(seed_value))
		var reserved: GauntletDraw = GauntletDraw.new(RngRegistry.new(seed_value))
		var hand: Array[StringName] = reserved.offer(4, [], held, RESERVE)
		assert_eq(hand, plain.offer(4, [], held))
		assert_does_not_have(hand, &"weapon_chainsaw")


func test_an_empty_reserve_is_today_draw_and_the_offer_count_holds() -> void:
	for seed_value: int in range(1, 11):
		var plain: GauntletDraw = GauntletDraw.new(RngRegistry.new(seed_value))
		var empty: GauntletDraw = GauntletDraw.new(RngRegistry.new(seed_value))
		assert_eq(empty.offer(4, [], NONE, {}), plain.offer(4, [], NONE))
	var draw: GauntletDraw = GauntletDraw.new(RngRegistry.new(3))
	assert_eq(draw.offer_count(4, 4, [], NONE), 1)


func test_without_ignore_min_wave_a_counter_below_its_min_wave_is_not_offered() -> void:
	var early: Dictionary = RESERVE.duplicate()
	early["ignore_min_wave"] = false
	early["wave"] = 2  # chainsaw min_wave 3
	var plain: GauntletDraw = GauntletDraw.new(RngRegistry.new(5))
	var reserved: GauntletDraw = GauntletDraw.new(RngRegistry.new(5))
	assert_eq(reserved.offer(2, [], NONE, early), plain.offer(2, [], NONE))
	var relaxed: Dictionary = RESERVE.duplicate()
	relaxed["wave"] = 2
	var hand: Array[StringName] = GauntletDraw.new(RngRegistry.new(5)).offer(2, [], NONE, relaxed)
	assert_has(hand, &"weapon_chainsaw")


func test_reserve_names_the_boss_only_before_a_boss_wave_and_only_when_on() -> void:
	var composer: GauntletComposer = GauntletComposer.shipped(RngRegistry.new(7))
	BossCounter.mode = &"on"
	var cfg: Dictionary = BossCounter.config()
	var r: Dictionary = BossCounter.reserve(cfg, composer, 5, 4)
	var boss: StringName = r.get("boss", &"")
	var boss_wave: int = r.get("boss_wave", 0)
	assert_eq(boss, &"war_machine")
	assert_eq(boss_wave, 5)
	assert_eq(BossCounter.reserve(cfg, composer, 3, 2), {})
	BossCounter.mode = &"off"
	assert_eq(BossCounter.config(), {})
	BossCounter.mode = &""
	assert_eq(BossCounter.config(), {}, "the table ships enabled false")
