extends GutTest
## n45 (--cruiser-loose-n45), round three: a hunting cruiser backs straight out before the wheel
## comes round (VehicleWayOut), and a police car that stands is solid for it (VehiclePursuitRoom).

const FLAGS: PackedStringArray = [
	"--car-loose-n45=on", "--cruiser-loose-n45=on", "--cars-n39=on", "--cars-n40=on"
]


## An open city with one police car of the street, across the way at (30, 0), and maybe a wall.
class Street:
	extends VehicleWorld
	var car: bool = false
	var wall_x: float = INF

	func open_city() -> bool:
		return true

	func solid(x: float, y: float) -> bool:
		return x >= wall_x and x < wall_x + 5.0 and y >= -3.0 and y < 5.0

	func cars_near(at: Vector2, radius: float) -> PackedFloat64Array:
		if not car or at.distance_to(Vector2(30, 0)) > radius:
			return PackedFloat64Array()
		return PackedFloat64Array([7, 1, 30, 0, 0, 1, 0, 8])


var _svc: VehicleService
var _cop: VehicleBody
var _street: Street


func after_each() -> void:
	_svc = null
	_cop = null
	_street = null
	LaunchArgs.parse()


## Rivet far down the street, and a cruiser on his line at `x`, at `speed`.
func _start(flags: PackedStringArray, x: float, speed: float) -> void:
	LaunchArgs.parse(flags)
	_svc = VehicleService.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_svc.setup(World.build_context(bus, data, 1))
	_street = Street.new()
	_svc.world = _street
	_svc.driving = _svc.spawn_parked(&"sedan", Vector2(90, 0), Vector2.RIGHT)
	bus.wanted_changed.emit(2)
	_cop = _svc.spawn_parked(VehiclePursuit.KIND, Vector2(x, 0), Vector2.RIGHT, VehiclePursuit.ART)
	_cop.vel = Vector2.RIGHT * speed
	var pu: VehiclePursuit = _svc.night.pursuit
	pu.cars.append(_cop.id)
	pu.cursor[_cop.id] = pu.trail_end()
	pu._next_spawn = 100000


## Plays `ticks` and gives the least air there was to the police car of the street.
func _play(ticks: int) -> float:
	var least: float = INF
	for i: int in ticks:
		_svc.step(i, TickInput.new(1 << VehicleService.BIT_HANDBRAKE, 0, 0))
		var to: float = VehiclePursuitRoom.air(_cop.pos, _cop.head, Vector2(30, 0), Vector2.DOWN)
		least = minf(least, to)
	return least


func test_it_goes_straight_back_a_cars_length_first() -> void:
	_start(FLAGS, 30.0 - VehicleContacts.HALF_L - 0.1, 0.0)
	_street.wall_x = 30.0
	var from: Vector2 = _cop.pos
	while _cop.pos.distance_to(from) < 4.0 and _svc.night.pursuit.tick < 200:
		@warning_ignore("return_value_discarded")
		_play(1)
	assert_lt(_cop.pos.x, from.x - 3.9)
	assert_gt(_cop.head.x, 0.999, "the wheel is still straight")
	assert_true(VehiclePursuitBack.reverses(_svc.night.pursuit, _cop), "its lamps are lit")


func test_with_no_room_behind_it_turns_where_it_stands() -> void:
	_start(FLAGS, 30.0 - VehicleContacts.HALF_L - 0.1, 0.0)
	_street.wall_x = 30.0
	@warning_ignore("return_value_discarded")
	_svc.spawn_parked(&"sedan", _cop.pos - Vector2(5.4, 0.0), Vector2.RIGHT)
	var way: VehicleWayOut = VehicleWayOut.plan(_cop, _svc, Vector2.RIGHT, 10.0)
	assert_eq(way.back, 0.0)


func test_a_police_car_that_stands_is_not_driven_into() -> void:
	_start(FLAGS, 5.0, 12.0)
	_street.car = true
	assert_gt(_play(600), 0.0, "there is always air between the two")
	assert_gt(_cop.pos.x, 34.0, "and it got past")
	assert_eq(_cop.hp_lost, 0.0)
