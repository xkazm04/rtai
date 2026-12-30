extends GutTest
## n45 (--cruiser-loose-n45): a hunting cruiser that has driven into the kerb's parked cars backs
## out, goes round them and hunts on (VehiclePursuitBack, VehicleWayOut).

const ROW_X: int = 30


## An open city with a block of parked cars, 5 m deep and 8 m wide, across the way at ROW_X.
class Block:
	extends VehicleWorld

	func open_city() -> bool:
		return true

	func solid(x: float, y: float) -> bool:
		return x >= ROW_X and x < ROW_X + 5 and y >= -3.0 and y < 5.0


var _svc: VehicleService
var _cop: VehicleBody


func before_each() -> void:
	_start(["--car-loose-n45=on", "--cruiser-loose-n45=on", "--cars-n39=on", "--cars-n40=on"])


func after_each() -> void:
	_svc = null
	_cop = null
	LaunchArgs.parse()


## Rivet far down the street, and a cruiser that stands with its nose on the block.
func _start(flags: PackedStringArray) -> void:
	LaunchArgs.parse(flags)
	_svc = VehicleService.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_svc.setup(World.build_context(bus, data, 1))
	_svc.world = Block.new()
	_svc.driving = _svc.spawn_parked(&"sedan", Vector2(90, 0), Vector2.RIGHT)
	bus.wanted_changed.emit(2)
	var at: Vector2 = Vector2(ROW_X - VehicleContacts.HALF_L - 0.1, 0.0)
	_cop = _svc.spawn_parked(VehiclePursuit.KIND, at, Vector2.RIGHT, VehiclePursuit.ART)
	var pu: VehiclePursuit = _svc.night.pursuit
	pu.cars.append(_cop.id)
	pu.cursor[_cop.id] = pu.trail_end()
	pu._next_spawn = 100000


func _play(ticks: int) -> void:
	for i: int in ticks:
		_svc.step(i, TickInput.new(1 << VehicleService.BIT_HANDBRAKE, 0, 0))


func test_it_backs_out_goes_round_and_hunts_on() -> void:
	_play(60)
	assert_lt(_cop.vel.dot(_cop.head), 0.0, "it reverses")
	_play(360)
	assert_gt(_cop.pos.x, ROW_X + 6.0, "past the block")
	assert_eq(_svc.night.pursuit.way_back.times, 1, "at the first try")


func test_off_it_stands_there() -> void:
	_start(["--car-loose-n45=on", "--cars-n39=on", "--cars-n40=on"])
	assert_null(_svc.night.pursuit.way_back)
	_play(420)
	assert_lt(_cop.pos.x, float(ROW_X))


func test_it_needs_the_whole_hull() -> void:
	LaunchArgs.parse(PackedStringArray(["--cruiser-loose-n45=on"]))
	assert_false(VehiclePursuitBack.on())


func test_beside_his_stopped_car_it_stays() -> void:
	_svc.driving.pos = Vector2(ROW_X - 4.0, 6.0)
	_play(50)
	assert_eq(_svc.night.pursuit.way_back.times, 0)


func test_the_stall_after_a_crash_is_not_cut_short() -> void:
	var pu: VehiclePursuit = _svc.night.pursuit
	pu.stall_until[_cop.id] = VehiclePursuit.STALL_TICKS
	_play(VehiclePursuit.STALL_TICKS - 1)
	assert_eq(pu.way_back.times, 0)
	assert_almost_eq(_cop.pos.x, ROW_X - VehicleContacts.HALF_L - 0.1, 0.2)


func test_a_car_behind_it_is_not_backed_into() -> void:
	var behind: Vector2 = _cop.pos - Vector2(5.2, 0.0)
	var other: VehicleBody = _svc.spawn_parked(&"sedan", behind, Vector2.RIGHT)
	_play(420)
	assert_eq(other.hp_lost, 0.0)
	assert_gt(_cop.pos.x, float(ROW_X), "it got out all the same")
