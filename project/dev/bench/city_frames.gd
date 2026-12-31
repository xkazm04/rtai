extends Node
## The city's street for comparing two builds (tools/perf/city_ab.mjs), as street_frames is the
## gauntlet's: free roam as it launches, Rivet seated in the parked sedan at the start and driven
## by the seeded escape driver (dev/n39_vehicles). `--drive=chase` raises the wanted level at
## second 1 and holds it there while the chase runs. Headless the whole view is open all the same.
## `--drive=foot` leaves him on foot, walking a block's square. --seen=<json> counts who of the
## crowd in the picture is drawn (walker_seen.gd), --lie=<json> how the far
## ones lie (crowd_lie.gd), --swaps=<dir> who changes his drawing (crowd_swap.gd). On foot,
## --strike=<tick>,.. fells the people round him and sends him into a crowd (street_stroll.gd),
## --bodies=<tick>,.. fells some to walk away from and some to walk up to; --one-drawing=off lets
## a body change its drawing at the edge of the near ones, as before StreetDeadRest.follow();
## --cut=<tick>:<slot>,.. has --swaps cut these out too.
## --spans / --frames / --shots as in street_frames, from the first second on; --hashes=<file>
## writes the state hash of every second; --systems=<json> times the sim system by system.
## --wanted-at=<tick>:<level>,.. sets the wanted level at these ticks (hud_wanted.gd's film).
## --say-ticks: every frame and every first says its tick (DriveMarks, for long_frames.mjs).
## --enter-at=<tick>: he stands beside the car until then, so that getting in is in the frames.
## Usage: node tools/dev/run.mjs project/dev/bench/city_frames.tscn -- --drive=chase --seed=1
##   --drive-seconds=30 --drive-heat=3 --spans=<json>

const KNOWN_FLAGS: PackedStringArray = [
	"--drive",
	"--drive-seconds",
	"--drive-heat",
	"--drive-start",
	"--shots",
	"--shots-every",
	"--series",
	"--hashes",
	"--systems",
	"--seen",
	"--lie",
	"--swaps",
	"--strike",
	"--bodies",
	"--one-drawing",
	"--cut",
	"--wanted-at",
	"--say-ticks",
	"--enter-at"
]
const MAIN: String = "res://boot/main.tscn"
const BENCH_WORLD: Script = preload("res://dev/bench/bench_world.gd")
const SCREEN: Vector2i = Vector2i(1920, 1080)
const FROM_TICK: int = 60

var _args: ArenaArgs = null
var _world: BENCH_WORLD = null
var _heat: CityHeat = null
var _driver: CarEscapeDriver = null
var _hashes: PackedStringArray = PackedStringArray()
var _tick: int = -1
var _probed: bool = false
var _end: int = 0
var _marks: DriveMarks = null


func _ready() -> void:
	_args = ArenaArgs.parse()
	if DisplayServer.get_name() == "headless":
		get_window().size = SCREEN  # it opens a stamp-sized one, and the city culls by it
	DriveStart.place_override = _args.text("--drive-start", "toner_room")
	var main: Node = (load(MAIN) as PackedScene).instantiate()
	main.get_node("World").set_script(BENCH_WORLD)
	add_child(main)
	_world = main.get_node("World") as BENCH_WORLD
	if _args.has("--say-ticks"):
		_marks = DriveMarks.new(_world)
	_end = roundi(_args.number("--drive-seconds", 60.0) * SimClock.TICK_RATE)
	if _args.text("--drive") == "foot":
		_world.loop().set_input(_stroll())
	elif not _args.has("--enter-at"):
		_seat()
	if _args.has("--systems"):
		_world.time_systems()


func _stroll() -> StreetStroll:
	var walk: StreetStroll = StreetStroll.new()
	for t: String in _args.text("--strike").split(",", false):
		walk.strikes.append(t.to_int())
	for t: String in _args.text("--bodies").split(",", false):
		walk.bodies.append(t.to_int())
	walk.turn = _world.context().rng.master_seed()
	for sys: WorldSystem in _world.loop()._systems:
		walk.city = sys as CitySystem if sys is CitySystem else walk.city
	return walk


func _seat() -> void:
	var svc: VehicleService = _world.vehicles
	var city: CitySystem = null
	for sys: WorldSystem in _world.loop()._systems:
		city = sys as CitySystem if sys is CitySystem else city
		_heat = sys as CityHeat if sys is CityHeat else _heat
	var parked: VehicleBody = svc.cars.back()
	@warning_ignore("return_value_discarded")
	svc.try_enter(parked.pos)
	_driver = CarEscapeDriver.new(svc, city.sim, _world.context().rng.stream(&"escape_driver"))
	_driver.tally = CarChaseTally.new()
	_driver.tally.heat = func() -> int: return _heat.meter.level
	_world.loop().set_input(_driver)


func _process(_delta: float) -> void:
	var now: int = _world.context().clock.tick()
	if now == _tick:
		return  # the loading screen, or a held frame
	_tick = now
	if _marks != null:
		_marks.look(now)
	if now == int(_args.number("--enter-at", -1.0)):
		_seat()
	if now >= FROM_TICK and not _probed:
		_probed = true
		_probe()
	if (
		_args.text("--drive") == "chase"
		and now >= FROM_TICK
		and _driver != null
		and _driver.tally.outcome == "running"
	):
		_chase()
	if _args.has("--wanted-at") and _heat != null:
		_wanted_at(now)
	if _args.has("--hashes") and now % SimClock.TICK_RATE == 0:
		@warning_ignore("return_value_discarded")
		_hashes.append("%d %s" % [now, _world.loop().state_hash()])
	if now >= _end:
		_finish()


func _wanted_at(now: int) -> void:
	for pair: String in _args.text("--wanted-at").split(",", false):
		if pair.get_slice(":", 0).to_int() == now:
			_heat.last_seen = _world.vehicles.world.player_pos()
			_heat.ever_seen = true
			_heat.meter.set_level(pair.get_slice(":", 1).to_int())


## As a witnessed kill does; again whenever it drops, so 30 s are 30 s of chase.
func _chase() -> void:
	var level: int = roundi(_args.number("--drive-heat", 3.0))
	if _world.vehicles.driving == null or _heat.meter.level >= level:
		return
	_heat.last_seen = _world.vehicles.driving.pos
	_heat.ever_seen = true
	_heat.meter.set_level(level)


## The probes join once the game runs, so the loading screen's frames are in no mean.
func _probe() -> void:
	if _args.text("--one-drawing") == "off":
		for node: Node in find_children("*", "Node2D", true, false):
			if node is StreetDeadRest:
				(node as StreetDeadRest).follow(Callable(), Callable())
			if node is CityOcclusion:
				(node as CityOcclusion).kept_rows = func() -> PackedFloat64Array: return []
	NodeSpans.keep_series = _args.has("--series")
	NodeSpans.attach(self, _args)
	for child: Node in get_children():
		if child is NodeSpans:
			(child as NodeSpans).tick_of = func() -> int: return _tick
	if _args.has("--frames"):
		var probe: FightFrames = FightFrames.new()
		probe.out_path = _args.text("--frames")
		probe.world = _world
		add_child(probe)
	if _args.has("--seen"):
		var seen: WalkerSeen = WalkerSeen.new()
		seen.out_path = _args.text("--seen")
		seen.world = _world
		add_child(seen)
	if _args.has("--lie"):
		var lie: CrowdLie = CrowdLie.new()
		lie.out_path = _args.text("--lie")
		lie.world = _world
		add_child(lie)
	if _args.has("--swaps"):
		var swap: CrowdSwap = CrowdSwap.new()
		swap.dir = _args.text("--swaps")
		swap.asked = _args.text("--cut").split(",", false)
		swap.world = _world
		add_child(swap)
	if _args.has("--shots"):
		var shots: StreetShots = StreetShots.new()
		shots.dir = _args.text("--shots")
		shots.every = maxi(_args.text("--shots-every", "60").to_int(), 1)
		shots.tick_of = func() -> int: return _tick
		add_child(shots)


func _finish() -> void:
	set_process(false)
	if _driver == null:  # on foot
		_write("--hashes", "\n".join(_hashes) + "\n")
		get_tree().quit(0)
		return
	var car: VehicleBody = _world.vehicles.driving
	var night: VehicleNight = _world.vehicles.night
	var said: Array = [
		_driver.tally.outcome,
		car != null,
		night.pursuit.sent if night != null else 0,
		_world.loop().state_hash()
	]
	Log.info("bench", "city drive: %s, seated %s, cruisers %d, state %s" % said)
	_write("--hashes", "\n".join(_hashes) + "\n")
	_write("--systems", JSON.stringify(_world.system_rows(), "  "))
	get_tree().quit(0)


func _write(flag: String, text: String) -> void:
	if not _args.has(flag):
		return
	var f: FileAccess = FileAccess.open(_args.text(flag), FileAccess.WRITE)
	if f == null or not f.store_string(text):
		Log.error("bench", "cannot write %s" % _args.text(flag))


func _exit_tree() -> void:
	DriveStart.place_override = ""
