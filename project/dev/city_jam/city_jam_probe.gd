extends Node
## n45 city-jam (dev, headless): scenario_vehicle_yield's street over many seeds. A sedan is parked
## in a lane, three cars come up behind it. A jam: for STILL_S nothing on wheels within NEAR_M of it
## moves although one of them stands behind it.
##   node tools/dev/run.mjs city_jam_probe --jam-out=<abs .json> [--jam-seeds=53,60-70]
##     [--jam-arms=off,on] [--jam-seconds=60] [--jam-ref] [--jam-dump=<second>]
## --jam-ref runs the GDScript twin; with --jam-dump it writes who stands where at that second.

const KNOWN_FLAGS: PackedStringArray = [
	"--jam-out", "--jam-seeds", "--jam-arms", "--jam-seconds", "--jam-ref", "--jam-dump"
]
const SWITCH: String = "--city-spell-n45"
const UnseenGauge = preload("res://dev/unseen_blow/unseen_gauge.gd")
const PARK_AHEAD_M: float = 32.0
const REST_M: float = 9.0
const NEAR_M: float = 34.0
const STILL_MPS: float = 0.3
const STRAIGHT_TILES: int = 10

var _args: ArenaArgs = null


func _ready() -> void:
	_args = ArenaArgs.parse()
	_run.call_deferred()


func _run() -> void:
	var given: PackedStringArray = OS.get_cmdline_user_args()
	var rows: Array[Dictionary] = []
	var ok: bool = false
	for s: int in UnseenGauge.seeds(_args.text("--jam-seeds", "53")):
		for arm: String in _args.text("--jam-arms", "on").split(","):
			LaunchArgs.parse(given + PackedStringArray([SWITCH + "=" + arm]))
			var row: Dictionary = _street(s)
			row.merge({"seed": s, "arm": arm})
			rows.append(row)
			var f: FileAccess = FileAccess.open(_args.text("--jam-out"), FileAccess.WRITE)
			ok = f != null and f.store_string(JSON.stringify(rows, "", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _street(s: int) -> Dictionary:
	var world: World = World.new()
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	world.start(bus, data, s)
	var city: CitySystem = CitySystem.new(not _args.has("--jam-ref"))
	world.add_system(city)
	city.spawner.targets = CityTargets.street(30, 40, 0)
	var svc: VehicleService = VehicleService.new()
	world.add_system(svc)
	var vw: CityVehicleWorld = CityVehicleWorld.new(city)
	svc.world = vw
	city.residency.update(city.focus)
	var lane: Vector2 = _east_lane(city)
	vw.set_focus(lane + Vector2(0.0, -REST_M), false)
	var car: VehicleBody = svc.spawn_parked(
		&"sedan", lane + Vector2(PARK_AHEAD_M, 0), Vector2.RIGHT
	)
	var out: Dictionary = _watch(world, city, car, _lane_cars(city, car.pos))
	world.free()
	bus.free()
	data.free()
	return out


func _watch(world: World, city: CitySystem, car: VehicleBody, slots: Array[int]) -> Dictionary:
	var still: int = 0
	var worst: Vector2i = Vector2i.ZERO  # ticks, the tick it ended
	var queued: int = 0
	var passed: Dictionary[int, float] = {}
	var dump: Array[Dictionary] = []
	var at: Vector2 = car.pos
	var ticks: int = roundi(_args.number("--jam-seconds", 60.0) * SimClock.TICK_RATE)
	var when: int = roundi(_args.number("--jam-dump", -1.0) * SimClock.TICK_RATE)
	for t: int in ticks:
		world.loop().step()
		var now: Vector2i = _look(city.sim.snapshot(), at, slots, passed, t)
		queued += now.x
		still = still + 1 if now.x > 0 and now.y == 0 else 0
		if still > worst.x:
			worst = Vector2i(still, t)
		if when >= 0 and t >= when and (t - when) % (4 * SimClock.TICK_RATE) == 0:
			dump.append({"s": float(t) / SimClock.TICK_RATE, "who": _who(city, at)})
	return {
		"passed": passed.values(),
		"still_s": snappedf(float(worst.x) / SimClock.TICK_RATE, 0.1),
		"still_at_s": snappedf(float(worst.y) / SimClock.TICK_RATE, 0.1),
		"still_at_end": still > 0 and still == worst.x,
		"queued_s": snappedf(float(queued) / SimClock.TICK_RATE, 0.1),
		"killed": city.sim.get_counters()[SimConst.CN_KILLED],
		"hash": world.loop().state_hash(),
		"dump": dump,
	}


## Of `slots` how many stand behind the parked car, and how many cars near it move; who is past it
## for the first time goes into `passed` with the second.
static func _look(
	near: PackedFloat64Array, at: Vector2, slots: Array[int], passed: Dictionary[int, float], t: int
) -> Vector2i:
	var out: Vector2i = Vector2i.ZERO
	for r: int in range(0, near.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if near[r] >= SimConst.SNAP_PROJ_BASE:
			break
		if int(near[r + 1]) not in [SimConst.K_CAR, SimConst.K_PCAR]:
			continue
		var off: Vector2 = Vector2(near[r + 4], near[r + 5]) - at
		var slot: int = int(near[r])
		if slots.has(slot) and off.x > 8.0 and not passed.has(slot):
			passed[slot] = snappedf(float(t) / SimClock.TICK_RATE, 0.1)
		if absf(off.x) > NEAR_M or absf(off.y) > 6.0:
			continue
		out.y += int(near[r + 8] > STILL_MPS)
		out.x += int(slots.has(slot) and off.x < 0.0 and near[r + 8] <= STILL_MPS)
	return out


## Everybody near the parked car, with what only the GDScript twin shows.
func _who(city: CitySystem, at: Vector2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var ref: CitySimRef = city.sim as CitySimRef
	if ref == null:
		return out
	var s: CitySimState = ref._s
	for i: int in s.alive.size():
		var off: Vector2 = Vector2(s.px[i], s.py[i]) - at
		if s.alive[i] == 0 or absf(off.x) > 60.0 or absf(off.y) > 30.0:
			continue
		(
			out
			. append(
				{
					"i": i,
					"kind": s.kind[i],
					"mode": s.mode[i],
					"flags": s.flags[i],
					"x": snappedf(off.x, 0.01),
					"y": snappedf(off.y, 0.01),
					"h": [snappedf(s.hx[i], 0.01), snappedf(s.hy[i], 0.01)],
					"v": snappedf(s.v[i], 0.01),
					"stuck": snappedf(s.stuck[i], 0.1),
					"dir": [s.dir[i], s.ndir[i], s.res[i]],
					"lane": snappedf(s.lane[i] - at.y, 0.01),
					"nlane": snappedf(s.nlane[i], 0.1),
					"junction": [snappedf(s.jx[i] - at.x, 0.1), snappedf(s.jy[i] - at.y, 0.1)],
					"t": [snappedf(s.t1[i], 0.1), snappedf(s.t2[i], 0.1), snappedf(s.sx[i], 0.1)],
				}
			)
		)
	return out


## Three cars of the city in the parked car's lane, 13, 20 and 27 m behind it.
static func _lane_cars(city: CitySystem, parked: Vector2) -> Array[int]:
	var slots: Array[int] = []
	for back: float in [13.0, 20.0, 27.0]:
		var p: Vector2 = parked - Vector2(back, 0.0)
		var spec: Array = [SimConst.K_CAR, p.x, p.y, 1.0, 0.0, 0, 0, 12.0, p.y, 0]
		slots.append(city.sim.spawn(PackedFloat64Array(spec)))
	return slots


## The scenario's street: the first straight road going east from the city's start.
static func _east_lane(city: CitySystem) -> Vector2:
	var s: Vector2 = city.focus
	for dy: int in range(0, 24):
		for sgn: int in [1, -1]:
			var y: float = floorf(s.y / 8.0) * 8.0 + 4.0 + dy * sgn * 8.0
			for dx: int in range(-12, 12):
				var x: float = floorf(s.x / 8.0) * 8.0 + 4.0 + dx * 8.0
				if _straight(city, x, y):
					return Vector2(x, y + CitySimState.LANE_OFF[0])
	return s


static func _straight(city: CitySystem, x: float, y: float) -> bool:
	for k: int in STRAIGHT_TILES:
		if city.sim.tile_at(x + k * 8.0, y) != SimConst.T_ROAD_H:
			return false
	return true
