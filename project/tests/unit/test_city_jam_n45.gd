extends GutTest
## n45 city jam (--city-spell-n45): two queues nose to nose beside a parked car do not shut each
## other's junction for ever, on the GDScript reference (tests/parity holds the native twin).

const ROAD_Y: float = 64.0 * 4 + 12.0
const J: Vector2 = Vector2(460.0, ROAD_Y)
const E: int = 0
const S: int = 1
const W: int = 2
const N: int = 3
const LANE_Y: float = ROAD_Y + 2.0

var _gen: CityGen


func before_all() -> void:
	_gen = CityGen.from_tables(CitySystem.DISTRICT, CitySystem.TEXTURES)


func _sim(mode: int) -> CitySimRef:
	var sim: CitySimRef = CitySimRef.new()
	sim.init(7)
	sim.set_radii(80.0, 160.0, 14.0)
	for cy: int in range(1, 4):
		for cx: int in range(2, 5):
			var c: CityChunk = _gen.gen_chunk(cx, cy)
			sim.stamp_chunk(cx, cy, c.tiles, c.cells)
	sim.set_traffic(1)
	sim.set_city_spell(mode)
	return sim


## A car that stands `out` metres past the centre (less than 0: before it), came in from `from`,
## goes to `to`; `let_in`: it holds a turn.
func _car(sim: CitySimRef, out: float, from: int, to: int, let_in: bool) -> int:
	var d: int = to if out > 0.0 else from
	var way: Vector2 = Vector2(CitySimState.DX[d], CitySimState.DY[d])
	var lane: float = (J.y if way.y == 0.0 else J.x) + CitySimState.LANE_OFF[d]
	var at: Vector2 = J + way * out
	at = Vector2(at.x, lane) if way.y == 0.0 else Vector2(lane, at.y)
	var spec: Array = [SimConst.K_CAR, at.x, at.y, way.x, way.y, 0, 0, 12.0, lane, d]
	var i: int = sim.spawn(PackedFloat64Array(spec))
	var s: CitySimState = sim._s
	s.v[i] = 0.0
	s.ndir[i] = to
	s.t1[i] = from
	s.jx[i] = J.x
	s.jy[i] = J.y
	s.nlane[i] = (J.y if to % 2 == 0 else J.x) + CitySimState.LANE_OFF[to]
	s.sx[i] = 0.0
	s.res[i] = sim._cars._tidy.cross.tile_of(i) if let_in else -1
	return i


## Whether car i is kept out by the others as they stand.
func _kept_out(sim: CitySimRef, i: int) -> bool:
	sim._h.build(J.x, J.y)
	var cross: CitySimCarCross = sim._cars._tidy.cross
	cross._r.begin(i)
	return cross.taken(i)


func test_one_half_out_keeps_only_where_it_stands() -> void:
	for mode: int in 2:
		var sim: CitySimRef = _sim(mode)
		assert_gte(_car(sim, 2.25, S, E, true), 0)
		var west: int = _car(sim, -14.0, W, W, false)
		assert_eq(_kept_out(sim, west), mode == 0, "it is out of the way of who goes west")
		assert_true(_kept_out(sim, _car(sim, -14.0, N, E, false)), "but not of its own quarter")


## The heart of the jam: on its way to the left behind one that stands, it kept the junction.
func test_behind_one_that_stands_it_gives_its_turn_back() -> void:
	for mode: int in 2:
		var sim: CitySimRef = _sim(mode)
		sim.set_obstacles(PackedFloat64Array([J.x + 9.0, LANE_Y, J.x + 9.0, LANE_Y - 4.0]))
		var ahead: int = _car(sim, 2.25, E, E, true)
		var left: int = _car(sim, -4.75, E, N, true)
		var held: int = 0
		for tick: int in 600:
			sim.step(SimClock.TICK_DT, J.x, J.y, J.x, J.y)
			held += int(sim._s.res[left] >= 0)
		assert_lt(sim._s.px[ahead], J.x + 5.0, "the one ahead cannot leave")
		if mode == 0:
			assert_eq(held, 600, "before: for ever")
		else:
			assert_between(held, 170, 200, "after 3 s, and it does not take it again")


func test_a_way_shut_by_one_that_stands_counts_as_a_full_exit() -> void:
	for mode: int in 2:
		var sim: CitySimRef = _sim(mode)
		assert_gte(_car(sim, 2.25, E, E, true), 0)
		assert_gte(_car(sim, -4.75, E, S, false), 0)
		var left: int = _car(sim, -14.0, W, S, false)
		var straight: int = _car(sim, -21.0, W, W, false)
		sim._h.build(J.x, J.y)
		var cross: CitySimCarCross = sim._cars._tidy.cross
		cross._r.begin(left)
		assert_eq(cross._jam.shut(left, cross._r), mode == 1, "its way is stood on")
		cross._r.begin(straight)
		assert_false(cross._jam.shut(straight, cross._r), "straight on nobody stands")


## Who stands in the junction goes before those who wait outside, however long they waited.
func test_who_stands_in_it_goes_first() -> void:
	var sim: CitySimRef = _sim(1)
	var inside: int = _car(sim, -4.75, E, N, false)
	var waits: int = _car(sim, -14.0, W, W, false)
	sim._s.t2[waits] = 30.0
	assert_false(_kept_out(sim, inside))
	sim._s.t2[waits] = 0.0
	assert_false(_kept_out(sim, waits), "and shuts only the quarter it stands on")
	assert_true(_kept_out(sim, _car(sim, -14.0, W, S, false)), "which this one needs")
