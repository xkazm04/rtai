extends GutTest
## n39 gfx round 4: the sky by place (sky_places.json), the grade's fall and the gauntlet's hook.


func after_each() -> void:
	SkyN39.forced = &""
	SkyN39.forced_places = -1
	SkyN39.leave()


func test_places_follow_the_flag_rule() -> void:
	assert_true(SkyN39.places_rule(true, "place", false), "--sky-n39=place")
	assert_true(SkyN39.places_rule(false, "", true), "--n39=on with no sky named")
	assert_false(SkyN39.places_rule(true, "day", true), "an explicit day wins over the umbrella")
	assert_false(SkyN39.places_rule(true, "dusk", false), "an explicit dusk is the whole run's sky")
	assert_false(SkyN39.places_rule(false, "", false), "no flag: day everywhere")


func test_no_place_sky_without_the_flag() -> void:
	assert_false(SkyN39.places_on(), "no --sky-n39 or --n39 on the test run's command line")
	assert_eq(SkyN39.place(&"gauntlet_late"), {})
	assert_eq(SkyN39.enter(&"city_chase"), SkyN39.DAY)


func test_the_table_names_a_later_gauntlet_block_and_the_chase() -> void:
	SkyN39.forced_places = 1
	var late: Dictionary = SkyN39.place(&"gauntlet_late")
	var late_sky: String = late.get("sky", "")
	assert_eq(late_sky, "dusk")
	var block: float = late.get("from_block", 0.0)
	assert_gt(block, 0.0, "a LATER block, not the run's first")
	var chase_sky: String = SkyN39.place(&"city_chase").get("sky", "")
	assert_eq(chase_sky, "dusk")


func test_entering_the_chase_darkens_the_sky_and_leaving_restores_day() -> void:
	SkyN39.forced_places = 1
	assert_eq(SkyN39.enter(&"city_chase"), SkyN39.DUSK)
	assert_eq(SkyN39.id(), SkyN39.DUSK)
	SkyN39.leave()
	assert_eq(SkyN39.id(), SkyN39.DAY)


func test_the_grade_falls_over_its_ticks() -> void:
	var fade: GradeFade = GradeFade.new({"paper_level": 1.0}, {"paper_level": 0.5}, 60)
	var mat: ShaderMaterial = ShaderMaterial.new()
	assert_false(fade.step(mat, 1000))
	assert_almost_eq(_level(mat), 1.0, 0.001)
	assert_false(fade.step(mat, 1030))
	assert_almost_eq(_level(mat), 0.75, 0.001)
	assert_true(fade.step(mat, 1060))
	assert_almost_eq(_level(mat), 0.5, 0.001)


func test_the_lamps_come_on_half_way_down_the_fall() -> void:
	var layer: LightLayer = LightLayer.new()
	add_child_autofree(layer)
	watch_signals(layer)
	layer.fade_grade(&"dusk", 60)
	layer.step(100, Vector2.ZERO)
	layer.step(120, Vector2.ZERO)
	assert_eq(layer.grade, &"day", "no pool lights a day page")
	layer.step(131, Vector2.ZERO)
	assert_eq(layer.grade, &"dusk")
	assert_signal_emit_count(layer, "grade_changed", 1)
	assert_true(StreetLampPools.lit(layer.grade))


func test_the_light_layer_grade_darkens_over_its_steps() -> void:
	var layer: LightLayer = LightLayer.new()
	add_child_autofree(layer)
	layer.step(500, Vector2.ZERO)
	layer.fade_grade(&"dusk", 60)
	var mat: ShaderMaterial = layer._grade.material as ShaderMaterial
	layer.step(501, Vector2.ZERO)
	assert_almost_eq(_level(mat), 1.0, 0.02, "the fall starts at the day page")
	layer.step(561, Vector2.ZERO)
	var dusk: float = layer.grades[&"dusk"]["paper_level"]
	assert_almost_eq(_level(mat), dusk, 0.001, "and ends at the dusk row")
	assert_true(layer._grade.visible)


func test_the_street_sky_falls_once_at_its_block() -> void:
	var layer: LightLayer = LightLayer.new()
	add_child_autofree(layer)
	var sky: StreetSky = StreetSky.new()
	sky.lights = layer
	sky.from_block = 5
	sky.sky = SkyN39.DUSK
	sky.fade_ticks = 0
	sky.reach(4)
	assert_false(sky.fallen)
	sky.reach(5)
	assert_true(sky.fallen)
	layer.step(1, Vector2.ZERO)
	assert_eq(layer.grade, &"dusk")


func test_no_street_sky_by_default() -> void:
	assert_eq(StreetSky.row(), {})
	SkyN39.forced_places = 1
	SkyN39.forced = SkyN39.RAIN
	assert_eq(StreetSky.row(), {}, "an explicit sky keeps the run's sky")


func _level(mat: ShaderMaterial) -> float:
	var v: float = mat.get_shader_parameter(&"paper_level")
	return v
