extends Node
## n39 vehicles: one police chase with numbers (dev; headless for the table, windowed with
## --write-movie for a film). The free-roam World at the drive start, Rivet seated in the parked
## sedan, the escape driver (CarEscapeDriver: a seeded stick that drives like a person getting
## away) and the wanted level raised to --chase-heat at second 1, as a witnessed kill does; with
## --chase-hold=on it is raised again whenever it drops (the cruisers' catching, not the escape,
## is measured). Ends at --chase-seconds, or 2 s after the chase is decided. Writes gtai.n39-chase/1
## (CarChaseTally) to --chase-out and logs it as one `chase:` line.
## Usage: node tools/dev/run.mjs project/dev/n39_vehicles/chase_probe.tscn -- --seed=3
##   --n39=on [--chase-out=<abs .json>] [--chase-seconds=60] [--chase-heat=3]
##   [--chase-hold=on] [--chase-traffic=off] [--chase-trace=on] [--chase-thin=<share 0..1>]
##   [--chase-driver=careful] (the careful profile: CarEscapeDriver.careful on BotHand `average`)
##   [--chase-calm=<s>] (n40: the heat dropped to 0 that long after it was raised; runs to the end)
##   [--chase-head-in=off] (d40 A/B: the flank on the trail, as n40, not from a side street)

const KNOWN_FLAGS: PackedStringArray = []
const WORLD: String = "res://boot/main.tscn"
const HEAT_TICK: int = 60
const AFTER_TICKS: int = 120

var _driver: CarEscapeDriver = null
var _heat: CityHeat = null
var _world: World = null
var _args: ArenaArgs = null
var _end_tick: int = 0
var _done: bool = false
var _city: CitySystem = null
var _box_was: int = 0
var _box_on: bool = false
var _box_at: Array[float] = []  # d40: the second each held box began (to film it)


func _ready() -> void:
	_args = ArenaArgs.parse()
	DriveStart.place_override = "toner_room"
	var main: Node = (load(WORLD) as PackedScene).instantiate()
	add_child(main)
	_world = main.get_node("World") as World
	var svc: VehicleService = _world.vehicles
	var city: CitySystem = null
	for sys: WorldSystem in _world.loop()._systems:
		if sys is CitySystem:
			city = sys
		if sys is CityHeat:
			_heat = sys
	_city = city
	if _args.text("--chase-traffic", "on") == "off":
		city.spawner.targets = CityTargets.street(80, 0, 0)
	var parked: VehicleBody = svc.cars.back()
	@warning_ignore("return_value_discarded")
	svc.try_enter(parked.pos)
	VehicleTrafficThin.override_share = _args.number("--chase-thin", -1.0)
	VehiclePursuitHeadIn.off = _args.text("--chase-head-in", "on") == "off"
	var seed_n: int = int(_args.number("--seed", 1.0))
	_driver = CarEscapeDriver.new(svc, city.sim, _world._ctx.rng.stream(&"escape_driver"))
	if _args.text("--chase-driver", "escape") == "careful":
		_driver.careful(BotHand.named(&"average", _world._ctx.rng.stream(&"bot_hand")))
	_driver.tally = CarChaseTally.new()
	_driver.tally.heat = func() -> int: return _heat.meter.level
	_driver.at_tick[HEAT_TICK] = _raise
	var calm_s: float = _args.number("--chase-calm", -1.0)  # n40: the heat let go at this second
	if calm_s > 0.0:
		_driver.at_tick[HEAT_TICK + roundi(calm_s * SimClock.TICK_RATE)] = func() -> void:
			_heat.meter.set_level(0)
	_driver.trace = _args.text("--chase-trace", "off") == "on"
	_world.loop().set_input(_driver)
	_end_tick = HEAT_TICK + roundi(_args.number("--chase-seconds", 60.0) * SimClock.TICK_RATE)
	Log.info(
		"chase", "seed %d, cars n39 %s, react %d" % [seed_n, CarsN39.on(), _driver.threat.react]
	)


func _physics_process(_delta: float) -> void:
	if _done or _world == null:
		return
	var tick: int = _driver.last_tick
	var tally: CarChaseTally = _driver.tally
	_box_seen(tick)
	if (
		_args.text("--chase-hold", "off") == "on"
		and tick > HEAT_TICK
		and tally.outcome == "running"
	):
		_raise()
	var decided: bool = tally.outcome != "running" and tick > tally.end_tick + AFTER_TICKS
	decided = decided and not _args.has("--chase-calm")  # n40: film the sky rising to the end
	if tick >= _end_tick or decided:
		_finish()


func _box_seen(tick: int) -> void:
	var night: VehicleNight = _world.vehicles.night
	var held: int = night.pursuit.drive_by.box_ticks if night != null else 0
	var on: bool = held > _box_was
	if on and not _box_on and _box_at.size() < 8:
		_box_at.append(snappedf(tick * SimClock.TICK_DT, 0.1))
	_box_on = on
	_box_was = held


func _raise() -> void:
	var level: int = int(_args.number("--chase-heat", 3.0))
	if _world.vehicles.driving == null or _heat.meter.level >= level:
		return
	_heat.last_seen = _world.vehicles.driving.pos
	_heat.ever_seen = true
	_heat.meter.set_level(level)


func _finish() -> void:
	_done = true
	var out: Dictionary = result()
	Log.info("chase", "chase: %s" % JSON.stringify(out))
	var path: String = _args.text("--chase-out")
	if path.is_absolute_path():
		var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
		if f == null or not f.store_string(JSON.stringify(out, " ", true) + "\n"):
			Log.error("chase", "cannot write %s" % path)
		get_tree().quit(0)


func result() -> Dictionary:
	var svc: VehicleService = _world.vehicles
	var out: Dictionary = _driver.tally.to_dict()
	out["schema"] = "gtai.n39-chase/1"
	out["seed"] = int(_args.number("--seed", 1.0))
	out["cars_n39"] = CarsN39.on()
	out["cruisers_sent"] = svc.night.pursuit.sent if svc.night != null else 0
	out["fuses_blown"] = svc.night.fuse.blown if svc.night != null else 0
	out["sim_cars_sent"] = _heat.dispatch.sent
	out["roadblocks"] = _heat.roadblock.follow.blocks if _heat.roadblock.follow != null else -1
	out["answers"] = _driver.threat.counts
	if svc.night != null:
		var pu: VehiclePursuit = svc.night.pursuit
		out["crew_out"] = pu.crew.out
		out["round_hits"] = svc.night.rounds.hits
		out["traffic_cars_end"] = _city.sim.get_counters()[SimConst.CN_CARS]
		out["stalls"] = pu.stalls
		out["pits"] = pu.drive_by.pits
		out["box_s"] = snappedf(pu.drive_by.box_ticks * SimClock.TICK_DT, 0.1)
		out["head_in"] = [pu.head_in.sent, pu.head_in.merged, pu.head_in.taken_back]
		out["head_in_ids"] = pu.head_in.ids
		out["box_at_s"] = _box_at
	out["driver"] = _args.text("--chase-driver", "escape")
	out["turns"] = _driver.nav.turns
	out["u_turns"] = _driver.nav.u_turns
	return out


func _exit_tree() -> void:
	DriveStart.place_override = ""
	VehicleTrafficThin.override_share = -1.0
	VehiclePursuitHeadIn.off = false
	if not _done and _driver != null:
		Log.info("chase", "chase: %s" % JSON.stringify(result()))
