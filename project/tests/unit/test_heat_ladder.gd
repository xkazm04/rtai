extends GutTest
## wk 02 CL-15/CL-16: crime points set the city level, each level drains on its own clock, and
## inside the search zone the drain runs at inside_k. Map: CityWallMap (wall x 300..302).

const COP: Vector2 = Vector2(296.5, 290.5)

var _bus: EventBus
var _city: CitySystem
var _heat: CityHeat


func before_each() -> void:
	HeatLadder.mode = &"on"
	HeatZone.mode = &"on"
	_bus = autofree(EventBus.new())
	_city = CitySystem.new(false)
	_city.sim = CityWallMap.walled(true)
	assert_gte(CityWallMap.spawn_cop(_city.sim, COP), 0)
	_city.sim.step(SimClock.TICK_DT, COP.x, COP.y, COP.x, COP.y)
	_heat = CityHeat.new(_city)
	_heat.setup(WorldContext.new(_bus, null, null, RngRegistry.new(1)))
	_heat.patrol.want = 0


func after_each() -> void:
	HeatLadder.mode = &""
	HeatZone.mode = &""


func _step(n: int = 1) -> void:
	for i: int in n:
		_heat.step(i, TickInput.new())


func test_points_per_witnessed_crime_set_exact_levels_and_the_act_cap() -> void:
	_city.target = COP + Vector2(0, 4)
	_bus.pedestrian_struck.emit(3, false)
	_step()
	assert_eq([_heat.ladder.points, _heat.meter.level], [3, 1], "a run-over: 3 points, heat 1")
	for i: int in 2:
		_bus.pedestrian_struck.emit(3, true)
		_step()
	assert_eq([_heat.ladder.points, _heat.meter.level], [23, 2], "two kills: 23 points, heat 2")
	_bus.vehicle_hijacked.emit(&"car")
	_heat.witness_violence()
	_step()
	assert_eq([_heat.ladder.points, _heat.meter.level], [30, 2])
	for i: int in 3:
		_bus.pedestrian_struck.emit(3, true)
		_step()
	assert_eq(_heat.meter.level, 3)
	for i: int in 5:
		_bus.pedestrian_struck.emit(3, true)
		_step()
	assert_eq(_heat.meter.level, 3, "capped at max_level")


func test_an_unseen_crime_adds_nothing() -> void:
	_city.target = Vector2(304.5, 290.5)
	_bus.pedestrian_struck.emit(3, true)
	_step()
	assert_eq([_heat.ladder.points, _heat.meter.level], [0, 0])


func test_each_level_drains_on_its_own_clock_and_points_fall_to_its_threshold() -> void:
	HeatZone.mode = &"off"
	_heat.search = null
	_city.target = Vector2(304.5, 290.5)  # unseen
	_heat.meter.set_level(3)
	_heat.ladder.points = 60
	var ticks: Array[int] = []
	for lv: int in [3, 2, 1]:
		var n: int = 0
		while _heat.meter.level == lv:
			_step()
			n += 1
		ticks.append(n)
		assert_eq(_heat.ladder.points, _heat.ladder.level_at[lv - 2] if lv > 1 else 0)
	assert_eq(ticks, [1200, 900, 600], "20 s, 15 s, 10 s at 60 Hz")
	assert_almost_eq(_heat.ladder.seconds_to_cool(3), 45.0, 0.001)


func test_inside_the_zone_the_drain_runs_at_a_quarter() -> void:
	_city.target = COP + Vector2(0, 4)
	for i: int in 2:
		_bus.pedestrian_struck.emit(3, true)
		_step()
	assert_eq(_heat.meter.level, 2)
	var zone: Dictionary = _heat.zone()
	var radius: float = zone["radius_m"]
	var centre: Vector2 = zone["centre"]
	assert_eq(radius, 70.0)
	assert_eq(centre, COP + Vector2(0, 4))
	_city.target = Vector2(304.5, 290.5)  # behind the wall, 8 m away: unseen, inside
	_step(900)
	assert_eq(_heat.meter.level, 2, "15 s inside: a quarter of the way")
	_step(2700)
	assert_eq(_heat.meter.level, 1, "60 s inside drains the level")


func test_off_keeps_n18s_rule() -> void:
	HeatLadder.mode = &"off"
	var heat: CityHeat = CityHeat.new(_city)
	var bus: EventBus = autofree(EventBus.new())
	heat.setup(WorldContext.new(bus, null, null, RngRegistry.new(1)))
	assert_null(heat.ladder)
	assert_null(heat.search)
	assert_eq(heat.zone(), {})


func test_unknown_crimes_add_nothing_a_drain_marks_dropped_and_radius_clamps() -> void:
	var meter: HeatMeter = _heat.meter
	_heat.ladder.report(meter, &"no_such_crime")
	assert_eq([_heat.ladder.points, meter.level], [0, 0])
	meter.set_level(1)
	var ticks: int = 0
	while meter.level == 1:
		_heat.ladder.step(meter, false, false)
		ticks += 1
	assert_true(meter.dropped, "the drain tick marks the heat-dropping cue")
	assert_eq(ticks, 600)
	_heat.ladder.step(meter, false, false)
	assert_false(meter.dropped)
	assert_eq(_heat.ladder.radius(9), 110.0)
	assert_eq(_heat.ladder.radius(-1), 0.0)
