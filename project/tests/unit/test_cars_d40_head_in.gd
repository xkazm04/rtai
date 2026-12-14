extends GutTest
## d40 (owner call 2 of n40): the flank comes in from a side street ahead of him
## (VehiclePursuitHeadIn). A street east-west along tile row 0 and a side street north-south along
## tile column 10: driving east at 18 m/s from x 8 he reaches the junction (x 84) in 4.2 s, and the
## cruiser starts 30 m down the side street, takes the turn ahead of him and boxes him. Off: the
## trail spawn, as n39.

const SPEED: float = 18.0


## 8 m tiles: row 0 is his street, column 10 the side street (driving asphalt, C_LANE), the rest
## building blocks (solid).
class Grid:
	extends VehicleWorld

	func surface(x: float, y: float) -> int:
		var t: Vector2i = Vector2i(floori(x / 8.0), floori(y / 8.0))
		return SimConst.C_LANE if t.y == 0 or t.x == 10 else SimConst.C_BUILD

	func solid(x: float, y: float) -> bool:
		return surface(x, y) == SimConst.C_BUILD

	func open_city() -> bool:
		return true


func after_each() -> void:
	CarsN40.override = ""
	CarsN39.override = ""


## [service, his car, the pursuit] with him driving east at `at`, one tail cruiser behind him.
func _chase(at: Vector2) -> Array:
	CarsN39.override = "on"
	var bus: EventBus = EventBus.new()
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(bus, DataStore.new(), 1))
	svc.world = Grid.new()
	var p: VehicleBody = svc.spawn_parked(&"sedan", at, Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(p.pos)
	p.vel = Vector2.RIGHT * SPEED
	var pu: VehiclePursuit = svc.night.pursuit
	var tail: VehicleBody = svc.spawn_parked(VehiclePursuit.KIND, at - Vector2(30.0, 0.0), p.head)
	pu.cars.append(tail.id)
	pu.cursor[tail.id] = pu.trail_end()
	bus.wanted_changed.emit(3)
	return [svc, p, pu]


func _send(made: Array) -> int:
	var svc: VehicleService = made[0]
	var p: VehicleBody = made[1]
	var pu: VehiclePursuit = made[2]
	return pu.head_in.send(pu, svc, p)


func test_off_the_flank_comes_on_the_trail() -> void:
	CarsN40.override = "off"
	var made: Array = _chase(Vector2(8.0, 6.0))
	assert_eq(_send(made), VehiclePursuitHeadIn.PASS)


func test_on_the_flank_starts_down_the_side_street_on_his_right() -> void:
	CarsN40.override = "on"
	var made: Array = _chase(Vector2(8.0, 6.0))
	var svc: VehicleService = made[0]
	var pu: VehiclePursuit = made[2]
	var id: int = _send(made)
	assert_gte(id, 0)
	var b: VehicleBody = VehiclePursuit.body(svc, id)
	assert_almost_eq(b.pos, Vector2(86.0, 34.0), Vector2.ONE * 1.0)
	assert_almost_eq(b.head, Vector2.UP, Vector2.ONE * 0.01)
	assert_true(pu.head_in.entering.has(id))


func test_too_far_from_the_junction_it_waits_then_takes_the_trail() -> void:
	CarsN40.override = "on"
	var made: Array = _chase(Vector2(-30.0, 6.0))
	assert_eq(_send(made), VehiclePursuitHeadIn.WAIT)
	var waits: int = 1
	while _send(made) == VehiclePursuitHeadIn.WAIT and waits <= VehiclePursuitHeadIn.WAIT_TICKS:
		waits += 1
	assert_eq(waits, VehiclePursuitHeadIn.WAIT_TICKS)


func test_the_second_cruiser_only() -> void:
	CarsN40.override = "on"
	var made: Array = _chase(Vector2(8.0, 6.0))
	var pu: VehiclePursuit = made[2]
	pu.cars.clear()
	assert_eq(_send(made), VehiclePursuitHeadIn.PASS)


func test_he_turns_off_and_the_cruiser_out_of_view_is_taken_back() -> void:
	CarsN40.override = "on"
	var made: Array = _chase(Vector2(8.0, 6.0))
	var svc: VehicleService = made[0]
	var p: VehicleBody = made[1]
	var pu: VehiclePursuit = made[2]
	var id: int = pu.head_in.send(pu, svc, p)
	pu.cars.append(id)
	p.head = Vector2.DOWN
	assert_eq(pu.head_in.step(pu, svc, p), 1)
	assert_null(VehiclePursuit.body(svc, id))
	assert_false(pu.cars.has(id))


func test_it_takes_the_turn_ahead_of_him_and_boxes_him() -> void:
	CarsN40.override = "on"
	var made: Array = _chase(Vector2(8.0, 6.0))
	var svc: VehicleService = made[0]
	var p: VehicleBody = made[1]
	var pu: VehiclePursuit = made[2]
	var id: int = pu.head_in.send(pu, svc, p)
	pu.cars.append(id)
	pu.cursor[id] = pu.trail_end()
	var input: TickInput = TickInput.new()
	for tick: int in 330:
		p.vel = p.head * SPEED
		svc.step(tick, input)
	assert_eq(pu.head_in.merged, 1)
	assert_gt(pu.drive_by.box_ticks, 0)
