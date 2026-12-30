extends Node
## n45 chase-clean (dev, headless): many police chases in one engine, judged by the scene doctor's
## rules (ChaseCleanEyes: no window, no glides). `foot` is the doctor's own case city_chase (n40's
## roam take: wanted 2 on foot, he runs, stands and fights); `drive` is n39's escape by car at
## wanted 3 (CarEscapeDriver, CarChaseTally). One row a seed: the faults, what the police sent, how
## it ended, the sim's hash each second (two runs that share them went the same way).
## Usage: node tools/dev/run.mjs chase_clean_probe --clean-out=<abs .json> [--clean-take=foot|drive]
##   [--clean-seeds=1,2,3,4] [--clean-seconds=22] [--clean-watch=<from>,<to>,<slot>,...]
##   [--clean-without=room|block|left] [--n45=on]

const KNOWN_FLAGS: PackedStringArray = [
	"--clean-out",
	"--clean-take",
	"--clean-seeds",
	"--clean-seconds",
	"--clean-watch",
	"--clean-without",
]
const SCHEMA: String = "gtai.chase-clean/1"
const RAISE_TICK: int = 60
const DRIVE_HEAT: int = 3

var _args: ArenaArgs = null
var _city: CitySystem = null
var _heat: CityHeat = null
var _stage: RoamStage = null
var _driver: CarEscapeDriver = null


func _ready() -> void:
	_args = ArenaArgs.parse()
	_run.call_deferred()


func _run() -> void:
	var out: Dictionary = {"schema": SCHEMA, "take": _args.text("--clean-take", "foot")}
	out["on"] = LaunchArgs.on("--chase-clean-n45")
	var runs: Array[Dictionary] = []
	for s: String in _args.text("--clean-seeds", "1,2,3,4").split(","):
		runs.append(_one(int(s)))
	out["runs"] = runs
	var f: FileAccess = FileAccess.open(_args.text("--clean-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _one(seed_value: int) -> Dictionary:
	DriveStart.place_override = "toner_room"
	var world: World = World.new()
	world.set_process(false)
	world.start(Events, Data, seed_value)
	add_child(world)
	world._register_features(false)
	for sys: WorldSystem in world.loop()._systems:
		_city = sys as CitySystem if sys is CitySystem else _city
		_heat = sys as CityHeat if sys is CityHeat else _heat
		_stage = sys as RoamStage if sys is RoamStage else _stage
	_leave_out(world)
	_driver = null
	if _args.text("--clean-take", "foot") == "drive":
		_at_the_wheel(world)
	else:
		_on_foot(world)
	var res: Dictionary = _play(world)
	res["seed"] = seed_value
	remove_child(world)
	world.free()
	DriveStart.place_override = ""
	return res


## One part of the switch taken back, to see what it does alone: `room` (the braking), `block` (the
## roadblock's places), `left` (the solid cars on foot).
func _leave_out(world: World) -> void:
	var part: String = _args.text("--clean-without", "")
	var cars: CityVehicleWorld = world.vehicles.world
	cars._room = cars._room and part != "room"
	_stage._solid_left = _stage._solid_left and part != "left"
	if part == "block":
		_heat.roadblock.apart_m = 0.0


func _on_foot(world: World) -> void:
	_city.spawner.targets = CityTargets.street(80, 0, 0)
	var input: RoamTakeInput = RoamTakeInput.new(_stage, _stage.pilot.actions, &"average", false)
	input.take = "chase"
	world.loop().set_input(input)
	_raise(2)


func _at_the_wheel(world: World) -> void:
	var svc: VehicleService = world.vehicles
	var parked: VehicleBody = svc.cars.back()
	@warning_ignore("return_value_discarded")
	svc.try_enter(parked.pos)
	_driver = CarEscapeDriver.new(svc, _city.sim, world.context().rng.stream(&"escape_driver"))
	_driver.tally = CarChaseTally.new()
	_driver.tally.heat = func() -> int: return _heat.meter.level
	_driver.at_tick[RAISE_TICK] = _raise.bind(DRIVE_HEAT)
	world.loop().set_input(_driver)


func _raise(level: int) -> void:
	_heat.last_seen = _city.target
	_heat.ever_seen = true
	_heat.meter.set_level(level)


func _play(world: World) -> Dictionary:
	var found: DoctorFindings = DoctorFindings.new()
	var solid: DoctorSolidRules = DoctorSolidRules.new(found)
	var motion: DoctorMotionRules = DoctorMotionRules.new(found)
	var eyes: ChaseCleanEyes = ChaseCleanEyes.new()
	eyes.bind(world)
	var tally: ChaseCleanTally = ChaseCleanTally.new(_args.text("--clean-watch", ""))
	var stay: DeadStayTally = DeadStayTally.new(ChaseCleanEyes.HALF_M)
	var course: PackedStringArray = []
	for tick: int in roundi(_args.number("--clean-seconds", 22.0) * SimClock.TICK_RATE):
		var t0: int = Time.get_ticks_usec()
		world.loop().step()
		tally.step_us += Time.get_ticks_usec() - t0
		tally.see(_city, tick)
		tally.watch_own(world.vehicles.cars, tick)
		tally.hands(_stage, _city, tick)
		stay.see(_city, _stage, world.vehicles.cars, tick)
		if tick % 2 == 0:
			var s: DoctorSample = eyes.sample(self)
			solid.check(s)
			motion.check(s)
		if tick % 60 == 0:
			@warning_ignore("return_value_discarded")
			course.append(world.loop().state_hash())
	stay.close(tally.ticks)
	var faults: Array[String] = []
	for f: DoctorFinding in found.worst_first():
		faults.append(
			"%d %s: %s (%dx, %.1f,%.1f)" % [f.tick, f.rule, f.what, f.times, f.place.x, f.place.y]
		)
	var res: Dictionary = {"faults": faults, "course": course, "police": _sent(tally)}
	res["step_us"] = roundi(tally.step_us / maxf(tally.ticks, 1.0))
	res["joined"] = tally.joined
	res["stay"] = stay.to_dict()
	if not tally.lines.is_empty():
		res["watch"] = tally.lines
	if _driver != null:
		res["chase"] = _short(_driver.tally.to_dict(), world.vehicles)
	return res


func _sent(tally: ChaseCleanTally) -> Dictionary:
	var out: Dictionary = tally.to_dict()
	out["dispatched"] = _heat.dispatch.sent
	out["blocks"] = _heat.roadblock.follow.blocks if _heat.roadblock.follow != null else -1
	out["pocket"] = _stage.pocket.telemetry()
	out["hp"] = snappedf(_stage.arena.rivet.hp, 0.1)
	out["deaths"] = _stage.deaths
	out["kills"] = _stage.arena.kills
	return out


static func _short(all: Dictionary, svc: VehicleService) -> Dictionary:
	var out: Dictionary = {}
	for k: String in all:
		if k in ["outcome", "end_s", "rams", "pins", "dist_m", "hp_lost", "hits"]:
			out[k] = all[k]
		elif k.begins_with("hp_by_"):
			out[k] = all[k]
	out["cruisers_sent"] = svc.night.pursuit.sent if svc.night != null else 0
	out["crew_out"] = svc.night.pursuit.crew.out if svc.night != null else 0
	return out


func _exit_tree() -> void:
	DriveStart.place_override = ""
