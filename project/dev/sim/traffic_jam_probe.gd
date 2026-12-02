extends Node
## wk 04 AI-12: a headless traffic gridlock probe (the before for AI-14 --jam-break). The real
## World + CitySystem (sandbox, no police heat), focus parked at the start street, for --seconds.
## After every step it reads the snapshot's cars (K_CAR): how long each has stood still (under
## STILL_MPS), the standstill spells' p50/p99 (seconds), cars that vanished while standing at least
## STUCK_S (the stuck despawn, car_route.cpp; tier B pops at 8 s, tier A at 20 s), and junction
## entries (a car's tile turning T_INTER) per minute as throughput. No wall clock: the same seed
## twice gives the same file. Only cars that have driven (over MOVED_MPS) count: parked and idle
## cars never move. Writes <out> (gtai.traffic-jam/1).
## Usage: godot --headless --path project res://dev/sim/traffic_jam_probe.tscn -- --out=<abs .json>
##   [--seed=1] [--seconds=120] [--backend=native|ref]

const KNOWN_FLAGS: PackedStringArray = ["--out", "--seed", "--seconds", "--backend"]
const SCHEMA: String = "gtai.traffic-jam/1"
const STILL_MPS: float = 0.1
const STUCK_S: float = 7.5
const MOVED_MPS: float = 1.0

var _out: String = ""
var _seed: int = 1
var _seconds: float = 120.0
var _native: bool = true
var _still: Dictionary[int, int] = {}
var _tile: Dictionary[int, int] = {}
var _spells: Array[float] = []
var _stuck_gone: int = 0
var _entries: int = 0
var _cars_seen: Dictionary[int, bool] = {}
## Cars that have driven (over MOVED_MPS) since they appeared: parked and idle cars stand forever.
var _moved: Dictionary[int, bool] = {}


func _ready() -> void:
	var a: ArenaArgs = ArenaArgs.parse()
	for flag: String in a.values:
		if not KNOWN_FLAGS.has(flag):
			printerr("traffic_jam_probe: unknown argument %s" % flag)
			get_tree().quit(2)
			return
	_out = a.text("--out")
	_seed = int(a.number("--seed", 1.0))
	_seconds = maxf(1.0, a.number("--seconds", 120.0))
	_native = a.text("--backend", "native") != "ref"
	if not _out.is_absolute_path():
		printerr("traffic_jam_probe: needs --out=<abs .json>")
		get_tree().quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	var world: World = World.new()
	world.start(Events, Data, _seed)
	var city: CitySystem = CitySystem.new(_native)
	world.add_system(city)
	city.steer_by_input = false
	var ticks: int = roundi(_seconds * SimClock.TICK_RATE)
	for tick: int in ticks:
		world.loop().step()
		_sample(city.sim, city.sim.snapshot())
	var out: Dictionary = {
		"schema": SCHEMA,
		"seed": _seed,
		"seconds": _seconds,
		"backend": "native" if city.sim is CitySimNative else "ref",
		"cars_seen": _cars_seen.size(),
		"stuck_gone": _stuck_gone,
		"stuck_gone_per_10min": snappedf(_stuck_gone * 600.0 / _seconds, 0.01),
		"standstill_p50_s": _pct(0.5),
		"standstill_p99_s": _pct(0.99),
		"junction_entries_per_min": snappedf(_entries * 60.0 / _seconds, 0.01),
	}
	world.free()
	var f: FileAccess = FileAccess.open(_out, FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _sample(sim: CitySimBackend, snap: PackedFloat64Array) -> void:
	var live: Dictionary[int, bool] = {}
	for k: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[k] >= SimConst.SNAP_PROJ_BASE:
			break
		if int(snap[k + 1]) != SimConst.K_CAR:
			continue
		var slot: int = int(snap[k])
		live[slot] = true
		_cars_seen[slot] = true
		var t: int = sim.tile_at(snap[k + 4], snap[k + 5])
		if t == SimConst.T_INTER and _tile.get(slot, -1) != SimConst.T_INTER:
			_entries += 1
		_tile[slot] = t
		if snap[k + 8] > MOVED_MPS:
			_moved[slot] = true
		if not _moved.has(slot):
			continue
		if snap[k + 8] < STILL_MPS:
			_still[slot] = _still.get(slot, 0) + 1
		elif _still.get(slot, 0) > 0:
			_spells.append(_still[slot] * SimClock.TICK_DT)
			_still[slot] = 0
	for slot: int in _still.keys():
		if live.has(slot):
			continue
		if _still[slot] * SimClock.TICK_DT >= STUCK_S and _moved.has(slot):
			_stuck_gone += 1
		@warning_ignore("return_value_discarded")
		_still.erase(slot)
		@warning_ignore("return_value_discarded")
		_tile.erase(slot)
		@warning_ignore("return_value_discarded")
		_moved.erase(slot)


func _pct(q: float) -> float:
	var s: Array[float] = _spells.duplicate()
	for slot: int in _still:
		if _still[slot] > 0:
			s.append(_still[slot] * SimClock.TICK_DT)
	if s.is_empty():
		return 0.0
	s.sort()
	return snappedf(s[mini(s.size() - 1, maxi(0, ceili(q * s.size()) - 1))], 0.01)
