extends GutTest
## n39 gfx: the sky switch, the rain layer and the contact hatch material.

const ROAD: Rect2 = Rect2(0.0, -5.0, 300.0, 10.0)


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


func test_a_shop_block_fans_window_light_on_both_pavements_without_the_n40_look() -> void:
	LookN40.forced = 0  # d40 gfx: the fans ship with the n39 dusk, not only under --look-n40
	var deck: Dictionary = {"front": "retail", "lots": 2, "sidewalk_m": 2.5, "fixtures": []}
	var rows: Array[Array] = StreetLampPools.block_lights(deck, 30.0, 30.0, ROAD)
	LookN40.forced = -1
	assert_eq(rows.size(), 4, "two lots, a fan out of each front on both sides")
	var first: StringName = rows[0][0]
	assert_eq(first, StreetLampPools.SPILL_KIND, "no grey fog disc on the kerb")
	var north: Vector2 = rows[0][1]
	var south: Vector2 = rows[1][1]
	var back: float = maxf(2.5, StreetLampPools.FAN_BACK_M)
	var at_n: Vector2 = Vector2(37.5, -5.0 - StreetLampPools.KERB_M - back)
	assert_almost_eq(north, at_n, Vector2(0.01, 0.01))
	assert_almost_eq(south, Vector2(37.5, 5.0 + StreetLampPools.KERB_M + 2.5), Vector2(0.01, 0.01))


func test_a_warehouse_block_is_dark_but_for_its_lamp_posts() -> void:
	var deck: Dictionary = {
		"front": "depot",
		"lots": 3,
		"sidewalk_m": 1.7,
		"fixtures": [{"art": "lamp_post", "at": [26, -6.5]}, {"art": "bench", "at": [4, 7.0]}]
	}
	var rows: Array[Array] = StreetLampPools.block_lights(deck, 60.0, 30.0, ROAD)
	assert_eq(rows.size(), 1, "no window light; the bench is no lamp")
	var kind: StringName = rows[0][0]
	assert_eq(kind, StreetLampPools.KIND)
	var at: Vector2 = rows[0][1]
	assert_almost_eq(at, Vector2(86.0, -5.0 + StreetLampPools.INSET_M), Vector2(0.01, 0.01))


func test_the_street_lights_hold_nothing_by_day_and_light_at_dusk() -> void:
	var layer: LightLayer = autofree(LightLayer.new())
	var pools: StreetLampPools = StreetLampPools.new(layer)
	var deck: Dictionary = {"front": "arcade", "lots": 2, "sidewalk_m": 2.0, "fixtures": []}
	var rows: Array[Array] = StreetLampPools.block_lights(deck, 0.0, 30.0, ROAD)
	pools.lay(rows, 0)
	assert_eq(pools.held.size(), 0, "day: no lamps")
	layer.set_grade(&"dusk")
	pools.lay(rows, 0)
	assert_eq(pools.held.size(), 4)
	layer.set_grade(&"day")
	pools.lay(rows, 0)
	assert_eq(pools.held.size(), 0, "back to day: every pool removed")


func test_the_gauntlet_gets_no_pools_under_a_day_sky() -> void:
	SkyN39.forced = SkyN39.DAY
	var layer: LightLayer = autofree(LightLayer.new())
	assert_null(StreetLampPools.follow(layer, null))
