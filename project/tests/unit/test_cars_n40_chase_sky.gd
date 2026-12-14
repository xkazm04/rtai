extends GutTest
## Night n40: a chase in the free-roam city brings the `city_chase` place's dusk
## (VehicleChaseSky): it falls when wanted 2+ finds Rivet at a wheel, holds while the heat is up
## (on foot too), and rises back once the heat has been gone CLEAR_S. Off without the flag.


class City:
	extends VehicleWorld

	func open_city() -> bool:
		return true


var _bus: EventBus = null


func after_each() -> void:
	CarsN40.override = ""
	CarsN39.override = ""
	SkyN39.forced_places = -1
	SkyN39.leave()


func _setup() -> Array:
	CarsN39.override = "on"
	CarsN40.override = "on"
	SkyN39.forced_places = 1
	_bus = EventBus.new()
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(_bus, DataStore.new(), 1))
	svc.world = City.new()
	var layer: LightLayer = LightLayer.new()
	add_child_autofree(layer)
	var sky: VehicleChaseSky = VehicleChaseSky.make(svc, layer)
	if sky != null:
		add_child_autofree(sky)
	return [svc, layer, sky]


func _seat(svc: VehicleService) -> void:
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2.ZERO, Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)


func _run(layer: LightLayer, svc: VehicleService, sky: VehicleChaseSky, ticks: int) -> void:
	for k: int in ticks:
		svc.night.pursuit.tick += 1
		sky.step(VehicleChaseSky.chasing(svc))
		layer.step(svc.night.pursuit.tick, Vector2.ZERO)


func test_nothing_without_the_flag() -> void:
	CarsN40.override = "off"
	SkyN39.forced_places = 1
	var layer: LightLayer = LightLayer.new()
	add_child_autofree(layer)
	var svc: VehicleService = VehicleService.new()
	assert_null(VehicleChaseSky.make(svc, layer))


func test_wanted_two_at_the_wheel_falls_to_dusk_and_lights_up() -> void:
	var made: Array = _setup()
	var svc: VehicleService = made[0]
	var layer: LightLayer = made[1]
	var sky: VehicleChaseSky = made[2]
	assert_not_null(sky)
	_seat(svc)
	_run(layer, svc, sky, 30)
	assert_eq(layer.grade, &"day", "no chase, no dusk")
	_bus.wanted_changed.emit(2)
	_run(layer, svc, sky, roundi(VehicleChaseSky.FALL_S * SimClock.TICK_RATE) + 2)
	assert_true(sky.entered)
	assert_eq(SkyN39.id(), SkyN39.DUSK)
	assert_eq(layer.grade, &"dusk", "the fall is done: the lamps read a lit grade")


func test_the_sky_rises_only_after_the_heat_is_gone_a_while() -> void:
	var made: Array = _setup()
	var svc: VehicleService = made[0]
	var layer: LightLayer = made[1]
	var sky: VehicleChaseSky = made[2]
	_seat(svc)
	_bus.wanted_changed.emit(3)
	_run(layer, svc, sky, 200)
	_bus.wanted_changed.emit(1)
	_run(layer, svc, sky, 400)
	assert_true(sky.entered, "a level still up keeps the chase's sky")
	_bus.wanted_changed.emit(0)
	_run(layer, svc, sky, roundi(VehicleChaseSky.CLEAR_S * SimClock.TICK_RATE) - 5)
	assert_true(sky.entered, "not before CLEAR_S of calm")
	_run(layer, svc, sky, 10 + roundi(VehicleChaseSky.RISE_S * SimClock.TICK_RATE))
	assert_false(sky.entered)
	assert_eq(SkyN39.id(), SkyN39.DAY)
	assert_eq(layer.grade, &"day")


func test_a_world_that_goes_mid_chase_leaves_no_dusk_behind() -> void:
	var made: Array = _setup()
	var svc: VehicleService = made[0]
	var layer: LightLayer = made[1]
	var sky: VehicleChaseSky = made[2]
	_seat(svc)
	_bus.wanted_changed.emit(2)
	_run(layer, svc, sky, 5)
	assert_eq(SkyN39.id(), SkyN39.DUSK)
	remove_child(sky)
	assert_eq(SkyN39.id(), SkyN39.DAY, "the next world mounts by day")
	sky.free()
