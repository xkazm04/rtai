extends GutTest
## Night n39 round 4, the chase thins the street (sim, under CarsN39.on()): at wanted level 2 and
## up while Rivet drives, the world is asked to keep VehicleTrafficThin.SHARE of its traffic; on
## foot or below level 2 it gets its own number back (asked once, then left alone); the city
## lifts the nearest traffic car past the screen's edge, never a police car or one in view.


## An empty free-roam city that records what it was asked to keep.
class City:
	extends VehicleWorld
	var asked: Array[float] = []

	func open_city() -> bool:
		return true

	func thin_traffic(share: float, _at: Vector2) -> void:
		asked.append(share)


func after_each() -> void:
	CarsN39.override = ""


func _service(bus: EventBus) -> VehicleService:
	CarsN39.override = "on"
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(bus, DataStore.new(), 1))
	svc.world = City.new()
	return svc


func test_wanted_two_while_driving_thins_the_street_and_on_foot_restores_it() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	var city: City = svc.world as City
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2.ZERO, Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	var thin: VehicleTrafficThin = svc.night.traffic
	thin.settle(svc, 1)
	assert_eq(city.asked.size(), 0, "level 1: the city's own traffic, nobody asked")
	thin.settle(svc, 2)
	thin.settle(svc, 3)
	assert_eq(city.asked, [VehicleTrafficThin.SHARE, VehicleTrafficThin.SHARE] as Array[float])
	@warning_ignore("return_value_discarded")
	svc.exit()
	thin.settle(svc, 3)
	thin.settle(svc, 3)
	var last: float = city.asked[city.asked.size() - 1]
	assert_eq(last, 1.0, "on foot: the street fills again")
	assert_eq(city.asked.size(), 3, "restored once, then left alone")


func test_the_service_step_runs_it_under_the_flag() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2.ZERO, Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	bus.wanted_changed.emit(2)
	svc.step(1, TickInput.new())
	assert_eq((svc.world as City).asked, [VehicleTrafficThin.SHARE] as Array[float])


func test_the_city_lifts_the_nearest_traffic_car_past_the_screen() -> void:
	var snap: PackedFloat64Array = PackedFloat64Array()
	for rec: Array in [
		[4, SimConst.K_CAR, 20.0],  # in view: kept
		[5, SimConst.K_PCAR, 50.0],  # a police car: kept
		[6, SimConst.K_CAR, 90.0],
		[7, SimConst.K_CAR, 60.0],  # the nearest past the edge
		[8, SimConst.K_PED, 55.0],
	]:
		var row: PackedFloat64Array = PackedFloat64Array()
		@warning_ignore("return_value_discarded")
		row.resize(SimConst.SNAP_STRIDE)
		row[0] = rec[0]
		row[1] = rec[1]
		row[4] = rec[2]
		snap.append_array(row)
	snap.append_array([SimConst.SNAP_PROJ_BASE, 0.0, 0.0])
	assert_eq(CityChase.nearest_car_past(snap, Vector2.ZERO, CityChase.THIN_OUT_M), 7)
	assert_eq(CityChase.nearest_car_past(snap, Vector2.ZERO, 95.0), -1)
