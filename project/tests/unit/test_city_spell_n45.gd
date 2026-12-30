extends GutTest
## n45 (--city-spell-n45): people who meet on the pavement go by each other, turn to where it
## goes on and look before the road, on the GDScript reference (tests/parity holds the native twin).

const AT: Vector2 = Vector2(400.0, 400.0)
const WALK_V: float = 1.4


func after_each() -> void:
	LaunchArgs.parse([])


## A pavement 6 m wide (y 397 to 403) with a road north of it, all of it empty.
func _sim(mode: int) -> CitySimRef:
	var sim: CitySimRef = CitySimRef.new()
	sim.init(7)
	sim.set_radii(80.0, 160.0, 14.0)
	sim.set_traffic(1)
	sim.set_city_spell(mode)
	for y: int in range(340, 460):
		for x: int in range(340, 460):
			var code: int = SimConst.C_WALK if y >= 397 and y < 403 else SimConst.C_BUILD
			_cell(sim, x, y, SimConst.C_LANE if y < 397 else code)
	return sim


func _cell(sim: CitySimRef, x: int, y: int, code: int) -> void:
	sim._s.cells[y * SimConst.W + x] = code


func _man(sim: CitySimRef, at: Vector2, way: Vector2, v: float = WALK_V) -> int:
	return sim.spawn(
		PackedFloat64Array([SimConst.K_PED, at.x, at.y, way.x, way.y, 0, 0, v, 0.0, 0])
	)


func _run(sim: CitySimRef, ticks: int) -> void:
	for tick: int in ticks:
		sim.step(SimClock.TICK_DT, AT.x, AT.y, AT.x, AT.y + 40.0)


## Two on one line, 6 m apart: how far each got on (m) in 5 s.
func _meet(mode: int) -> Vector2:
	var sim: CitySimRef = _sim(mode)
	var a: int = _man(sim, AT + Vector2(-3.0, 0.5), Vector2.RIGHT)
	var b: int = _man(sim, AT + Vector2(3.0, 0.5), Vector2.LEFT)
	_run(sim, 300)
	return Vector2(sim._s.px[a] - (AT.x - 3.0), AT.x + 3.0 - sim._s.px[b])


func test_two_who_meet_go_by_each_other() -> void:
	var off: Vector2 = _meet(0)
	assert_lt(off.x, 3.5, "before: they walk on the spot against each other")
	var on: Vector2 = _meet(1)
	assert_gt(on.x, 6.5, "the first goes on at his pace")
	assert_gt(on.y, 6.5, "and so does the second")


func test_he_goes_round_one_who_stands() -> void:
	var sim: CitySimRef = _sim(1)
	var a: int = _man(sim, AT + Vector2(-3.0, 0.5), Vector2.RIGHT)
	var b: int = _man(sim, AT + Vector2(0.0, 0.5), Vector2.LEFT, 0.0)
	_run(sim, 300)
	assert_gt(sim._s.px[a], AT.x + 3.0)
	assert_almost_eq(sim._s.px[b], AT.x, 0.2, "nobody pushed him along")


func test_who_steps_aside_stays_on_the_pavement() -> void:
	var sim: CitySimRef = _sim(1)
	var a: int = _man(sim, AT + Vector2(-3.0, -2.5), Vector2.LEFT)
	var b: int = _man(sim, AT + Vector2(-9.0, -2.5), Vector2.RIGHT)
	for tick: int in 300:
		_run(sim, 1)
		var least: float = minf(sim._s.py[a], sim._s.py[b])
		if least < 397.0:
			break
	assert_gte(minf(sim._s.py[a], sim._s.py[b]), 397.0, "never into the road")
	assert_gt(sim._s.px[b], AT.x - 5.0, "they went by each other")


func test_he_turns_to_where_the_pavement_goes_on() -> void:
	var sim: CitySimRef = _sim(1)
	var look: CitySimPeopleLook = CitySimPeopleLook.new(sim._s, CitySimHash.new(sim._s))
	var at: Vector2 = AT + Vector2(0.5, 1.5)  # 1 m of it to the south, 4 to the north
	var to: Array[float] = look.turn(at.x, at.y, 1.0, 0.0, [0.0, 1.0, 0.0, -1.0])
	assert_eq(to, [0.0, -1.0, 0.0, 1.0] as Array[float])
	to = look.turn(at.x, at.y, 1.0, 0.0, [0.0, -1.0, 0.0, 1.0])
	assert_eq(to, [0.0, -1.0, 0.0, 1.0] as Array[float], "the longer one is first already")


## He is on the road, `off` metres beside the line of a car that comes at 10 m/s: true when it ran
## him down.
func _crosses(mode: int, off: float) -> bool:
	var sim: CitySimRef = _sim(mode)
	for tx: int in range(42, 58):
		for ty: int in [48, 49]:
			sim._s.tiles[ty * SimConst.TW + tx] = SimConst.T_ROAD_H
	var man: int = _man(sim, Vector2(400.5, 392.0 + off), Vector2.UP)
	sim._s.flags[man] = SimConst.F_CROSSING
	var spec: Array = [SimConst.K_CAR, 388.0, 392.0, 1.0, 0.0, 0, 0, 10.0, 392.0, 0]
	var car: int = sim.spawn(PackedFloat64Array(spec))
	sim._s.v[car] = 10.0
	_run(sim, 150)
	return sim._s.mode[man] == SimConst.M_DEAD


func test_he_does_not_step_before_a_car() -> void:
	var hit: Vector2i = Vector2i.ZERO
	for k: int in 20:
		hit.x += 1 if _crosses(0, 1.6 + k * 0.1) else 0
		hit.y += 1 if _crosses(1, 1.6 + k * 0.1) else 0
	assert_gt(hit.x, 0, "before: some of twenty walk into it")
	assert_eq(hit.y, 0)


func test_the_switch_reaches_the_sim_and_is_off() -> void:
	var sim: CitySimRef = CitySimRef.new()
	sim.init(1)
	assert_false(sim._s.city_spell)
	assert_false(LaunchArgs.on("--city-spell-n45"))
	sim.set_city_spell(1)
	assert_true(sim._s.city_spell)
	sim.init(1)
	assert_false(sim._s.city_spell, "init is the street before")
