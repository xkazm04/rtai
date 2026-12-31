extends Node
## n45 chase-bites (dev, headless): what the police of a chase by car come to. Each seed is one
## chase of CarChase at wanted 3, with the bot that drives well (escape) or the average one
## (careful); ChaseBitesTally counts, and one line a seed tells how it ended.
## --bites-watch=<seed>:<from>:<to> writes Rivet's car and every police car near it, ten lines a
## second.
## Usage: node tools/dev/run.mjs project/dev/chase_bites/chase_bites_probe.tscn
##   --bites-out=<abs .json> [--bites-seeds=1-10] [--bites-driver=escape|careful]
##   [--bites-seconds=62] [--n45=on] [--bites-knows=on|plain|sits]
## --bites-knows: he knows what officers aiming at him mean (KnowingHands: on, out at once by the
## best way; plain, one stick held; sits, hands off); every such moment is a row of "holds".
## --bites-react: the ticks until he acts (30).

const KNOWN_FLAGS: PackedStringArray = [
	"--bites-out",
	"--bites-seeds",
	"--bites-driver",
	"--bites-seconds",
	"--bites-watch",
	"--bites-knows",
	"--bites-react"
]
const SCHEMA: String = "gtai.chase-bites/1"

var _args: ArenaArgs = null
var _chase: CarChase = null
var _tally: ChaseBitesTally = null
var _after: AfterHalt = null


func _ready() -> void:
	_args = ArenaArgs.parse()
	@warning_ignore("return_value_discarded")
	Events.pedestrian_struck.connect(_on_struck)
	_run.call_deferred()


func _run() -> void:
	var runs: Array[Dictionary] = []
	for part: String in _args.text("--bites-seeds", "1").split(","):
		var ends: PackedStringArray = part.split("-")
		for s: int in range(int(ends[0]), int(ends[-1]) + 1):
			runs.append(_one(s))
	var out: Dictionary = {"schema": SCHEMA, "driver": _driver(), "runs": runs}
	var f: FileAccess = FileAccess.open(_args.text("--bites-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _driver() -> String:
	return _args.text("--bites-driver", "escape")


func _one(seed_value: int) -> Dictionary:
	_chase = CarChase.open(self, seed_value, _driver() == "careful")
	_tally = ChaseBitesTally.new()
	_after = AfterHalt.new()
	var knows: KnowingHands = _knowing()
	var course: PackedStringArray = []
	var played: int = 0
	var us: int = 0
	for tick: int in roundi(_args.number("--bites-seconds", 62.0) * SimClock.TICK_RATE):
		_chase.step()
		us += _chase.cars.last_us
		played += 1
		_tally.see(_chase, tick)
		_after.see(_chase, tick)
		_watch(seed_value, tick)
		if tick % 60 == 0:
			@warning_ignore("return_value_discarded")
			course.append(_chase.world.loop().state_hash())
		if _chase.own() == null and _chase.cars.driving == null:
			break
	_tally.close()
	var res: Dictionary = {"seed": seed_value}
	res.merge(_said(played, us))
	if knows != null:
		res["holds"] = knows.holds
	res["after"] = _after.rows
	res["course"] = course
	res["way"] = _tally.ways
	_chase.close()
	_chase = null
	return res


func _knowing() -> KnowingHands:
	var how: String = _args.text("--bites-knows", "off")
	if how == "off":
		return null
	var hands: KnowingHands = KnowingHands.new(_chase.hands.driver)
	hands.svc = _chase.cars
	hands.sits = how == "sits"
	hands.plain = how == "plain"
	hands.react = roundi(_args.number("--bites-react", 30.0))
	_chase.hands = hands
	_chase.world.loop().set_input(hands)
	return hands


func _said(played: int, us: int) -> Dictionary:
	var his: CarChaseTally = _chase.hands.driver.tally
	var all: Dictionary = his.to_dict()
	var pu: VehiclePursuit = _chase.cars.night.pursuit
	var out: Dictionary = {"end": his.outcome, "end_s": all["end_s"]}
	for key: String in ["rams", "pins", "dist_m", "mean_mps", "pressure", "hp_lost", "hits"]:
		out[key] = all[key]
	for key: String in all:
		if key.begins_with("hp_by_"):
			out[key] = all[key]
	out.merge(_tally.to_dict())
	if pu.plan != null:
		out["halts"] = pu.plan.halt.halts
		out["broke"] = pu.plan.halt.broke
		out["fetched"] = pu.plan.halt.fetched
		out["leaps"] = _chase._heat.hold_fire.leap.leaps
		out["cuts"] = pu.plan.cut.cuts
		out["led_s"] = snappedf(pu.plan.lead.held / 60.0, 0.1)
		if pu.plan.halt.arrests > 0:
			out["end"] = "caught"
	out["sent"] = pu.sent
	out["crew_out"] = pu.crew.out
	out["pits"] = pu.drive_by.pits
	out["box_s"] = snappedf(pu.drive_by.box_ticks / 60.0, 0.1)
	out["stalls"] = pu.stalls
	out["round_hits"] = _chase.cars.night.rounds.hits
	out["played_s"] = snappedf(played / 60.0, 0.1)
	out["cars_us"] = roundi(us / maxf(played, 1.0))
	return out


func _on_struck(victim: int, killed: bool) -> void:
	if killed and _chase != null and _chase._heat._kind_of(victim) == SimConst.K_COP:
		_tally.run_over += 1


func _watch(seed_value: int, tick: int) -> void:
	var w: PackedStringArray = _args.text("--bites-watch", "").replace("+", ":").split(":", false)
	if w.size() != 3 or int(w[0]) != seed_value or tick % 6 != 0 or _chase.cars.driving == null:
		return
	if tick < int(w[1]) or tick > int(w[2]):
		return
	var p: VehicleBody = _chase.cars.driving
	var line: Array = [tick, p.pos.x, p.pos.y, p.head.x, p.head.y, p.speed()]
	var text: String = "%d him %.1f,%.1f head %.2f,%.2f v %.1f" % line
	var pu: VehiclePursuit = _chase.cars.night.pursuit
	for b: VehicleBody in ChaseBitesTally.cars(_chase.cars):
		if b.pos.distance_to(p.pos) > 70.0:
			continue
		var rel: Vector2 = b.pos - p.pos
		var what: String = "hunts" if pu.cursor.has(b.id) else "stands"
		what = "street" if b.id < 0 else ("stalled" if pu.stalled(b.id) else what)
		var at: Array = [b.id, what, rel.dot(p.head), p.head.cross(rel), b.speed()]
		text += " | %d %s ahead %.1f right %.1f v %.1f" % at
	@warning_ignore("return_value_discarded")
	_tally.ways.append(text + _officers(p))


## The officers within 15 m of him: how many aim, how many there are, the rounds that hit so far.
func _officers(p: VehicleBody) -> String:
	var snap: PackedFloat64Array = _chase.city.sim.snapshot()
	var aim: int = 0
	var all: int = 0
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var near: bool = Vector2(snap[r + 4], snap[r + 5]).distance_to(p.pos) < 15.0
		if int(snap[r + 1]) == SimConst.K_COP and near and int(snap[r + 2]) != SimConst.M_DEAD:
			all += 1
			aim += 1 if int(snap[r + 2]) == SimConst.M_AIM else 0
	var night: VehicleNight = _chase.cars.night
	var halt: int = night.pursuit.plan.halt._ticks if night.pursuit.plan != null else 0
	return " | officers %d aim %d rounds %d halt %d" % [all, aim, night.rounds.hits, halt]
