extends Node
## n45 they-come (dev, headless): chases by car that end on foot, and what the police do in the 40 s
## after. Each seed is one chase of CarChase, wanted held at 1, 2 or 3 by the seed. A seed that is
## 0 or 1 of three drives until the car is lost; 2 of three gets out by himself at LEAVE_S (all do
## who still drive at the end). Then he stands where he is. TheyComeTally counts.
## With --they-come-n45=on each seed is played twice, `off` (its part taken out) and `on`.
## --come-watch=<seed> writes him and the police round him twice a second.
## Usage: node tools/dev/run.mjs project/dev/chase_bites/they_come_probe.tscn
##   --come-out=<abs .json> [--come-seeds=1-10] [--come-watch=5] [--come-heat=2] [--n45=on]
##   [--come-side=on] (that side only)

const KNOWN_FLAGS: PackedStringArray = [
	"--come-out", "--come-seeds", "--come-watch", "--come-heat", "--come-side"
]
const SCHEMA: String = "gtai.they-come/1"
const LEAVE_S: float = 20.0
const LAST_S: float = 50.0
const EXIT_MPS: float = 2.0


## The driver's hands, which stop the car and get out from tick `leave` on, and rest on foot.
class Hands:
	extends InputSource
	var driver: CarEscapeDriver = null
	var leave: int = 0

	func sample(tick: int) -> TickInput:
		var car: VehicleBody = driver.service.driving
		if car == null or tick < leave:
			return driver.sample(tick)
		if car.speed() > EXIT_MPS:
			var brake: int = TickInput.AXIS_MAX if car.vel.dot(car.head) > 0.0 else 0
			return TickInput.new(1 << VehicleService.BIT_HANDBRAKE, 0, brake)
		return TickInput.new(1 << VehicleService.BIT_USE if tick % 20 < 10 else 0)


var _args: ArenaArgs = null
var _chase: CarChase = null
var _hash: PackedStringArray = []


func _ready() -> void:
	_args = ArenaArgs.parse()
	_run.call_deferred()


func _run() -> void:
	var runs: Array[Dictionary] = []
	var both: bool = LaunchArgs.on(VehiclePursuitFoot.FLAG)
	var sides: String = _args.text("--come-side", "off,on" if both else "as launched")
	for part: String in _args.text("--come-seeds", "1").split(","):
		var ends: PackedStringArray = part.split("-")
		for s: int in range(int(ends[0]), int(ends[-1]) + 1):
			for side: String in sides.split(","):
				runs.append(_one(s, side))
	var out: Dictionary = {"schema": SCHEMA, "runs": runs}
	var f: FileAccess = FileAccess.open(_args.text("--come-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _one(seed_value: int, side: String) -> Dictionary:
	_chase = CarChase.open(self, seed_value)
	if side == "off":
		_chase.cars.night.pursuit.on_foot = null
	_hash = []
	var hands: Hands = Hands.new()
	hands.driver = _chase.hands.driver
	hands.driver.at_tick.clear()
	hands.leave = roundi((LEAVE_S if seed_value % 3 == 2 else LAST_S) * SimClock.TICK_RATE)
	_chase.world.loop().set_input(hands)
	var heat: int = 1 + floori(seed_value * 7.0 / 3.0) % 3
	if _args.has("--come-heat"):  # as city_frames films it: he drives until the car is lost
		heat = roundi(_args.number("--come-heat", 2.0))
		hands.leave = roundi(LAST_S * SimClock.TICK_RATE)
	var how: String = _drive(hands, heat)
	var tick: int = _chase.world.context().clock.tick()
	var pu: VehiclePursuit = _chase.cars.night.pursuit
	var tally: TheyComeTally = TheyComeTally.new()
	tally.begin(_chase, how)
	var sent: int = pu.sent
	var crews: int = pu.crew.out
	while tally.see(_chase):
		_watch(seed_value, tally, tick)
		_chase.step()
		tick += 1
		_note(tick)
	var res: Dictionary = {"seed": seed_value, "side": side, "from": tick - tally.ticks}
	res.merge(tally.to_dict())
	res["sent"] = pu.sent - sent
	res["crew_out"] = pu.crew.out - crews
	res["joined"] = pu.on_foot.joined if pu.on_foot != null else 0
	res["way"] = tally.ways
	res["hash"] = "\n".join(_hash).md5_text()
	_chase.close()
	_chase = null
	return res


## Plays until he is out of his car; how that came.
func _drive(hands: Hands, heat: int) -> String:
	var tick: int = 0
	var lost: bool = false
	var car: VehicleBody = _chase.cars.driving
	while _chase.cars.driving != null and tick < hands.leave + 600:
		if tick >= CarChase.RAISE_TICK:
			_hold(heat)
		_chase.step()
		tick += 1
		_note(tick)
		lost = car.fire_t >= 0.0 or car.state == VehicleBody.State.WRECK
	return "lost" if lost else ("left" if tick >= hands.leave else "pulled")


## As city_frames holds it: again whenever it drops, while he drives.
func _hold(heat: int) -> void:
	if _chase._heat.meter.level < heat:
		_chase._heat.last_seen = _chase.city.target
		_chase._heat.ever_seen = true
		_chase._heat.meter.set_level(heat)


func _note(tick: int) -> void:
	if tick % 60 == 0:
		@warning_ignore("return_value_discarded")
		_hash.append(_chase.world.loop().state_hash())


func _watch(seed_value: int, tally: TheyComeTally, tick: int) -> void:
	if int(_args.text("--come-watch", "-1")) != seed_value or tally.ticks % 30 != 1:
		return
	var at: Vector2 = _chase.world._roam.stage.arena.rivet.pos
	var seen: Vector2 = _chase._heat.last_seen
	var said: Array = [tick, at.x, at.y, _chase._heat.meter.level, seen.distance_to(at)]
	var text: String = "%d him %.1f,%.1f wanted %d last seen %.1f off" % said
	var pu: VehiclePursuit = _chase.cars.night.pursuit
	for b: VehicleBody in _chase.cars.cars:
		if b.art == VehiclePursuit.ART and b.pos.distance_to(at) < 90.0:
			var what: String = "hunts" if pu.cursor.has(b.id) else "stands"
			what = "stalled" if pu.stalled(b.id) else what
			var line: Array = [b.id, what, b.pos.x, b.pos.y, b.pos.distance_to(at), b.speed()]
			text += " | car %d %s %.0f,%.0f off %.1f v %.1f" % line
	var recs: PackedFloat64Array = _chase.cars.world.cars_near(at, 60.0)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		if recs[r + 1] > 0.5:
			var off: float = Vector2(recs[r + 2], recs[r + 3]).distance_to(at)
			text += " | street %d off %.1f v %.1f" % [int(recs[r]), off, recs[r + 6]]
	var cops: PackedStringArray = []
	for id: int in tally._was:
		if id > 0:
			@warning_ignore("return_value_discarded")
			cops.append("%.0f" % tally._was[id])
	@warning_ignore("return_value_discarded")
	tally.ways.append(text + " | officers " + " ".join(cops))
