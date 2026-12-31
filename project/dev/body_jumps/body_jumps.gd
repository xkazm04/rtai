extends Node
## n45 body-jumps (dev; runs without a window): street fights with rockets and cars, or police
## chases in the city, one seed after the other in one engine, and every body on the ground watched
## each tick for a jump or a slide of its drawing (JumpWatch). One JSON: a row for each, the bodies
## seen, and the sim's hash each second, so that two runs can be told to have gone the same way.
## Usage: node tools/dev/run.mjs body_jumps --fixed-fps=60 -- --jumps-out=<abs .json>
##   [--jumps-take=fight|chase] [--jumps-seeds=1,2] [--jumps-seconds=30] [--jumps-wave=6]
##   [--jumps-loadout=weapon_rocket_launcher[,<another>]] [--jumps-carry]; each seed with each
## n45 no-boards: `boards` is the drawing each dead man ends in (BoardWatch).
## n45 dead-stand: `rises` are the dead whose drawing went back up (RiseWatch).

const KNOWN_FLAGS: PackedStringArray = [
	"--jumps-out",
	"--jumps-take",
	"--jumps-seeds",
	"--jumps-seconds",
	"--jumps-wave",
	"--jumps-loadout",
	"--jumps-carry",
]
const SCHEMA: String = "gtai.body-jumps/1"
const FIGHT: String = "res://dev/body_jumps/jump_fight.gd"
const WANTED: int = 2

var _args: ArenaArgs
var _seeds: PackedStringArray = []
var _loads: PackedStringArray = []
var _runs: Array[Dictionary] = []
var _host: Node = null
var _scene: JumpScene = null
var _loop: SimLoop = null
var _last: int = -1
var _course: PackedStringArray = []


func _ready() -> void:
	_args = ArenaArgs.parse()
	_seeds = _args.text("--jumps-seeds", "1").split(",")
	_loads = _args.text("--jumps-loadout", "weapon_rocket_launcher").split(",")
	process_priority = 1000  # after the scene: what this frame shows
	_open.call_deferred()


func _open() -> void:
	_last = -1
	_course = []
	StreetDeadPlan.reset()
	var seed_value: int = _seed_now()
	if _args.text("--jumps-take", "fight") == "chase":
		_open_chase(seed_value)
	else:
		_open_fight(seed_value)


func _open_fight(seed_value: int) -> void:
	var fight: Node = Node.new()
	fight.set_script(load(FIGHT))
	fight.set(&"seed_value", seed_value)
	fight.set(&"first_wave", _args.text("--jumps-wave", "6").to_int())
	fight.set(&"loadout", _loads[_runs.size() % _loads.size()])
	fight.set(&"carry", _args.has("--jumps-carry"))
	_host = fight
	add_child(fight)
	var session: GauntletSession = fight.get(&"session")
	var cast: ArenaRigs = fight.get(&"cast")
	_loop = session.world.loop()
	_scene = JumpScene.new(JumpWatch.new(), session.stage, cast)
	_scene.kill_view = session.kills_hook.view if session.kills_hook != null else null
	_scene.boards.bind(_scene.kill_view)


func _open_chase(seed_value: int) -> void:
	DriveStart.place_override = "toner_room"
	var chase: JumpChase = JumpChase.new()
	var events: EventBus = EventBus.new()  # the last seed's listeners stay with its own bus
	chase.add_child(events)
	chase.start(events, Data, seed_value)
	_host = chase
	add_child(chase)
	chase.begin(WANTED)
	_loop = chase.loop()
	_scene = JumpScene.new(JumpWatch.new(), chase.stage, chase._roam.cast)
	_scene.city = chase.city
	_scene.people = chase.people()


func _process(_delta: float) -> void:
	if _scene == null:
		return
	var tick: int = _scene.stage.tick
	if tick == _last:
		return
	_last = tick
	_scene.see(tick)
	if tick >= _course.size() * SimClock.TICK_RATE:
		@warning_ignore("return_value_discarded")
		_course.append(_loop.state_hash())
	if tick >= roundi(_args.number("--jumps-seconds", 30.0) * SimClock.TICK_RATE):
		_close()


func _close() -> void:
	var watch: JumpWatch = _scene.watch
	var run: Dictionary = {"seed": _seed_now(), "bodies": watch.bodies}
	run["loadout"] = _loads[_runs.size() % _loads.size()]
	run["looks"] = watch.looks
	run["course"] = _course
	run["rows"] = watch.rows
	run["dead"] = _scene.rise.dead
	run["dropped"] = _scene.rise.dropped
	run["copies"] = _scene.rise.copies
	run["deaths"] = _scene.rise.deaths
	run["rises"] = _scene.rise.rows
	run["boards"] = _scene.boards.rows  # n45 no-boards
	_runs.append(run)
	var told: Array = [run["seed"], watch.bodies, watch.rows.size()]
	Log.info("jumps", "seed %d: %d bodies, %d jumps and slides" % told)
	var up: Array = [_scene.rise.dead, _scene.rise.copies, _scene.rise.rows.size()]
	Log.info("jumps", "%d dead and %d copies, %d back up" % up)
	_scene = null
	_loop = null
	_host.queue_free()
	if _runs.size() < _seeds.size() * _loads.size():
		_open.call_deferred()
		return
	_write()


func _seed_now() -> int:
	return _seeds[floori(float(_runs.size()) / _loads.size())].to_int()


func _write() -> void:
	var out: Dictionary = {"schema": SCHEMA, "take": _args.text("--jumps-take", "fight")}
	out["runs"] = _runs
	var f: FileAccess = FileAccess.open(_args.text("--jumps-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _exit_tree() -> void:
	DriveStart.place_override = ""
