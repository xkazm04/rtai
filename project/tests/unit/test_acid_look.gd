extends GutTest
## The weekend lab's saturated yard (--acid-look): off by default, its table loads, and its lights
## fit the shared budget and the photosensitivity rules.


func test_off_by_default() -> void:
	assert_false(AcidRules.wanted())


func test_every_art_row_loads() -> void:
	var rules: AcidRules = AcidRules.shipped()
	assert_true(rules.table.ok())
	for key: String in ["cover", "front", "shadows"]:
		for row: Dictionary in rules.rows(key):
			assert_not_null(rules.art(row, "art"), key)


func test_lamps_leave_room_for_the_fight() -> void:
	var lights: LightLayer = autofree(LightLayer.new())
	var lamps: int = AcidRules.shipped().rows("lamps").size()
	assert_lt(lamps * 2, lights.max_lights)


func test_no_light_flickers_and_kills_flash_under_three_a_second() -> void:
	for row: Dictionary in AcidRules.shipped().rows("light_kinds"):
		var hz: float = row["flicker_hz"]
		assert_eq(hz, 0.0)
	assert_lt(float(SimClock.TICK_RATE) / AcidStrikes.KILL_GAP, LightLayer.MAX_FLASH_HZ)


func test_shader_takes_every_floodlight() -> void:
	var code: String = AcidLook.SHADER.code
	assert_string_contains(code, "pools[%d]" % AcidRules.shipped().rows("floodlights").size())


func test_a_shape_thins_out_over_every_hostile_it_can_hold() -> void:
	assert_string_contains(AcidFront.SHADER.code, "foes[%d]" % AcidFront.FOES)


func test_a_kill_bursts_once_and_ages_out() -> void:
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	var bus: EventBus = autofree(EventBus.new())
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, rng)
	var lights: LightLayer = autofree(LightLayer.new())
	var strikes: AcidStrikes = autofree(AcidStrikes.make(AcidRules.shipped(), arena, lights))
	strikes.calm = true
	var foe: Fighter = Fighter.new()
	foe.id = 7
	foe.hp = 0.0
	arena.damaged.emit(foe, 1.0, &"claw", Vector2.ZERO, 1.0)
	assert_eq(strikes.marks(), 0, "a lethal hit leaves the burst to the kill")
	arena.kill_landed.emit(foe, &"claw", Vector2.RIGHT, Vector2.ZERO, &"cut")
	assert_eq(strikes.marks(), 2)
	arena.tick += SimClock.TICK_RATE
	strikes._process(0.0)
	assert_eq(strikes.marks(), 0)
