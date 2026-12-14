extends GutTest
## n40 gfx: rain as a place (sky_places.json `gauntlet_rain`, behind --look-n40): the row's
## rule, the rain grade, the rain setting in over its ticks and the gauntlet hook that starts it.


func after_each() -> void:
	SkyN39.forced = &""
	SkyN39.forced_places = -1
	SkyN39.leave()
	LookN40.forced = -1
	StreetWear.wet = 0.0
	StreetWear.rain_amt = -1.0


func test_the_rain_place_needs_the_n40_look() -> void:
	SkyN39.forced_places = 1
	LookN40.forced = 0
	assert_eq(SkyN39.place(&"gauntlet_rain"), {}, "off: the n39 places only")
	assert_false(SkyN39.place(&"gauntlet_late").is_empty(), "the dusk place is untouched")
	LookN40.forced = 1
	var row: Dictionary = SkyN39.place(&"gauntlet_rain")
	var sky: String = row.get("sky", "")
	assert_eq(sky, "rain")
	var rain_block: float = row.get("from_block", 0.0)
	var dusk_block: float = SkyN39.place(&"gauntlet_late").get("from_block", 0.0)
	assert_gt(rain_block, dusk_block, "the rain comes after the dusk")


func test_the_n40_look_alone_turns_the_rain_place_on() -> void:
	LookN40.forced = 1
	assert_false(SkyN39.places_on(), "no --sky-n39 or --n39 on the test command line")
	assert_false(SkyN39.place(&"gauntlet_rain").is_empty())
	assert_eq(SkyN39.place(&"gauntlet_late"), {}, "the dusk place still needs its own rule")


func test_an_explicit_sky_keeps_the_rain_place_off() -> void:
	LookN40.forced = 1
	SkyN39.forced = SkyN39.DUSK
	assert_eq(StreetSky.row(StreetSky.RAIN_PLACE), {})


func test_the_rain_has_its_own_grade_only_under_the_n40_look() -> void:
	LookN40.forced = 0
	assert_eq(SkyN39.grade_of(SkyN39.RAIN), SkyN39.DUSK, "n39: rain is graded as dusk")
	LookN40.forced = 1
	assert_eq(SkyN39.grade_of(SkyN39.RAIN), SkyN39.RAIN)
	var layer: LightLayer = LightLayer.new()
	add_child_autofree(layer)
	var rain: float = layer.grades[&"rain"]["paper_level"]
	var dusk: float = layer.grades[&"dusk"]["paper_level"]
	var night: float = layer.grades[&"night"]["paper_level"]
	assert_lt(rain, dusk, "darker than dusk: a lamp has a page to cut out of")
	assert_gt(rain, night, "lighter than night: a fight still reads")
	assert_true(StreetLampPools.lit(&"rain"), "the lamps are on in the rain")


func test_the_rain_sets_in_over_its_ticks_and_the_water_lags_it() -> void:
	var fall: RainFall = RainFall.new(null, 100)
	assert_false(fall.advance(1000))
	assert_almost_eq(StreetWear.rain_now(), 0.0, 0.001)
	assert_false(fall.advance(1050))
	assert_almost_eq(StreetWear.rain_now(), 0.5, 0.001)
	assert_lt(StreetWear.wet, SkyN39.RAIN_WET * 0.5, "the street soaks after the rain starts")
	assert_true(fall.advance(1100))
	assert_almost_eq(StreetWear.rain_now(), 1.0, 0.001)
	assert_almost_eq(StreetWear.wet, SkyN39.RAIN_WET, 0.001)


func test_no_ramp_reads_the_sky() -> void:
	assert_eq(StreetWear.rain_now(), 0.0, "a dry sky and no place: no rain on the print")
	SkyN39.forced = SkyN39.RAIN
	assert_eq(StreetWear.rain_now(), 1.0)


func test_the_street_rain_starts_the_rain_layer_once_at_its_block() -> void:
	LookN40.forced = 1
	var layer: LightLayer = LightLayer.new()
	add_child_autofree(layer)
	var sky: StreetSky = StreetSky.new()
	sky.lights = layer
	sky.from_block = 8
	sky.sky = SkyN39.RAIN
	sky.fade_ticks = 60
	sky.reach(7)
	assert_eq(layer._rain, null, "a dry street before its block")
	sky.reach(8)
	assert_not_null(layer._rain, "the rain layer is mounted")
	layer.step(10, Vector2.ZERO)
	layer.step(70, Vector2.ZERO)
	assert_eq(layer.grade, &"rain")
	assert_almost_eq(StreetWear.wet, SkyN39.RAIN_WET, 0.001)


func test_a_dusk_place_never_rains() -> void:
	var layer: LightLayer = LightLayer.new()
	add_child_autofree(layer)
	var sky: StreetSky = StreetSky.new()
	sky.lights = layer
	sky.from_block = 5
	sky.sky = SkyN39.DUSK
	sky.reach(5)
	assert_eq(layer._rain, null)


func test_under_the_n40_look_a_shop_window_fans_from_its_front_into_the_road() -> void:
	LookN40.forced = 1
	var road: Rect2 = Rect2(0.0, -5.0, 300.0, 10.0)
	var deck: Dictionary = {"front": "retail", "lots": 1, "sidewalk_m": 2.5, "fixtures": []}
	var rows: Array[Array] = StreetLampPools.block_lights(deck, 30.0, 30.0, road)
	assert_eq(rows.size(), 2)
	var kind: StringName = rows[0][0]
	assert_eq(kind, StreetLampPools.SPILL_KIND)
	var north: Vector2 = rows[0][1]
	var north_heading: float = rows[0][2]
	var south_heading: float = rows[1][2]
	var back: float = maxf(2.5, StreetLampPools.FAN_BACK_M)
	assert_almost_eq(north.y, -5.0 - StreetLampPools.KERB_M - back, 0.01, "at the shopfront line")
	assert_almost_eq(north_heading, PI * 0.5, 0.001, "aimed south, across the pavement")
	assert_almost_eq(south_heading, -PI * 0.5, 0.001, "aimed north")
	var layer: LightLayer = LightLayer.new()
	add_child_autofree(layer)
	var cone: float = layer.kinds[StreetLampPools.SPILL_KIND]["cone_deg"]
	assert_gt(cone, 60.0, "a wide fan, wide enough to lay a streak in the rain")


func test_the_street_drop_rings_run_on_the_sim_clock() -> void:
	var wear: StreetWear = StreetWear.new()
	wear._build()
	var before: StreetWear = StreetWear.live
	StreetWear.live = wear
	var rain: RainLayer = RainLayer.new()
	rain._build()
	rain.step(600, Vector2.ZERO)
	var t: float = wear._mat.get_shader_parameter(&"rain_t")
	assert_almost_eq(t, 10.0, 0.001, "tick 600 = 10 s, not the wall clock")
	StreetWear.live = before
	rain.free()
	wear.free()


func test_under_the_n40_look_a_lamp_post_lays_the_crisp_disc() -> void:
	LookN40.forced = 1
	var road: Rect2 = Rect2(0.0, -5.0, 300.0, 10.0)
	var deck: Dictionary = {"front": "depot", "fixtures": [{"art": "lamp_post", "at": [26, -6.5]}]}
	var rows: Array[Array] = StreetLampPools.block_lights(deck, 0.0, 30.0, road)
	var kind: StringName = rows[0][0]
	assert_eq(kind, StreetLampPools.DISC_KIND)


func test_under_the_n40_look_the_headlight_takes_its_softer_beam() -> void:
	LookN40.forced = 0
	var off: LightLayer = LightLayer.new()
	add_child_autofree(off)
	var off_r: float = off.kinds[&"headlight"]["radius_m"]
	LookN40.forced = 1
	var on: LightLayer = LightLayer.new()
	add_child_autofree(on)
	var on_r: float = on.kinds[&"headlight"]["radius_m"]
	var on_cone: float = on.kinds[&"headlight"]["cone_deg"]
	var off_cone: float = off.kinds[&"headlight"]["cone_deg"]
	assert_lt(on_r, off_r, "a shorter beam")
	assert_lt(on_cone, off_cone, "a narrower beam")
