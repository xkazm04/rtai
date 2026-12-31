extends GutTest
## n45: Rivet gets out of a car at once (VehicleDoorPath.at_once). A post at the driver's door
## pushed him back into the middle of his own car; now he stands at the first open side.


class Street:
	extends VehicleWorld
	var wall: Rect2 = Rect2()
	var at: Vector2 = Vector2.ZERO

	func solid(x: float, y: float) -> bool:
		return wall.has_point(Vector2(x, y))

	func set_focus(p: Vector2, _in_car: bool) -> void:
		at = p

	func player_pos() -> Vector2:
		return at


var _svc: VehicleService = null
var _street: Street = null
var _car: VehicleBody = null


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_svc = VehicleService.new()
	_svc.setup(World.build_context(bus, data, 1))
	_street = Street.new()
	_svc.world = _street
	_car = _svc.spawn_parked(&"sedan", Vector2(10, 10), Vector2.RIGHT)
	_svc.seat(_car)


func test_a_free_door_is_the_door_as_before() -> void:
	assert_eq(_svc.exit(), Vector2(10, 10 - VehicleService.DOOR_OFF))


func test_a_wall_at_the_door_lets_him_out_on_another_side() -> void:
	_street.wall = Rect2(0, 0, 30, 8)
	var out: Vector2 = _svc.exit()
	assert_gt(out.y, 11.6, "south of the car, the wall is north")
	assert_true(VehicleDoorPath.clear(_svc, out, out, _svc.doors.radius), "in no wall, in no car")
	assert_eq(_street.at, out)


func test_walled_in_all_round_it_is_the_door_again() -> void:
	_street.wall = Rect2(0, 0, 30, 30)
	assert_eq(_svc.exit(), Vector2(10, 10 - VehicleService.DOOR_OFF))
