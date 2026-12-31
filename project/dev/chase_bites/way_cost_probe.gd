extends Node
## n45 chase-fair (dev, headless): what the road search of --they-come-n45 costs, in chases by car.
## Every half second from tick 400 on it asks for the way to Rivet from each police car and from a
## place up to 110 m off: the whole search in one go, and the dearest tick of one spread over ticks.
## Each time is the least of three runs, so another program's share does not count.
## Usage: node tools/dev/run.mjs project/dev/chase_bites/way_cost_probe.tscn
##   --cost-out=<abs .json> [--cost-seeds=1-2] [--n45=on]

const KNOWN_FLAGS: PackedStringArray = ["--cost-out", "--cost-seeds"]
const SCHEMA: String = "gtai.way-cost/1"
const FROM: int = 400
const EVERY: int = 30
const TICKS: int = 1500

var _args: ArenaArgs = null
var _whole: Array[float] = []
var _slice: Array[float] = []
var _none: int = 0


func _ready() -> void:
	_args = ArenaArgs.parse()
	_run.call_deferred()


func _run() -> void:
	for part: String in _args.text("--cost-seeds", "1-2").split(","):
		var ends: PackedStringArray = part.split("-")
		for s: int in range(int(ends[0]), int(ends[-1]) + 1):
			_one(s)
	var out: Dictionary = {"schema": SCHEMA, "calls": _whole.size()}
	out["no_way"] = _none
	out["whole_ms"] = _said(_whole)
	out["slice_ms"] = _said(_slice)
	var f: FileAccess = FileAccess.open(_args.text("--cost-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _one(seed_value: int) -> void:
	var chase: CarChase = CarChase.open(self, seed_value)
	for tick: int in TICKS:
		chase.step()
		var p: VehicleBody = chase.cars.driving
		if p == null:
			break
		if tick < FROM or tick % EVERY != 0:
			continue
		var pu: VehiclePursuit = chase.cars.night.pursuit
		for id: int in pu.cars:
			_ask(chase.cars, VehiclePursuit.body(chase.cars, id), p.pos)
		var off: Vector2 = pu.trail[maxi(pu.trail.size() - 28, 0)]
		_ask(chase.cars, VehicleBody.new(0, p.profile, off, p.head), p.pos)
	chase.close()


func _ask(svc: VehicleService, b: VehicleBody, to: Vector2) -> void:
	var way: PackedVector2Array = []
	var least: Vector2 = Vector2(INF, INF)
	for k: int in 3:
		var t0: int = Time.get_ticks_usec()
		way = VehiclePursuitWay.find(svc, b, to)
		var us: int = Time.get_ticks_usec() - t0
		least = least.min(Vector2(us, _dearest(svc, b, to)))
	_whole.append(least.x / 1000.0)
	_slice.append(least.y / 1000.0)
	_none += 1 if way.is_empty() else 0


static func _dearest(svc: VehicleService, b: VehicleBody, to: Vector2) -> float:
	var t0: int = Time.get_ticks_usec()
	var w: VehiclePursuitWay = VehiclePursuitWay.ask(svc, b, to)
	var most: int = Time.get_ticks_usec() - t0
	while not w.done:
		t0 = Time.get_ticks_usec()
		w.go(VehiclePursuitFoot.CELLS)
		most = maxi(most, Time.get_ticks_usec() - t0)
	return most


static func _said(ms: Array[float]) -> Dictionary:
	ms.sort()
	@warning_ignore("integer_division")
	var mid: float = ms[ms.size() / 2] if not ms.is_empty() else -1.0
	return {"median": mid, "worst": ms.back() if not ms.is_empty() else -1.0}
