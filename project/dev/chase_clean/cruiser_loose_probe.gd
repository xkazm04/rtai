extends Node
## n45 cruiser-loose (dev, headless): how often and how long a hunting cruiser stands in a chase by
## car, whether any stick could free it, and how the chase ends. Each seed is car_loose_probe's
## chase (CarChase); CruiserLooseTally counts.
## --loose-watch=<seed>:<id>:<from>:<to>,... writes the way of those cruisers, a line a tenth of a
## second.
## Usage: node tools/dev/run.mjs cruiser_loose_probe --loose-out=<abs .json> [--loose-seeds=1-10]
##   [--loose-seconds=62] [--loose-own=on: watch Rivet's car instead] [--n45=on]

const KNOWN_FLAGS: PackedStringArray = [
	"--loose-out", "--loose-seeds", "--loose-seconds", "--loose-own", "--loose-watch"
]
const SCHEMA: String = "gtai.cruiser-loose/1"

var _args: ArenaArgs = null
var _way: PackedStringArray = []


func _ready() -> void:
	_args = ArenaArgs.parse()
	_run.call_deferred()


func _run() -> void:
	var out: Dictionary = {"schema": SCHEMA, "on": LaunchArgs.on("--cruiser-loose-n45")}
	var runs: Array[Dictionary] = []
	for part: String in _args.text("--loose-seeds", "1").split(","):
		var ends: PackedStringArray = part.split("-")
		for s: int in range(int(ends[0]), int(ends[-1]) + 1):
			runs.append(_one(s))
	out["runs"] = runs
	var f: FileAccess = FileAccess.open(_args.text("--loose-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _one(seed_value: int) -> Dictionary:
	var chase: CarChase = CarChase.open(self, seed_value)
	var tally: CruiserLooseTally = CruiserLooseTally.new()
	tally.own = _args.text("--loose-own", "off") == "on"
	var course: PackedStringArray = []
	_way.clear()
	var us: int = 0
	var played: int = 0
	for tick: int in roundi(_args.number("--loose-seconds", 62.0) * SimClock.TICK_RATE):
		chase.step()
		us += chase.cars.last_us
		played += 1
		tally.see(chase, tick)
		_watch(chase, seed_value, tick)
		if tick % 60 == 0:
			@warning_ignore("return_value_discarded")
			course.append(chase.world.loop().state_hash())
		if chase.own() == null and chase.cars.driving == null:
			break  # wrecked, or out of it
	tally.close(played)
	var res: Dictionary = tally.to_dict()
	var his: CarChaseTally = chase.hands.driver.tally
	res["seed"] = seed_value
	res["end"] = "%s at %.1f s" % [his.outcome, his.end_tick / 60.0]
	res["hp_lost"] = his.to_dict()["hp_lost"]
	res["rams"] = his.rams
	res["pins"] = his.pins
	res["near_s"] = snappedf(his.near_ticks / 60.0, 0.1)
	res["dist_m"] = roundi(his.dist_m)
	res["played_s"] = snappedf(played / 60.0, 0.1)
	res["sent"] = chase.cars.night.pursuit.sent
	res["stalls"] = chase.cars.night.pursuit.stalls
	res["cars_us"] = roundi(us / maxf(played, 1.0))
	res["course"] = course
	if not _way.is_empty():
		res["way"] = _way.duplicate()
	chase.close()
	return res


func _watch(chase: CarChase, seed_value: int, tick: int) -> void:
	if tick % 6 != 0:
		return
	for part: String in _args.text("--loose-watch", "").split(",", false):
		var w: PackedStringArray = part.split(":")
		if int(w[0]) != seed_value or tick < int(w[2]) or tick > int(w[3]):
			continue
		var b: VehicleBody = VehiclePursuit.body(chase.cars, int(w[1]))
		if b == null:
			continue
		var pu: VehiclePursuit = chase.cars.night.pursuit
		var i: int = pu.cursor.get(b.id, 0) - pu.dropped
		var to: Vector2 = pu.trail[i] if i >= 0 and i < pu.trail.size() else Vector2.ZERO
		var line: Array = [tick, b.pos.x, b.pos.y, b.head.x, b.head.y, b.vel.dot(b.head), b.wheel]
		line.append_array([to.x, to.y, i, str(pu.stalled(b.id)), str(pu.cursor.has(b.id))])
		@warning_ignore("return_value_discarded")
		_way.append(
			"%d at %.1f,%.1f head %.2f,%.2f v %.1f w %.2f to %.1f,%.1f i %d st %s h %s" % line
		)
