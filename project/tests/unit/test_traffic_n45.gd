extends GutTest
## n45 (--traffic-n45): city cars that do not stand inside each other, on the GDScript reference
## (the native twin is held to it by tests/parity, which runs the tidy traffic too).

const ROAD_Y: float = 64.0 * 4 + 12.0
const CAM: Vector2 = Vector2(64.0 * 4 + 40.0, ROAD_Y)
const LANE: float = ROAD_Y + 2.0
const E: int = 0
const S: int = 1
const W: int = 2
const N: int = 3

var _gen: CityGen


func before_all() -> void:
	_gen = CityGen.from_tables(CitySystem.DISTRICT, CitySystem.TEXTURES)


func _sim(mode: int) -> CitySimRef:
	var sim: CitySimRef = CitySimRef.new()
	sim.init(7)
	sim.set_radii(80.0, 160.0, 14.0)
	for cy: int in range(1, 4):
		for cx: int in range(1, 4):
			var c: CityChunk = _gen.gen_chunk(cx, cy)
			sim.stamp_chunk(cx, cy, c.tiles, c.cells)
	sim.set_traffic(mode)
	return sim


func _car(sim: CitySimRef, x: float, vmax: float = 12.0) -> void:
	var spec: Array = [SimConst.K_CAR, x, LANE, 1.0, 0.0, 0, 0, vmax, LANE, E]
	assert_gte(sim.spawn(PackedFloat64Array(spec)), 0)


## Steps `ticks` with cam as the bubble's centre; the least distance between the first two cars.
func _least_gap(sim: CitySimRef, cam: Vector2, ticks: int) -> float:
	var least: float = INF
	for i: int in ticks:
		sim.step(SimClock.TICK_DT, cam.x, cam.y, cam.x, cam.y)
		var s: PackedFloat64Array = sim.snapshot()
		var a: Vector2 = Vector2(s[4], s[5])
		least = minf(least, a.distance_to(Vector2(s[SimConst.SNAP_STRIDE + 4], s[19])))
	return least


## The car ahead stands at an obstacle; the one behind stops a car's length and a gap away.
func test_a_queue_keeps_its_gap() -> void:
	var sim: CitySimRef = _sim(1)
	sim.set_obstacles(PackedFloat64Array([CAM.x + 6.0, LANE, CAM.x + 10.0, LANE - 4.0]))
	_car(sim, CAM.x - 6.0)
	_car(sim, CAM.x - 26.0)
	assert_gt(_least_gap(sim, CAM, 400), 6.4)


## Past 80 m the old traffic drove through itself: the far tier keeps the gap too.
func test_far_cars_see_each_other() -> void:
	var far: Vector2 = CAM + Vector2(0.0, 110.0)
	var gaps: Array[float] = []
	for mode: int in 2:
		var sim: CitySimRef = _sim(mode)
		_car(sim, CAM.x - 14.0, 2.0)
		_car(sim, CAM.x - 28.0)
		gaps.append(_least_gap(sim, far, 300))
	assert_lt(gaps[0], 6.4, "before: the fast one drives through the slow one")
	assert_gt(gaps[1], 6.4)


func test_a_parked_car_is_passed_and_the_lane_taken_again() -> void:
	var sim: CitySimRef = _sim(1)
	sim.set_obstacles(PackedFloat64Array([CAM.x - 6.0, LANE]))
	_car(sim, CAM.x - 20.0)
	var least_y: float = LANE
	var past_y: float = INF
	for i: int in 900:
		sim.step(SimClock.TICK_DT, CAM.x, CAM.y, CAM.x, CAM.y)
		var s: PackedFloat64Array = sim.snapshot()
		least_y = minf(least_y, s[5])
		if s[4] > CAM.x + 18.0 and past_y == INF:
			past_y = s[5]
	assert_lt(least_y, LANE - 3.0, "pulled out")
	assert_almost_eq(past_y, LANE, 0.6, "back in its lane")


func test_ways_through_a_junction_that_cross() -> void:
	var cross: PackedInt32Array = PackedInt32Array(
		[E, E, N, N, E, E, S, S, E, N, W, W, E, S, S, S, E, N, W, S, E, W, N, E]
	)
	var apart: PackedInt32Array = PackedInt32Array(
		[E, E, W, W, E, S, W, W, E, S, N, N, E, S, W, N, E, E, E, N]
	)
	for k: int in range(0, cross.size(), 4):
		var w: PackedInt32Array = cross.slice(k, k + 4)
		assert_false(CitySimCarCross.apart(w[0], w[1], w[2], w[3]), "cross %s" % [w])
		assert_false(CitySimCarCross.apart(w[2], w[3], w[0], w[1]), "and the other way %s" % [w])
	for k: int in range(0, apart.size(), 4):
		var w: PackedInt32Array = apart.slice(k, k + 4)
		assert_true(CitySimCarCross.apart(w[0], w[1], w[2], w[3]), "apart %s" % [w])
	assert_false(CitySimCarCross.apart(E, S, W, S), "a right and a left turn into the same exit")


func test_no_car_appears_on_another_or_on_a_service_car() -> void:
	var sim: CitySimRef = _sim(1)
	_car(sim, CAM.x)
	var spots: CitySpawnSpots = CitySpawnSpots.new(sim)
	spots.outside = PackedFloat64Array([CAM.x - 30.0, LANE])
	spots.begin()
	assert_false(spots.take(Vector2(CAM.x + 6.0, LANE), E), "on the sim's car")
	assert_false(spots.take(Vector2(CAM.x - 28.0, LANE), E), "on Rivet's sedan")
	assert_true(spots.take(Vector2(CAM.x + 6.0, LANE - 4.0), W), "the other lane is free")
	assert_true(spots.take(Vector2(CAM.x + 12.0, LANE), E))
	assert_false(spots.take(Vector2(CAM.x + 15.0, LANE), E), "on the one just placed")


## The test's chunks end at x 512, the last junction is at 460: a street that ends.
func test_a_street_that_ends_gets_few_cars() -> void:
	var spots: CitySpawnSpots = CitySpawnSpots.new(_sim(1))
	spots.begin()
	assert_true(spots.take(Vector2(CAM.x + 6.0, LANE), E))
	assert_true(spots.take(Vector2(CAM.x - 9.0, LANE), E), "15 m apart in a through street")
	assert_true(spots.take(Vector2(490.0, LANE), E))
	assert_false(spots.take(Vector2(475.0, LANE), E), "15 m apart where the cars turn back")
	spots.outside = PackedFloat64Array([484.0, LANE])
	assert_false(spots.take(Vector2(470.0, LANE - 4.0), W), "none where a car is parked in a lane")
	assert_true(spots.take(Vector2(CAM.x + 24.0, LANE), E), "the through street is as before")


func test_a_car_turns_back_clear_of_what_stands_in_the_other_lane() -> void:
	var sim: CitySimRef = _sim(1)
	var parked: Vector2 = Vector2(478.0, LANE - 4.0)
	sim.set_obstacles(PackedFloat64Array([parked.x, parked.y]))
	_car(sim, 470.0)
	var least: float = INF
	var back: bool = false
	for i: int in 500:
		sim.step(SimClock.TICK_DT, 480.0, LANE, 480.0, LANE)
		var s: PackedFloat64Array = sim.snapshot()
		if s[6] < -0.9 and not back:
			back = true
			least = Vector2(s[4], s[5]).distance_to(parked)
	assert_true(back, "it turned back")
	assert_gt(least, 6.0, "and not onto the parked car")


func test_init_is_the_old_traffic() -> void:
	var sim: CitySimRef = _sim(1)
	sim.init(7)
	assert_false(sim._s.tidy)


func _person(sim: CitySimRef, at: Vector2, way: Vector2) -> int:
	var spec: Array = [SimConst.K_PED, at.x, at.y, way.x, way.y, 0, SimConst.F_CROSSING, 1.3]
	return sim.spawn(PackedFloat64Array(spec + [0.0, 0]))


## no-standoff: the jam at Turf A. Somebody who crossed the road walked on the spot against the side
## of a waiting car, and the car took him for somebody before its nose: neither ever moved again.
func test_a_man_at_a_cars_side_does_not_hold_it() -> void:
	var sim: CitySimRef = _sim(1)
	_car(sim, CAM.x)
	var man: int = _person(sim, Vector2(CAM.x + 0.1, LANE + 1.36), Vector2.UP)
	for i: int in 240:
		sim.step(SimClock.TICK_DT, CAM.x, CAM.y, CAM.x, CAM.y)
	assert_gt(sim._s.px[0], CAM.x + 15.0, "the car drove off")
	assert_ne(sim._s.mode[man], SimConst.M_DEAD, "past him, not over him")


## The car cannot move (an obstacle before it): he stops short of it and goes back to his kerb.
func test_a_man_held_by_a_standing_car_turns_back() -> void:
	var sim: CitySimRef = _sim(1)
	sim.set_obstacles(PackedFloat64Array([CAM.x + 6.0, LANE, CAM.x + 6.0, LANE - 4.0]))
	_car(sim, CAM.x)
	var man: int = _person(sim, Vector2(CAM.x, LANE + 3.0), Vector2.UP)
	var nearest: float = INF
	assert_almost_eq(CitySimPeopleYield.WAIT_S, 3.0, 2.0, "a few seconds, not a moment, not a jam")
	for i: int in 600:
		sim.step(SimClock.TICK_DT, CAM.x, CAM.y, CAM.x, CAM.y)
		nearest = minf(nearest, sim._s.py[man] - sim._s.py[0])
	assert_gt(nearest, 1.35, "never against its side")
	assert_gt(sim._s.py[man], LANE + 3.0, "back the way he came")


## Let in and then held before the junction, it lets the others go first after 3 s.
func test_a_car_held_outside_the_junction_gives_its_turn_back() -> void:
	var sim: CitySimRef = _sim(1)
	_car(sim, CAM.x)
	sim._s.ndir[0] = E
	sim._s.jx[0] = CAM.x + 10.0
	sim._s.jy[0] = ROAD_Y
	sim._s.res[0] = 5
	sim._s.sx[0] = 0.0
	sim.set_obstacles(PackedFloat64Array([CAM.x + 6.0, LANE, CAM.x + 6.0, LANE - 4.0]))
	var gave: int = -1
	for i: int in 240:
		sim.step(SimClock.TICK_DT, CAM.x, CAM.y, CAM.x, CAM.y)
		if gave < 0 and sim._s.res[0] == -1:
			gave = i
	assert_between(gave, 179, 183)


## A full exit for a moment, or another way at the same junction, does not send it to the back.
func test_the_wait_at_a_junction_is_kept() -> void:
	var sim: CitySimRef = _sim(1)
	var cross: CitySimCarCross = sim._cars._tidy.cross
	var j: Vector2 = Vector2(460.0, ROAD_Y)
	_car(sim, j.x - 14.0)
	var spec: Array = [SimConst.K_CAR, j.x - 2.0, j.y - 14.0, 0.0, 1.0, 0, 0, 12.0, j.x - 2.0, S]
	assert_eq(sim.spawn(PackedFloat64Array(spec)), 1)
	for i: int in 2:
		sim._s.ndir[i] = sim._s.dir[i]
		sim._s.t1[i] = sim._s.dir[i]
		sim._s.jx[i] = j.x
		sim._s.jy[i] = j.y
		sim._s.sx[i] = 0.0
	sim._s.t2[1] = 9.0
	sim._h.build(j.x, j.y)
	cross._r.begin(0)
	assert_true(cross.taken(0), "the other has waited longer")
	sim._s.sx[1] = 1.0
	assert_false(cross.taken(0), "but its exit is full: this one goes")
	assert_eq(sim._s.t2[1], 9.0)
