extends GutTest
## n39 --squad-tactics, the city police as a unit (CityCordon): the roadblock follows the chase and
## the dispatched cars close both ends of Rivet's road. Map: CityRoadMap.paint_cross (an east-west
## road on y 320..327 crossing a north-south road on x 288..295).

const CAM: Vector2 = Vector2(320.0, 320.0)
const POINT: Vector2 = Vector2(262.5, 324.0)
const TUNE: PackedFloat64Array = [0.0, 3.0, 4.0, 6.0, 10.0, 3.0, 1.4, 2.0, 12.0, 4.0, 4.0, 6.0, 8.0]

var _tick: int = 0


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()
	CarsN39.override = ""


func _map() -> CitySimRef:
	var sim: CitySimRef = CitySimRef.new()
	CityRoadMap.paint_cross(sim)
	sim.set_police(TUNE)
	sim.set_heat(3, POINT.x, POINT.y)
	return sim


func _roadblock(follow: CityCordon) -> CityRoadblock:
	var rb: CityRoadblock = CityRoadblock.new()
	rb.cars = PackedInt32Array([0, 0, 0, 2])
	rb.delay_ticks = 30
	rb.ahead_m = Vector2(10.0, 90.0)
	rb.past_m = 6.0
	rb.follow = follow
	return rb


## Rivet walks `steps` ticks of `v` metres; returns his position.
func _walk(rb: CityRoadblock, sim: CitySimRef, from: Vector2, v: Vector2, steps: int) -> Vector2:
	var p: Vector2 = from
	for i: int in steps:
		p += v
		_tick += 1
		@warning_ignore("return_value_discarded")
		rb.step(sim, _tick, 3, p)
		sim.step(SimClock.TICK_DT, CAM.x, CAM.y, p.x, p.y)
	return p


func test_off_by_default_and_the_flags_turn_it_on() -> void:
	assert_null(CityCordon.shipped())
	LaunchArgs.parse(["--squad-tactics=on"])
	assert_not_null(CityCordon.shipped())
	LaunchArgs.parse(["--n39=on", "--squad-tactics=off"])
	assert_null(CityCordon.shipped())
	LaunchArgs.parse(["--n39=on"])
	assert_not_null(CityCordon.shipped())


func test_a_block_ahead_on_his_road_stands_and_one_behind_or_off_it_is_given_up() -> void:
	var c: CityCordon = CityCordon.new()
	var rivet: Vector2 = Vector2(200.0, 324.0)
	assert_false(c.gives_up(Vector2(302.0, 324.0), rivet, 0), "ahead on his road")
	assert_false(c.gives_up(Vector2(170.0, 324.0), rivet, 0), "behind but only 30 m off")
	assert_true(c.gives_up(Vector2(140.0, 324.0), rivet, 0), "60 m behind him")
	assert_true(c.gives_up(Vector2(260.0, 380.0), rivet, 0), "on another road")
	assert_false(c.gives_up(Vector2(140.0, 324.0), rivet, -1), "no heading yet")
	c.blocks = CityCordon.MAX_BLOCKS
	assert_false(c.gives_up(Vector2(140.0, 324.0), rivet, 0), "the episode's last block stays")


func test_next_to_the_hunting_cruisers_a_passed_block_opens_sooner_and_the_next_waits() -> void:
	var c: CityCordon = CityCordon.new()
	var rivet: Vector2 = Vector2(200.0, 324.0)
	var passed: Vector2 = Vector2(170.0, 324.0)  # 30 m behind him on his road
	CarsN39.override = "off"
	assert_false(c.gives_up(passed, rivet, 0), "alone, the block stands until he is 40 m past")
	assert_eq(CityCordon.reblock_ticks(), CityCordon.REBLOCK_TICKS)
	CarsN39.override = "on"
	assert_true(c.gives_up(passed, rivet, 0), "the road behind him opens for the cars on his trail")
	assert_eq(CityCordon.reblock_ticks(), CityCordon.CRUISER_REBLOCK_TICKS)
	assert_gt(CityCordon.CRUISER_REBLOCK_TICKS, CityCordon.REBLOCK_TICKS)


func test_without_the_cordon_one_block_is_all_the_episode_gets() -> void:
	var sim: CitySimRef = _map()
	var rb: CityRoadblock = _roadblock(null)
	_tick = 0
	var p: Vector2 = _walk(rb, sim, Vector2(250.0, 322.0), Vector2(0.2, 0.0), 120)
	assert_eq(rb.placed, 2)
	var first: Vector2 = rb.at
	p = _walk(rb, sim, Vector2(291.0, 318.0), Vector2(0.0, -0.2), 300)
	p = _walk(rb, sim, p, Vector2(0.0, 0.2), 150)
	assert_eq(rb.at, first, "the n18 block never moves")
	assert_eq(CityRoadMap.count(sim, SimConst.K_PCAR), 2)


func test_the_roadblock_follows_a_rivet_who_turned_off_and_came_back_another_way() -> void:
	var sim: CitySimRef = _map()
	var cordon: CityCordon = CityCordon.new()
	var rb: CityRoadblock = _roadblock(cordon)
	_tick = 0
	var p: Vector2 = _walk(rb, sim, Vector2(250.0, 322.0), Vector2(0.2, 0.0), 120)
	assert_eq(rb.placed, 2, "the first block, east of the junction")
	assert_eq(cordon.blocks, 1)
	var first: Vector2 = rb.at
	p = _walk(rb, sim, Vector2(291.0, 318.0), Vector2(0.0, -0.2), 300)  # north up the side road
	assert_eq(rb.placed, 0, "60 m up the side road the east block is behind him: given up")
	p = _walk(rb, sim, p, Vector2(0.0, 0.2), 20)  # he turns back south toward the junction
	assert_eq(rb.placed, 0, "not before the unit's 8 s between blocks")
	p = _walk(rb, sim, Vector2(291.0, 250.0), Vector2(0.0, 0.1), CityCordon.REBLOCK_TICKS)
	assert_eq(rb.placed, 2, "a second block, on the road he runs now")
	assert_eq(cordon.blocks, 2)
	assert_ne(rb.at, first)
	assert_gt(rb.at.y, 327.0, "past the junction on the north-south road")
	assert_almost_eq(rb.at.x, 292.0, 0.01, "on its centre line")


func test_a_man_on_the_sidewalk_gets_a_block_on_the_road_beside_him() -> void:
	var sidewalk: Vector2 = Vector2(250.0, 332.0)  # 4 m south of the road's edge (y 327)
	var sim: CitySimRef = _map()
	var old: CityRoadblock = _roadblock(null)
	_tick = 0
	@warning_ignore("return_value_discarded")
	_walk(old, sim, sidewalk, Vector2(0.1, 0.0), 200)
	assert_eq(old.placed, 0, "n18: no junction on the line through his feet, no block")
	var sim2: CitySimRef = _map()
	var rb: CityRoadblock = _roadblock(CityCordon.new())
	_tick = 0
	@warning_ignore("return_value_discarded")
	_walk(rb, sim2, sidewalk, Vector2(0.1, 0.0), 200)
	assert_eq(rb.placed, 2, "the unit blocks the road he runs along")
	assert_almost_eq(rb.at.y, 324.0, 0.01, "on its centre line")


func test_the_block_is_manned_on_both_sidewalks() -> void:
	var sim: CitySimRef = _map()
	var rb: CityRoadblock = _roadblock(CityCordon.new())
	_tick = 0
	assert_eq(CityRoadMap.count(sim, SimConst.K_COP), 0)
	@warning_ignore("return_value_discarded")
	_walk(rb, sim, Vector2(250.0, 322.0), Vector2(0.2, 0.0), 120)
	assert_eq(rb.placed, 2)
	assert_eq(CityRoadMap.count(sim, SimConst.K_COP), 2, "one foot cop on each sidewalk")


func test_heat_0_ends_the_episode() -> void:
	var c: CityCordon = CityCordon.new()
	c.note(3, 0, true)
	c.blocks = 3
	c.note(0, 0, false)
	assert_eq(c.blocks, 0)
	assert_eq(c.heading, -1)


func test_the_heading_is_the_one_a_cop_last_saw() -> void:
	var c: CityCordon = CityCordon.new()
	c.note(2, 0, true)
	c.note(2, 1, false)
	assert_eq(c.heading, 0, "unseen, he may have turned: the unit works from what it saw")


func test_cars_come_in_ahead_then_behind() -> void:
	var c: CityCordon = CityCordon.new()
	assert_almost_eq(c.bearing(0, 0.25), 0.25 * TAU, 0.0001, "no heading: any bearing")
	c.note(2, 0, true)
	for u: float in [0.0, 0.5, 1.0]:
		assert_lte(absf(angle_difference(0.0, c.bearing(0, u))), CityCordon.SPREAD_RAD + 0.001)
		assert_lte(absf(angle_difference(PI, c.bearing(1, u))), CityCordon.SPREAD_RAD + 0.001)
		assert_lte(absf(angle_difference(0.0, c.bearing(2, u))), CityCordon.SPREAD_RAD + 0.001)


func test_the_dispatcher_closes_both_ends_of_the_road() -> void:
	var sim: CitySimRef = _map()
	var d: CityDispatch = CityDispatch.new(RngRegistry.new(3).stream(CityDispatch.STREAM))
	d.cars = PackedInt32Array([0, 0, 2, 2])
	d.delay_ticks = 0
	d.ring_m = Vector2(40.0, 60.0)
	d.cordon = CityCordon.new()
	d.cordon.note(2, 0, true)
	var east: int = 0
	var west: int = 0
	var seen: Vector2 = Vector2(320.0, 324.0)  # mid-chunk: the painted road runs 60 m either way
	for t: int in 400:
		if d.step(sim, t, 2, seen, CAM) > 0:
			var at: Vector2 = _newest_car(sim)
			east += int(at.x > seen.x + 30.0)
			west += int(at.x < seen.x - 30.0)
	assert_eq(d.sent, 2)
	assert_eq(east, 1, "the first car ahead of his heading (east)")
	assert_eq(west, 1, "the second behind him")


func _newest_car(sim: CitySimBackend) -> Vector2:
	var at: Vector2 = Vector2.INF
	var snap: PackedFloat64Array = sim.snapshot()
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] < SimConst.SNAP_PROJ_BASE and int(snap[r + 1]) == SimConst.K_PCAR:
			at = Vector2(snap[r + 4], snap[r + 5])
	return at
