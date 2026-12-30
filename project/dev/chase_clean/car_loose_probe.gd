extends Node
## n45 car-loose (dev, headless): how often and how long Rivet's car stands stuck in a chase, and
## whether any stick could free it. Each seed is played as chase_clean_probe's `drive` take. A
## `stay` is a time in which the car, able to drive, kept within STAY_M of one place for STAY_TICKS
## and more. Then the same chase is played again up to CUT_TICKS into the stay for each of six held
## sticks (CarLooseHands), HOLD_TICKS each: `free` lists those that took it FREE_M away.
## Usage: node tools/dev/run.mjs car_loose_probe --loose-out=<abs .json> [--loose-seeds=1-10]
##   [--loose-seconds=62] [--loose-try=off] [--loose-at=<tick> a cut of one's own] [--n45=on]

const KNOWN_FLAGS: PackedStringArray = [
	"--loose-out", "--loose-seeds", "--loose-seconds", "--loose-try", "--loose-at"
]
const SCHEMA: String = "gtai.car-loose/1"
const STAY_M: float = 1.5
const STAY_TICKS: int = 150
const CUT_TICKS: int = 120
const HOLD_TICKS: int = 120
const FREE_M: float = 3.0

var _args: ArenaArgs = null
var _from: int = 0
var _place: Vector2 = Vector2.INF
var _stays: Array[Dictionary] = []
var _round: Dictionary = {}
var _was: Transform2D
var _was_v: float = 0.0
var _jump: float = 0.0
var _turn: float = 0.0


func _ready() -> void:
	_args = ArenaArgs.parse()
	_run.call_deferred()


func _run() -> void:
	var out: Dictionary = {"schema": SCHEMA, "on": LaunchArgs.on("--car-loose-n45")}
	var runs: Array[Dictionary] = []
	for s: int in _seeds():
		runs.append(_one(s))
	out["runs"] = runs
	var f: FileAccess = FileAccess.open(_args.text("--loose-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _seeds() -> Array[int]:
	var out: Array[int] = []
	for part: String in _args.text("--loose-seeds", "1").split(","):
		var ends: PackedStringArray = part.split("-")
		out.append_array(range(int(ends[0]), int(ends[-1]) + 1))
	return out


@warning_ignore_start("return_value_discarded")


func _one(seed_value: int) -> Dictionary:
	var chase: CarChase = CarChase.open(self, seed_value)
	_stays = []
	_place = Vector2.INF
	_was = Transform2D()
	_jump = 0.0
	_turn = 0.0
	var drove: int = 0
	var t0: int = Time.get_ticks_usec()
	var ticks: int = roundi(_args.number("--loose-seconds", 62.0) * SimClock.TICK_RATE)
	var course: PackedStringArray = []
	for tick: int in ticks:
		chase.step()
		var car: VehicleBody = chase.own()
		if car != null and tick > CarChase.RAISE_TICK:
			drove += 1
		_watch(chase, car, tick)
		_moved(car)
		if car == null and chase.cars.driving == null:
			break  # wrecked, or out of it
		if tick % 60 == 0:
			course.append(chase.world.loop().state_hash())
	_end_stay(chase.hands.driver.last_tick)
	var us: int = roundi((Time.get_ticks_usec() - t0) / float(ticks))
	var res: Dictionary = _summed(seed_value, chase.hands.driver.tally, drove, us)
	chase.close()
	if _args.text("--loose-at") != "":
		_stays = [{"from": _args.text("--loose-at").to_int() - CUT_TICKS}]
	if _args.text("--loose-try", "on") == "on":
		for stay: Dictionary in _stays:
			var from: int = stay["from"]
			stay["free"] = _try(seed_value, from + CUT_TICKS, stay)
	res["stays"] = _stays
	res["course"] = course
	return res


func _summed(seed_value: int, tally: CarChaseTally, drove: int, us: int) -> Dictionary:
	var res: Dictionary = {"seed": seed_value, "drove_s": snappedf(drove / 60.0, 0.1)}
	res["end"] = "%s at %.1f s" % [tally.outcome, tally.end_tick / 60.0]
	res["hp_lost"] = tally.to_dict()["hp_lost"]
	res["rams"] = tally.rams
	res["jump_m"] = snappedf(_jump, 0.001)
	res["turn_deg"] = snappedf(_turn, 0.1)
	res["dist_m"] = roundi(tally.dist_m)
	res["step_us"] = us
	return res


## The furthest he got in one tick over what his speed gives him, and the most degrees he turned in
## one tick while he moved at under a metre a second.
func _moved(car: VehicleBody) -> void:
	if car != null and _was.origin != Vector2.ZERO:
		var fast: float = maxf(_was_v, car.speed()) * SimClock.TICK_DT
		_jump = maxf(_jump, car.pos.distance_to(_was.origin) - fast)
		if maxf(_was_v, car.speed()) < 1.0:
			_turn = maxf(_turn, absf(rad_to_deg(_was.x.angle_to(car.head))))
	_was = VehicleHull.pose(car) if car != null else Transform2D()
	_was_v = car.speed() if car != null else 0.0


func _watch(chase: CarChase, car: VehicleBody, tick: int) -> void:
	if car == null or tick <= CarChase.RAISE_TICK:
		_end_stay(tick)
		_place = Vector2.INF
		return
	if car.pos.distance_to(_place) > STAY_M:
		_end_stay(tick)
		_place = car.pos
		_from = tick
		_round = {}
	if tick - _from == CUT_TICKS:
		_round = CarLooseScene.about(chase, car)


func _end_stay(tick: int) -> void:
	if _place == Vector2.INF or tick - _from < STAY_TICKS:
		return
	var stay: Dictionary = {"from": _from, "ticks": tick - _from}
	stay.merge(_round)
	_stays.append(stay)


## The sticks that took him away from there, and how far each got.
func _try(seed_value: int, cut: int, stay: Dictionary) -> PackedStringArray:
	var free: PackedStringArray = []
	var far: PackedStringArray = []
	for plan: int in CarLooseHands.NAMES.size():
		var chase: CarChase = CarChase.open(self, seed_value)
		chase.hands.cut = cut
		chase.hands.plan = plan
		for tick: int in cut:
			chase.step()
		var car: VehicleBody = chase.own()
		var from: Vector2 = car.pos if car != null else Vector2.INF
		var best: float = 0.0
		for tick: int in HOLD_TICKS:
			chase.step()
			if chase.own() == car and car != null:
				best = maxf(best, car.pos.distance_to(from))
		far.append("%s %.1f" % [CarLooseHands.NAMES[plan], best])
		if best >= FREE_M:
			free.append(CarLooseHands.NAMES[plan])
		chase.close()
	stay["far"] = far
	return free
