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
var _outs: PackedStringArray = []  ## every way out a cruiser took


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
	_outs.clear()
	var us: int = 0
	var played: int = 0
	for tick: int in roundi(_args.number("--loose-seconds", 62.0) * SimClock.TICK_RATE):
		chase.step()
		us += chase.cars.last_us
		played += 1
		tally.see(chase, tick)
		_watch(chase, seed_value, tick)
		_look(chase, tick)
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
	res["outs"] = _outs.duplicate()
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
			(
				"%d at %.1f,%.1f head %.2f,%.2f v %.1f w %.2f to %.1f,%.1f i %d st %s h %s" % line
				+ _police(chase, b)
			)
		)


## The police cars near `b`: the air to each (m), how fast it is, and whose it is.
static func _police(chase: CarChase, b: VehicleBody) -> String:
	var out: String = ""
	var recs: PackedFloat64Array = chase.cars.world.cars_near(b.pos, 9.0)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		if recs[r + 1] > 0.5:
			var at: Vector2 = Vector2(recs[r + 2], recs[r + 3])
			var head: Vector2 = Vector2(recs[r + 4], recs[r + 5])
			var air: float = VehiclePursuitRoom.air(b.pos, b.head, at, head)
			out += " | street %d air %.2f v %.1f" % [recs[r], air, recs[r + 6]]
	for o: VehicleBody in chase.cars.cars:
		if o != b and o.art == VehiclePursuit.ART and o.pos.distance_to(b.pos) < 9.0:
			var air: float = VehiclePursuitRoom.air(b.pos, b.head, o.pos, o.head)
			out += " | own %d air %.2f v %.1f" % [o.id, air, o.speed()]
	return out


## Each way out a cruiser begins: when, where, how far straight back, the stick, how far off he is.
func _look(chase: CarChase, tick: int) -> void:
	var pu: VehiclePursuit = chase.cars.night.pursuit
	if pu.way_back == null or chase.own() == null:
		return
	for id: int in pu.way_back._legs:
		var leg: VehiclePursuitBack.Leg = pu.way_back._legs[id]
		var b: VehicleBody = VehiclePursuit.body(chase.cars, id)
		if b == null or leg.ticks != 1 or leg.round_it or (leg.way.back > 0.0 and not leg.straight):
			continue
		var way: Array = [tick, id, b.pos.x, b.pos.y, leg.way.back, leg.way.gear, leg.way.wheel]
		way.append_array([leg.way.length, str(leg.way.found), b.pos.distance_to(chase.own().pos)])
		var line: String = "%d car %d at %.1f,%.1f back %.1f gear %d wheel %.2f len %.1f"
		@warning_ignore("return_value_discarded")
		_outs.append((line + " found %s him %.1f") % way)
