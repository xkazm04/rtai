extends GutTest
## n43 hunt (--hunt-n43): a city car that reaches Rivet on foot brakes at him or knocks him down;
## it never carries him (found by the street lane: 80 m at 17 m/s, unhurt). And he still cannot
## walk into a car, one that stands or one he leans on.

const Drive: GDScript = preload("res://tests/scenarios/scenario_vehicle_drive.gd")
const RADIUS: float = 0.45
const NOSE: Vector2 = Vector2.RIGHT


## Rivet stands in an empty east-bound lane and a sim car comes from `back_m` behind at `mps`.
## x = how far he went along the road on his feet, y = his knock-downs, z = the car's way.
func _meet(back_m: float, mps: float, fixed: bool) -> Vector3:
	var world: World = World.new()
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	world.start(bus, data, 53)
	var knocks: Array[int] = [0]  # a reference type: the lambda writes the same array
	var on_knock: Callable = func(_h: Vector2, _v: float, _d: float) -> void: knocks[0] += 1
	assert_eq(bus.rivet_knocked.connect(on_knock), OK)
	var city: CitySystem = CitySystem.new(false)
	world.add_system(city)
	city.spawner.targets = CityTargets.street(0, 0, 0)  # an empty street: only the test car
	city.residency.update(city.focus)
	var lane: Vector2 = Drive.call(&"_east_lane", city)
	var at: Vector2 = lane + NOSE * 32.0
	city.focus = at
	city.target = at
	city.body.pos = at
	var stage: RoamStage = RoamWorld.stage_for(city, null)
	world.add_system(stage)
	stage.arena.settle = BodySettle.new() if fixed else null
	stage.arena.rivet.pos = at
	var from: Vector2 = at - NOSE * back_m
	var spec: Array = [SimConst.K_CAR, from.x, from.y, 1.0, 0.0, 0, 0, mps, from.y, 0]
	var slot: int = city.sim.spawn(PackedFloat64Array(spec))
	var carried: float = 0.0
	for i: int in 10 * SimClock.TICK_RATE:
		var was: float = stage.arena.rivet.pos.x
		world.loop().step()
		if not city.body.knocked():
			carried += absf(stage.arena.rivet.pos.x - was)
	var way: float = CityWallMap.pos(city.sim, slot).x - from.x
	world.free()
	bus.free()
	data.free()
	return Vector3(carried, knocks[0], way)


func test_a_car_at_speed_never_carries_him() -> void:
	var main: Vector3 = _meet(24.0, 12.0, false)
	assert_gt(main.x, 10.0, "the fault, with the flag off: he rides before its nose")
	var now: Vector3 = _meet(24.0, 12.0, true)
	assert_lt(now.x, 1.0, "he stands, or he is knocked down")
	assert_gt(now.z, 10.0, "the car did come")
	gut.p("12 m/s: before %s, after %s (carried, knocks, car's way)" % [main, now])


func test_a_slow_car_never_carries_him() -> void:
	var now: Vector3 = _meet(7.0, 3.0, true)
	assert_lt(now.x, 1.0)
	gut.p("3 m/s from 7 m: %s" % now)


func test_he_cannot_walk_into_a_car_and_can_walk_out_of_one() -> void:
	var car: Array[Vector4] = [Vector4(10.0, 10.0, 1.0, 0.0)]
	var half: Vector2 = VehicleBody.PARKED_HALF
	for way: Vector2 in [
		Vector2(0.1, 0.0), Vector2(-0.1, 0.0), Vector2(0.0, 0.1), Vector2(0.07, 0.07)
	]:
		var p: Vector2 = Vector2(10.0, 10.0) - way * 80.0
		for i: int in 120:
			p = RoamCars.block(car, p, p + way, RADIUS)
			assert_eq(RoamCars.aside(car, p, RADIUS), p, "leaning on it does not move him")
		assert_almost_eq(RoamCars.push_out(car, p, RADIUS), p, Vector2(0.001, 0.001))
	var under: Vector2 = Vector2(10.0 + half.x - 0.5, 10.0)  # it stopped with its nose over him
	assert_eq(RoamCars.block(car, under, under, RADIUS), under, "it does not move him")
	assert_eq(RoamCars.block(car, under, under - NOSE * 0.1, RADIUS), under, "nor lets him deeper")
	var p: Vector2 = under
	for i: int in 30:
		p = RoamCars.block(car, p, p + NOSE * 0.1, RADIUS)
	assert_gt(p.x, 10.0 + half.x + RADIUS, "but he can walk out")
