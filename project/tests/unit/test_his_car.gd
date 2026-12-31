extends GutTest
## n45 his-car (render only, --his-car-n45): the car Rivet drives carries his paper line until he
## has walked away, the dents grow with the hp lost, and with the switch off every card's numbers
## are the before.


class Street:
	extends VehicleWorld
	var at: Vector2 = Vector2.ZERO

	func set_focus(p: Vector2, _in_car: bool) -> void:
		at = p

	func player_pos() -> Vector2:
		return at


var _svc: VehicleService = null
var _street: Street = null
var _car: VehicleBody = null
var _his: HisCar = null


func before_each() -> void:
	CarsN39.override = "on"
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_svc = VehicleService.new()
	_svc.setup(World.build_context(bus, data, 1))
	_street = Street.new()
	_svc.world = _street
	_car = _svc.spawn_parked(&"sedan", Vector2(10, 10), Vector2.RIGHT)
	_his = HisCar.new()
	_his.live = true


func after_each() -> void:
	CarsN39.override = ""


func _frames(n: int) -> void:
	for i: int in n:
		_his.look(_svc)


func _mark(b: VehicleBody) -> int:
	return int(HisCar.custom(0.0, 0.0, _his.wear(b)).a) % (HisCar.MARK_STEPS + 1)


func test_only_the_car_he_drives_is_marked_until_he_walks_away() -> void:
	var other: VehicleBody = _svc.spawn_parked(&"sedan", Vector2(20, 10), Vector2.RIGHT)
	_frames(60)
	assert_eq(_mark(_car), 0, "nobody has driven it yet")
	_svc.seat(_car)
	_frames(60)
	assert_eq(_mark(_car), HisCar.MARK_STEPS)
	assert_eq(_mark(other), 0)
	_svc.finish_exit(_car, Vector2(10, 12))
	_frames(60)
	assert_eq(_mark(_car), HisCar.MARK_STEPS, "he stands beside it")
	_street.at = Vector2(10, 11.0 + HisCar.FAR_M)
	_frames(60)
	assert_eq(_mark(_car), 0, "he has walked away")
	_street.at = Vector2(10, 12)
	_frames(60)
	assert_eq(_mark(_car), 0, "a car he left is a car like the others")


func test_dents_grow_with_what_it_lost_and_stay_while_it_burns() -> void:
	var last: int = 0
	for lost: float in [10.0, 35.0, 66.0, 99.9]:
		_car.hp_lost = lost
		_car.state = _svc.rules.state_for(lost, false)
		var w: int = int(HisCar.custom(0.0, 0.0, _his.wear(_car)).a)
		assert_gt(w, last, "more lost, more dents: %.0f" % lost)
		last = w
	_car.fire_t = VehicleFuseLook.fuse_s() * 0.5
	var c: Color = HisCar.custom(3.0, 1.0, _his.wear(_car))
	assert_eq(int(c.a), last, "the fire keeps the dents")
	assert_eq(int(c.g), 1 + 2 * 32, "the mirror flag, and half the fuse gone")
	assert_eq(int(c.b), VehicleCards.wear(VehicleBody.State.D2, _car.id), "its own state and seed")
	for v: float in [c.r, c.g, c.b, c.a]:
		assert_lte(v, 2048.0, "a half float keeps it whole")
	_car.state = VehicleBody.State.WRECK
	assert_eq(HisCar.custom(0.0, 0.0, _his.wear(_car)).a, 0.0, "a wreck is the wreck card")


func test_a_rammed_car_of_the_city_shows_its_dents_too() -> void:
	_frames(1)
	var hits: Dictionary[int, float] = {7: 10.0}
	var none: Array[int] = _svc.traffic.settle(hits, {7: 0} as Dictionary[int, int], _street)
	assert_eq(none.size(), 0, "a dented one drives on")
	var st: int = _svc.traffic.state[7]
	assert_gt(_his.wear_of(_svc.traffic, 7, st), HisCar.HURT)
	assert_eq(_his.wear_of(_svc.traffic, 8, 0), VehicleCards.wear(0, 8), "an untouched one")
	_his.live = false
	assert_eq(_his.wear_of(_svc.traffic, 7, st), VehicleCards.wear(st, 7))


func test_off_every_number_is_the_before() -> void:
	_his.live = false
	_svc.seat(_car)
	_frames(60)
	_car.hp_lost = 70.0
	_car.state = VehicleBody.State.D2
	var w: int = VehicleBurnLook.wear(_car)
	assert_eq(_his.wear(_car), w)
	assert_eq(HisCar.custom(5.0, 1.0, w), Color(5.0, 1.0, w, 0.0))
	_car.fire_t = 2.0
	w = VehicleBurnLook.wear(_car)
	assert_eq(_his.wear(_car), w)
	assert_eq(HisCar.custom(5.0, 1.0, w), Color(5.0, 1.0, w, 0.0))
	assert_eq(_his.hurt(70.0), 0)
