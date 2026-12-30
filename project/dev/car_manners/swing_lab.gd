extends Node
## n45 swing-back (dev, headless): one parked car, one car that goes round it, one that comes. The
## second appears --lab-from.. metres before the first as that one pulls out, over a grid of
## distances and speeds, in each mode of set_swing_back. On the GDScript twin: two cars are quick.
## Usage: node tools/dev/run.mjs swing_lab --lab-out=<abs .json> [--lab-modes=0,1] [--lab-step=3]
##   [--lab-trace=<mode>,<metres>,<speed>: the two cars every 6 ticks]

const KNOWN_FLAGS: PackedStringArray = ["--lab-out", "--lab-modes", "--lab-step", "--lab-trace"]
const ROAD_Y: float = 64.0 * 4 + 12.0
const PARKED: Vector2 = Vector2(296.0, ROAD_Y + 2.0)
const NEAR_M: int = 16  # it turned into the street after the first pulled out
const FAR_M: int = 60
const SPEEDS: Array[float] = [7.0, 12.0]
const TICKS: int = 1000

var _gen: CityGen
var _trace: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_gen = CityGen.from_tables(CitySystem.DISTRICT, CitySystem.TEXTURES)
	var rows: Array[Dictionary] = []
	if args.text("--lab-trace") != "":
		var one: PackedStringArray = args.text("--lab-trace").split(",")
		rows.append(_meet(int(one[0]), float(one[1]), float(one[2]), true))
		rows[0]["trace"] = _trace
	else:
		for mode: String in args.text("--lab-modes", "0,1").split(","):
			for far: int in range(NEAR_M, FAR_M, roundi(args.number("--lab-step", 3.0))):
				for speed: float in SPEEDS:
					rows.append(_meet(int(mode), far, speed, false))
	var f: FileAccess = FileAccess.open(args.text("--lab-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(rows, "", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _sim(mode: int) -> CitySimRef:
	var sim: CitySimRef = CitySimRef.new()
	sim.init(7)
	sim.set_radii(80.0, 160.0, 14.0)
	for cy: int in range(1, 4):
		for cx: int in range(1, 6):
			var c: CityChunk = _gen.gen_chunk(cx, cy)
			sim.stamp_chunk(cx, cy, c.tiles, c.cells)
	for tx: int in range(9, 100):  # one long block: nobody turns off
		sim._s.tiles[floori(ROAD_Y / 8.0) * SimConst.TW + tx] = SimConst.T_ROAD_H
	sim.set_traffic(1)
	sim.set_swing_back(mode)
	var xy: PackedFloat64Array = PackedFloat64Array()
	for dx: float in [-1.5, 0.0, 1.5]:
		xy += PackedFloat64Array([PARKED.x + dx, PARKED.y])
	sim.set_obstacles(xy)
	return sim


static func _car(sim: CitySimRef, x: float, way: float, speed: float) -> int:
	var y: float = ROAD_Y + 2.0 * way
	var spec: Array = [SimConst.K_CAR, x, y, way, 0.0, 0, 0, speed, y, 0 if way > 0.0 else 2]
	return sim.spawn(PackedFloat64Array(spec))


func _meet(mode: int, far: float, speed: float, trace: bool) -> Dictionary:
	var sim: CitySimRef = _sim(mode)
	var a: int = _car(sim, PARKED.x - 9.0, 1.0, 12.0)
	var b: int = -1
	var tally: PassTally = PassTally.new(PARKED)
	var done: Array[int] = [-1, -1]
	for tick: int in TICKS:
		sim.step(SimClock.TICK_DT, PARKED.x, PARKED.y, PARKED.x, PARKED.y)
		if b < 0 and tick > 10 and (sim._s.flags[a] & SimConst.F_PASSING) != 0:
			b = _car(sim, sim._s.px[a] + far, -1.0, speed)
		if tick % PassTally.EVERY == 0:
			tally.see(sim.snapshot(), tick)
		if trace and tick % 6 == 0 and b >= 0:
			_trace += PackedStringArray([_line(sim._s, tick, a) + "  |  " + _line(sim._s, tick, b)])
		if done[0] < 0 and sim._s.px[a] > PARKED.x + 30.0:
			done[0] = tick
		if b >= 0 and done[1] < 0 and sim._s.px[b] < PARKED.x - 6.0:
			done[1] = tick
		if done[0] >= 0 and done[1] >= 0:
			break
	var out: Dictionary = tally.to_dict()
	out.merge({"mode": mode, "far": far, "speed": speed, "a_tick": done[0], "b_tick": done[1]})
	return out


static func _line(s: CitySimState, tick: int, i: int) -> String:
	var at: Vector2 = Vector2(s.px[i], s.py[i]) - PARKED
	var turned: float = rad_to_deg(atan2(s.hy[i], s.hx[i]))
	return "t%d x %.1f y %.2f turn %.0f v %.1f" % [tick, at.x, at.y, turned, s.v[i]]
