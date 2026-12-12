extends GutTest
## n39 gfx: the sky switch, the rain layer and the contact hatch material.


func after_each() -> void:
	SkyN39.forced = &""
	LookN39.forced = -1


func test_the_default_sky_is_day() -> void:
	assert_eq(SkyN39.of(""), SkyN39.DAY)
	assert_eq(SkyN39.id(), SkyN39.DAY, "no --sky-n39 on the test run's command line")


func test_an_unknown_sky_is_day() -> void:
	assert_eq(SkyN39.of("noon"), SkyN39.DAY)


func test_dusk_and_rain_grade_as_dusk() -> void:
	assert_eq(SkyN39.grade_of(SkyN39.of("dusk")), &"dusk")
	assert_eq(SkyN39.grade_of(SkyN39.of("rain")), &"dusk")
	assert_eq(SkyN39.grade_of(SkyN39.DAY), &"day")


func test_only_rain_floods_the_street() -> void:
	assert_eq(SkyN39.wet_of(SkyN39.DAY), 0.0)
	assert_eq(SkyN39.wet_of(SkyN39.DUSK), 0.0)
	assert_gt(SkyN39.wet_of(SkyN39.RAIN), 0.3)


func test_the_dusk_grade_is_a_table_row_between_day_and_night() -> void:
	var layer: LightLayer = autofree(LightLayer.new())
	assert_true(layer.grades.has(&"dusk"))
	var dusk: float = layer.grades[&"dusk"]["paper_level"]
	var night: float = layer.grades[&"night"]["paper_level"]
	assert_gt(dusk, night)
	assert_lt(dusk, 1.0)


func test_no_rain_layer_under_a_dry_sky() -> void:
	SkyN39.forced = SkyN39.DUSK
	var parent: Node = autofree(Node.new())
	assert_null(RainLayer.mount(parent))


func test_the_rain_layer_mounts_above_the_lights() -> void:
	SkyN39.forced = SkyN39.RAIN
	var parent: Node = autofree(Node.new())
	var rain: RainLayer = RainLayer.mount(parent)
	assert_not_null(rain)
	assert_eq(rain.layer, RenderLayers.canvas(&"light"))


func test_rain_time_is_the_sim_tick() -> void:
	assert_almost_eq(RainLayer.seconds(120), 2.0, 0.0001)
	assert_almost_eq(RainLayer.seconds(216000 + 60), 1.0, 0.0001)


func test_the_contact_hatch_is_null_when_the_look_is_off() -> void:
	LookN39.forced = 0
	assert_null(ContactHatch.material())
	assert_eq(ContactHatch.slide_k(), 1.0)


func test_the_contact_hatch_is_one_shared_material_under_the_look() -> void:
	LookN39.forced = 1
	var a: ShaderMaterial = ContactHatch.material()
	assert_not_null(a)
	assert_same(a, ContactHatch.material())
	assert_gt(ContactHatch.slide_k(), 1.0)
