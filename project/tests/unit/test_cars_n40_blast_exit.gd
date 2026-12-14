extends GutTest
## Night n40: the car Rivet sits in blows and the blast throws him clear (VehicleBlastExit): he
## lands OUT_M from the wreck's centre on the first open side and is flung (knocked down) along
## the way out; a wall on his door's side puts him on the other. Off: the n39 door, 2 m out.


## An empty city that records the fling; `wall_left` stands a wall 2-3 m to the car's left.
class City:
	extends VehicleWorld
	var wall_left: bool = false
	var flings: Array[Vector4] = []

	func solid(_x: float, y: float) -> bool:
		return wall_left and y <= -2.0 and y > -3.0

	func fling_driver(at: Vector2, away: Vector2, _mps: float) -> void:
		flings.append(Vector4(at.x, at.y, away.x, away.y))


func after_each() -> void:
	CarsN40.override = ""


func _seated(world: City) -> VehicleService:
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(EventBus.new(), DataStore.new(), 1))
	svc.world = world
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2.ZERO, Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	car.state = VehicleBody.State.WRECK
	return svc


func test_the_blast_throws_him_out_of_the_flame() -> void:
	CarsN40.override = "on"
	var world: City = City.new()
	var svc: VehicleService = _seated(world)
	VehicleBlastExit.leave(svc)
	assert_null(svc.driving, "out of the car")
	assert_eq(world.flings.size(), 1, "and knocked down")
	var at: Vector2 = Vector2(world.flings[0].x, world.flings[0].y)
	assert_almost_eq(at.length(), VehicleBlastExit.OUT_M, 0.01)
	assert_lt(at.y, 0.0, "the driver's side (left of a car heading east)")
	assert_almost_eq(Vector2(world.flings[0].z, world.flings[0].w), Vector2.UP, Vector2.ONE * 0.01)


func test_a_wall_on_his_side_throws_him_the_other_way() -> void:
	CarsN40.override = "on"
	var world: City = City.new()
	world.wall_left = true
	var svc: VehicleService = _seated(world)
	VehicleBlastExit.leave(svc)
	assert_eq(world.flings.size(), 1)
	assert_gt(world.flings[0].y, 0.0, "the passenger's side")


func test_without_the_flag_he_steps_out_of_the_door() -> void:
	CarsN40.override = "off"
	var world: City = City.new()
	var svc: VehicleService = _seated(world)
	VehicleBlastExit.leave(svc)
	assert_null(svc.driving)
	assert_eq(world.flings.size(), 0, "no fling: the n39 exit")
