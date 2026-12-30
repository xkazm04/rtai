extends Node
## n45 traffic: do the city's cars stand inside each other? (dev, headless, no wall clock: the same
## seed twice gives the same file.) The real free-roam World at a place (DriveStart, Rivet on foot
## beside his parked sedan, nobody steering) for --probe-seconds a seed, every car within 80 m
## read off positions by TrafficOverlapTally: all of them (`near`) and those round Rivet a player
## sees (`seen`). Flow beside it: mean speed, junctions entered, cars that vanished standing.
## `gone_seen`: cars that vanished in his view, standing or not. `in_his_car`: who stood 0.3 m or
## more inside a car that somebody left on the street, and for how long (s).
## Usage: node tools/dev/run.mjs traffic_overlap_probe --probe-out=<abs .json>
##   [--probe-place=toner_room] [--probe-seeds=1,2,3,4,5] [--probe-seconds=60] [--probe-sedan=off]
##   [--traffic-n45=on] [--probe-waits=on: TrafficWaitTally, on the GDScript twin]
##   [--probe-watch=<x,y>: with it, the cars at that junction, one line a second]

const KNOWN_FLAGS: PackedStringArray = [
	"--probe-out",
	"--probe-place",
	"--probe-seeds",
	"--probe-seconds",
	"--probe-sedan",
	"--probe-waits",
	"--probe-watch",
]
const WORLD: String = "res://boot/main.tscn"
const SCHEMA: String = "gtai.traffic-overlap/1"
const SEEN: Vector2 = Vector2(22.0, 13.0)
## Drawn half sizes (m) by the sim's car art id, from city_textures.json size_m; 9 the bike.
const HALF: Array[Vector2] = [
	Vector2(2.45, 1.075),
	Vector2(2.35, 1.05),
	Vector2(2.45, 1.075),
	Vector2(2.55, 1.075),
	Vector2(2.9, 1.35),
	Vector2(2.85, 1.2),
	Vector2(2.9, 1.35),
	Vector2(2.45, 1.075),
	Vector2(2.8, 1.125),
	Vector2(1.0, 0.375),
]
const STILL_GONE_S: float = 7.5

var _args: ArenaArgs = null
var _city: CitySystem = null
var _kerb: Array[PackedFloat64Array] = []
var _near: TrafficOverlapTally = null
var _seen: TrafficOverlapTally = null
var _waits: TrafficWaitTally = null
var _still: Dictionary[int, int] = {}
var _inter: Dictionary[int, bool] = {}
var _was_at: Dictionary[int, Vector2] = {}
var _flow: Dictionary[String, float] = {}
var _in_car: Dictionary[int, bool] = {}


func _ready() -> void:
	_args = ArenaArgs.parse()
	CitySimNative.reference = _args.text("--probe-waits", "off") == "on"
	_run.call_deferred()


func _run() -> void:
	var out: Dictionary = {"schema": SCHEMA, "place": _args.text("--probe-place", "toner_room")}
	out["seconds"] = _args.number("--probe-seconds", 60.0)
	out["on"] = LaunchArgs.on("--traffic-n45")
	var runs: Array[Dictionary] = []
	for s: String in _args.text("--probe-seeds", "1,2,3,4,5").split(","):
		runs.append(_one(int(s)))
	out["runs"] = runs
	var f: FileAccess = FileAccess.open(_args.text("--probe-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _one(seed_value: int) -> Dictionary:
	DriveStart.place_override = _args.text("--probe-place", "toner_room")
	var world: World = World.new()
	world.set_process(false)
	world.start(Events, Data, seed_value)
	add_child(world)
	world._register_features(false)
	for sys: WorldSystem in world.loop()._systems:
		if sys is CitySystem:
			_city = sys
	if _args.text("--probe-sedan", "on") == "off":
		world.vehicles.cars.clear()
	_near = TrafficOverlapTally.new()
	_seen = TrafficOverlapTally.new()
	_waits = _wait_tally()
	_still.clear()
	_inter.clear()
	_kerb.clear()
	_flow = {"car_s": 0.0, "metres": 0.0, "junctions": 0.0, "gone_standing": 0.0}
	_flow["gone_seen"] = 0.0
	_flow["in_car_s"] = 0.0
	_in_car.clear()
	_was_at.clear()
	for tick: int in roundi(_args.number("--probe-seconds", 60.0) * SimClock.TICK_RATE):
		world.loop().step()
		if tick % TrafficOverlapTally.SAMPLE_TICKS == 0:
			_sample(world, tick)
	var res: Dictionary = _result()
	res["seed"] = seed_value
	remove_child(world)
	world.free()
	DriveStart.place_override = ""
	return res


func _result() -> Dictionary:
	var car_s: float = maxf(_flow["car_s"], 0.001)
	var res: Dictionary = {
		"seen": _seen.to_dict(),
		"near": _near.to_dict(),
		"mean_mps": snappedf(_flow["metres"] / car_s, 0.01),
		"cars_mean": snappedf(car_s / _args.number("--probe-seconds", 60.0), 0.1),
		"junctions": int(_flow["junctions"]),
		"gone_standing": int(_flow["gone_standing"]),
		"gone_seen": int(_flow["gone_seen"]),
		"in_his_car": [_in_car.size(), snappedf(_flow["in_car_s"], 0.1)],
		"backend": String(_city.sim.backend_name()),
	}
	if _waits != null:
		res["waits"] = _waits.to_dict()
		res["watch"] = _waits.lines
	return res


func _wait_tally() -> TrafficWaitTally:
	if not _city.sim is CitySimRef:
		return null
	var out: TrafficWaitTally = TrafficWaitTally.new(_city.sim as CitySimRef)
	var at: PackedStringArray = _args.text("--probe-watch", "").split(",")
	if at.size() == 2:
		out.watch = Vector2(at[0].to_float(), at[1].to_float())
	return out


func _sample(world: World, tick: int) -> void:
	if tick % 60 == 0:
		_kerb = _kerb_cars()
	var rows: Array[PackedFloat64Array] = _sim_cars()
	for b: VehicleBody in world.vehicles.cars:
		rows.append(_row(-b.id, b.pos, b.head, b.speed(), HALF[b.art], TrafficOverlapTally.SERVICE))
	_people_in(VehicleStanding.of(world.vehicles))
	rows.append_array(_kerb)
	_near.sample(rows, tick)
	_seen.sample(rows.filter(_in_view), tick)
	if _waits != null:
		_waits.sample(_city.focus, tick)


func _people_in(cars: Array[VehicleBody]) -> void:
	var snap: PackedFloat64Array = _city.sim.snapshot()
	var in_by: Vector2 = Vector2.ONE * 0.3
	for k: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[k] >= SimConst.SNAP_PROJ_BASE:
			return
		var kind: int = int(snap[k + 1])
		var alive: bool = int(snap[k + 2]) != SimConst.M_DEAD
		if not alive or (kind != SimConst.K_PED and kind != SimConst.K_COP):
			continue
		for b: VehicleBody in cars:
			var d: Vector2 = Vector2(snap[k + 4], snap[k + 5]) - b.pos
			var half: Vector2 = HALF[b.art] - in_by
			if absf(d.dot(b.head)) < half.x and absf(d.dot(b.head.orthogonal())) < half.y:
				_in_car[int(snap[k])] = true
				_flow["in_car_s"] += TrafficOverlapTally.SAMPLE_TICKS * SimClock.TICK_DT


func _in_view(r: PackedFloat64Array) -> bool:
	return absf(r[1] - _city.focus.x) < SEEN.x and absf(r[2] - _city.focus.y) < SEEN.y


func _sim_cars() -> Array[PackedFloat64Array]:
	var out: Array[PackedFloat64Array] = []
	var snap: PackedFloat64Array = _city.sim.snapshot()
	var arts: PackedByteArray = _city.sim.get_variants()
	var live: Dictionary[int, bool] = {}
	var dt: float = TrafficOverlapTally.SAMPLE_TICKS * SimClock.TICK_DT
	for k: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[k] >= SimConst.SNAP_PROJ_BASE:
			break
		var kind: int = int(snap[k + 1])
		var at: Vector2 = Vector2(snap[k + 4], snap[k + 5])
		if kind != SimConst.K_CAR and kind != SimConst.K_PCAR:
			continue
		if at.distance_to(_city.focus) > CitySystem.RA:
			continue
		var slot: int = int(snap[k])
		live[slot] = true
		_was_at[slot] = at
		var head: Vector2 = Vector2(snap[k + 6], snap[k + 7])
		out.append(_row(slot, at, head, snap[k + 8], HALF[arts[slot]], TrafficOverlapTally.SIM))
		_flow["car_s"] += dt
		_flow["metres"] += snap[k + 8] * dt
		var inside: bool = _city.sim.tile_at(at.x, at.y) == SimConst.T_INTER
		if inside and not _inter.get(slot, false):
			_flow["junctions"] += 1.0
		_inter[slot] = inside
		_still[slot] = _still.get(slot, 0) + 1 if snap[k + 8] < 0.1 else 0
	for slot: int in _still.keys():
		if live.has(slot):
			continue
		if _still[slot] * dt >= STILL_GONE_S:
			_flow["gone_standing"] += 1.0
		var off: Vector2 = (_was_at[slot] - _city.focus).abs()
		_flow["gone_seen"] += 1.0 if off.x < SEEN.x and off.y < SEEN.y else 0.0
		@warning_ignore("return_value_discarded")
		_still.erase(slot)
	return out


func _kerb_cars() -> Array[PackedFloat64Array]:
	var out: Array[PackedFloat64Array] = []
	for key: Vector2i in _city.residency.resident_keys():
		var c: CityChunk = _city.residency.chunk_at(key)
		for k: int in c.command_count():
			var o: int = k * CityChunk.XF_STRIDE
			if VehicleParked.row(c.tex[k]) < 0 or c.xf[o + 3] > 0.5:
				continue
			var at: Vector2 = Vector2(c.xf[o], c.xf[o + 1])
			if at.distance_to(_city.focus) > CitySystem.RA:
				continue
			var half: Vector2 = HALF[VehicleParked.row(c.tex[k])]
			var head: Vector2 = Vector2.from_angle(c.xf[o + 2])
			out.append(_row(1000 + k, at, head, 0.0, half, TrafficOverlapTally.KERB))
	return out


static func _row(
	key: int, at: Vector2, head: Vector2, v: float, half: Vector2, group: int
) -> PackedFloat64Array:
	return PackedFloat64Array([key, at.x, at.y, head.x, head.y, v, half.x, half.y, group])
