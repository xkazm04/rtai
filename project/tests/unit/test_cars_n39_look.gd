extends GutTest
## Night n39, what a car shows and casts (render only, under CarsN39.on()): the fuse as a burn
## share on the card and the lighter damage card under it; the body's dive under the brake and
## squat off the line; headlights on a lit grade only, the siren of a hunting cruiser by day
## too, everything released with the car.

## A fire sheet reads amber below this many sampled vermilion texels: BC7 edge texels only. The
## vermilion sheets had 2274 (flat), 2729 (p55) and 3495 (p70); the amber ones keep 75-218.
const AMBER_TEXELS: int = 400


## An empty free-roam city.
class City:
	extends VehicleWorld

	func open_city() -> bool:
		return true


func after_each() -> void:
	CarsN39.override = ""


func _car(vel: Vector2 = Vector2.ZERO) -> VehicleBody:
	var p: VehicleProfile = VehicleProfile.load_all()[&"sedan"]
	var car: VehicleBody = VehicleBody.new(1, p, Vector2.ZERO, Vector2.RIGHT)
	car.vel = vel
	return car


func test_a_car_on_its_fuse_carries_its_burn_step_in_the_card_wear() -> void:
	CarsN39.override = "on"
	var car: VehicleBody = _car()
	car.state = VehicleBody.State.D2
	assert_eq(VehicleBurnLook.wear(car), VehicleCards.wear(VehicleBody.State.D2, 1), "as before")
	car.fire_t = VehicleFuseLook.fuse_s() * 0.5
	var wear: int = VehicleBurnLook.wear(car)
	assert_eq(wear / VehicleBurnLook.BIT, 32, "half the fuse gone: step 32 of 63")
	assert_eq(
		wear % VehicleBurnLook.BIT,
		VehicleCards.wear(VehicleBody.State.D1, 1),
		"under it the lighter damage card"
	)
	car.fire_t = 0.0
	assert_eq(VehicleBurnLook.wear(car) / VehicleBurnLook.BIT, 1, "lit this tick: already burning")
	car.state = VehicleBody.State.WRECK
	assert_eq(VehicleBurnLook.share(car), 0.0, "a wreck is the wreck card")


func test_no_burn_share_without_the_flag() -> void:
	CarsN39.override = "off"
	var car: VehicleBody = _car()
	car.fire_t = 2.0
	assert_eq(VehicleBurnLook.share(car), 0.0)


func test_the_body_dives_under_the_brake_and_squats_off_the_line() -> void:
	var att: VehicleAttitude = VehicleAttitude.new()
	var car: VehicleBody = _car(Vector2.RIGHT * 20.0)
	assert_eq(att.shift_for(car), Vector2.ZERO, "steady: on its wheels")
	for k: int in 20:
		car.vel -= Vector2.RIGHT * 16.0 * SimClock.TICK_DT  # the brake
		@warning_ignore("return_value_discarded")
		att.shift_for(car)
	assert_gt(att.dive_of(1), 0.15, "the body nods toward the nose")
	assert_lte(att.dive_of(1), VehicleAttitude.DIVE_M)
	for k: int in 30:
		car.vel += Vector2.RIGHT * 9.0 * SimClock.TICK_DT  # the throttle
		@warning_ignore("return_value_discarded")
		att.shift_for(car)
	assert_lt(att.dive_of(1), -0.08, "and sits back when it pulls away")
	assert_gte(att.dive_of(1), -VehicleAttitude.SQUAT_M)
	for k: int in 60:
		@warning_ignore("return_value_discarded")
		att.shift_for(car)
	assert_almost_eq(att.dive_of(1), 0.0, 0.005, "level again at a steady speed")


func test_headlights_on_a_lit_grade_only_and_a_hunters_siren_by_day() -> void:
	CarsN39.override = "on"
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(bus, DataStore.new(), 1))
	svc.world = City.new()
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2.ZERO, Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	var cop: VehicleBody = svc.spawn_parked(VehiclePursuit.KIND, Vector2(-20, 0), Vector2.RIGHT, 8)
	var layer: LightLayer = autofree(LightLayer.new())
	var lamps: VehicleLamps = VehicleLamps.new()
	lamps.lights = layer
	lamps.observe(svc)
	assert_eq(lamps.held, 0, "day, nobody hunting: nothing")
	svc.night.pursuit.cars.append(cop.id)
	svc.night.pursuit.cursor[cop.id] = 0
	lamps.observe(svc)
	assert_eq(lamps.held, 1, "day: the hunting cruiser's siren")
	layer.set_grade(&"dusk")
	lamps.observe(svc)
	assert_eq(lamps.held, 2 * lamps.lamps.size() + 1, "dusk: both cars' headlights and the siren")
	car.fire_t = 1.0
	lamps.observe(svc)
	assert_eq(lamps.held, 2 * lamps.lamps.size() + 2, "and the fuse's flicker on Rivet's car")
	svc.cars.erase(cop)
	svc.cars.erase(car)
	lamps.observe(svc)
	assert_eq(lamps.held, 0, "the cars are gone: every light released")


## Opaque pixels of `path` that the palette gate reads as vermilion (r - max(g, b) >= 0.31),
## one in every 16 sampled.
func _vermilion(path: String) -> int:
	var img: Image = (load(path) as Texture2D).get_image()
	if img.is_compressed():
		@warning_ignore("return_value_discarded")
		img.decompress()
	var n: int = 0
	for y: int in range(0, img.get_height(), 4):
		for x: int in range(0, img.get_width(), 4):
			var c: Color = img.get_pixel(x, y)
			if c.a > 0.5 and c.r - maxf(c.g, c.b) >= 0.31:
				n += 1
	return n


func test_a_cars_fire_prints_amber_by_default() -> void:
	# n39 round 4 (owner verdict: one amber fire for the whole game): the shipped sheets are the
	# amber recolour now, flag or not. BC7 leaves a few ink-edge texels over the gate.
	for path: String in [VehicleFire.SHEET, VehicleFire.AMBER_FLAT]:
		assert_lt(_vermilion(path), AMBER_TEXELS, path + ": the flat burst is amber")
	for art: String in ["p55", "p70"]:
		assert_lt(_vermilion(VehicleFire.PITCH_SHEET % art), AMBER_TEXELS, art + ": fire is amber")
		assert_lt(_vermilion(VehicleFire.AMBER_SHEET % art), AMBER_TEXELS, art + ": the flag's too")
	if ViewMode.shared().art == "":
		return
	CarsN39.override = "off"
	var off_sheet: Texture2D = VehicleFire.pitch_sheet()
	CarsN39.override = "on"
	assert_ne(VehicleFire.pitch_sheet(), off_sheet, "the flag swaps the sheet")
