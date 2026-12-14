extends GutTest
## Night n40: a hunting cruiser sees the kerb (VehiclePursuitSense). A 1 m prop or a parked car
## on its line is seen at the hull's width every metre, straight ahead too; it swerves to an open
## line or brakes. With the flag off the n39 cruiser is untouched (straight on it sees no wall).


## An empty city with a parked car (x 30..35, y -1..1) or a 1 m prop (x 31, y 1) on the road.
class Kerb:
	extends VehicleWorld
	var parked: bool = true
	var prop: bool = false
	var wide: bool = false

	func solid(x: float, y: float) -> bool:
		var half: float = 6.0 if wide else 1.0
		if parked and x >= 30.0 and x < 35.0 and y >= -half and y < half:
			return true
		return prop and x >= 31.0 and x < 32.0 and y >= 1.0 and y < 2.0


func after_each() -> void:
	CarsN40.override = ""


func _svc(world: Kerb) -> VehicleService:
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(EventBus.new(), DataStore.new(), 1))
	svc.world = world
	return svc


func _cruiser(svc: VehicleService, mps: float) -> VehicleBody:
	var b: VehicleBody = svc.spawn_parked(VehiclePursuit.KIND, Vector2.ZERO, Vector2.RIGHT)
	b.vel = Vector2.RIGHT * mps
	return b


func test_a_parked_car_ahead_is_seen_at_the_nose_distance() -> void:
	var svc: VehicleService = _svc(Kerb.new())
	var b: VehicleBody = _cruiser(svc, 20.0)
	var open: float = VehiclePursuitSense.open_m(b, svc, 0.0, 60.0)
	assert_almost_eq(open, 30.0 - VehiclePursuitSense.NOSE_M, 1.01)
	assert_eq(VehiclePursuitSense.open_m(b, svc, 4.0, 60.0), 60.0, "a lane over is open")


func test_a_one_metre_prop_by_the_hull_edge_shuts_the_run() -> void:
	var world: Kerb = Kerb.new()
	world.parked = false
	world.prop = true
	var svc: VehicleService = _svc(world)
	# n39's line check walks 2.5 m steps from 3 m (3, 5.5, ... 30.5, 33): the prop at 31 is missed
	var from: Vector2 = Vector2(0.0, 0.3)
	var to: Vector2 = Vector2(50.0, 0.3)
	var side: Vector2 = Vector2(0.0, 1.2)
	assert_true(VehiclePursuit.clear(svc, from + side, to + side), "n39 missed it")
	assert_false(VehiclePursuitSense.run(svc, from, to))


func test_with_the_flag_the_cruiser_swerves_round_a_parked_car() -> void:
	CarsN40.override = "on"
	var svc: VehicleService = _svc(Kerb.new())
	var b: VehicleBody = _cruiser(svc, 20.0)
	b.pos = Vector2(14.0, 0.0)  # 16 m short at 20 m/s: 0.8 s
	var stick: Vector2 = VehiclePursuitAvoid.around(b, svc, Vector2(0.0, 1.0))
	assert_true(absf(stick.x) >= VehiclePursuitAvoid.SWERVE - 0.01, "it takes the open lane")


func test_with_every_line_shut_it_brakes() -> void:
	CarsN40.override = "on"
	var world: Kerb = Kerb.new()
	world.wide = true
	var svc: VehicleService = _svc(world)
	var b: VehicleBody = _cruiser(svc, 20.0)
	b.pos = Vector2(14.0, 0.0)
	var stick: Vector2 = VehiclePursuitAvoid.around(b, svc, Vector2(0.0, 1.0))
	assert_eq(stick.y, -1.0, "0.7 s from a shut road at 20 m/s: full brake")


func test_without_the_flag_the_n39_cruiser_sees_no_wall_straight_on() -> void:
	CarsN40.override = "off"
	var svc: VehicleService = _svc(Kerb.new())
	var b: VehicleBody = _cruiser(svc, 20.0)
	b.pos = Vector2(14.0, 0.0)
	var stick: Vector2 = VehiclePursuitAvoid.around(b, svc, Vector2(0.0, 1.0))
	assert_eq(stick, Vector2(0.0, 1.0))


func test_a_cruiser_turning_on_its_trail_ignores_the_wall_off_its_nose() -> void:
	CarsN40.override = "on"
	var world: Kerb = Kerb.new()
	var svc: VehicleService = _svc(world)
	var b: VehicleBody = _cruiser(svc, 12.0)
	b.pos = Vector2(20.0, 0.0)
	var turning: Vector2 = Vector2(0.8, 1.0)
	var stick: Vector2 = VehiclePursuitAvoid.around(b, svc, turning)
	assert_eq(stick.y, 1.0, "no brake for the wall straight ahead while it turns")


func test_it_leaves_the_trail_for_him_only_with_a_hull_wide_road() -> void:
	var world: Kerb = Kerb.new()
	world.parked = false
	world.prop = true
	var svc: VehicleService = _svc(world)
	var from: Vector2 = Vector2(0.0, 0.3)
	var to: Vector2 = Vector2(40.0, 0.3)
	CarsN40.override = "off"
	assert_true(VehiclePursuitSense.open_to(svc, from, to), "n39: the thin line misses the prop")
	CarsN40.override = "on"
	assert_false(VehiclePursuitSense.open_to(svc, from, to), "n40: its hull would clip it")
