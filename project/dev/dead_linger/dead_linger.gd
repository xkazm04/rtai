extends Node
## n45 dead-linger (dev; runs without a window): street fights one seed after the other in one
## engine, and every dead body watched each tick (DeadWatch): how many go inside the picture, how
## many lie in it at most. One JSON with the sim's hash of each second, so that two runs can be told
## to have gone the same way. Each seed is played once per arm of --dead-linger-n45.
## Usage: node tools/dev/run.mjs dead_linger --fixed-fps=60 -- --linger-out=<abs .json>
##   [--linger-arms=off,on] [--linger-seeds=1,2]
##   [--linger-seconds=60] [--linger-wave=1] [--linger-loadout=machine_pistol]

const KNOWN_FLAGS: PackedStringArray = [
	"--linger-out",
	"--linger-arms",
	"--linger-seeds",
	"--linger-seconds",
	"--linger-wave",
	"--linger-loadout",
]
const SCHEMA: String = "gtai.dead-linger/1"
const FIGHT: String = "res://dev/body_jumps/jump_fight.gd"
const SCREEN: Vector2i = Vector2i(1280, 720)

var _args: ArenaArgs
## "seed arm", in the order they are played.
var _plays: PackedStringArray = []
var _runs: Array[Dictionary] = []
var _fight: Node = null
var _session: GauntletSession = null
var _watch: DeadWatch = null
var _last: int = -1
var _course: PackedStringArray = []


func _ready() -> void:
	_args = ArenaArgs.parse()
	for seed_text: String in _args.text("--linger-seeds", "1").split(","):
		for arm: String in _args.text("--linger-arms", "off,on").split(","):
			@warning_ignore("return_value_discarded")
			_plays.append("%s %s" % [seed_text, arm])
	if DisplayServer.get_name() == "headless":
		get_window().size = SCREEN  # headless opens a stamp-sized one: the picture is measured
	process_priority = 1000  # after the scene: what this frame shows
	_open.call_deferred()


func _open() -> void:
	_last = -1
	_course = []
	StreetDeadPlan.reset()
	var play: PackedStringArray = _plays[_runs.size()].split(" ")
	var args: PackedStringArray = []
	for flag: String in _args.values:
		if LaunchArgs.is_known(flag):
			@warning_ignore("return_value_discarded")
			args.append("%s=%s" % [flag, _args.text(flag)])
	@warning_ignore("return_value_discarded")
	args.append("%s=%s" % [LingerDecay.FLAG, play[1]])
	LaunchArgs.parse(args)
	_fight = Node.new()
	_fight.set_script(load(FIGHT))
	_fight.set(&"seed_value", play[0].to_int())
	_fight.set(&"first_wave", _args.text("--linger-wave", "1").to_int())
	_fight.set(&"loadout", _args.text("--linger-loadout", "machine_pistol"))
	add_child(_fight)
	_session = _fight.get(&"session")
	_watch = DeadWatch.new()
	_watch.cast = _fight.get(&"cast")
	_watch.kills = _session.kills_hook.view if _session.kills_hook != null else null


func _process(_delta: float) -> void:
	if _watch == null:
		return
	var tick: int = _session.stage.tick
	if tick == _last:
		return
	_last = tick
	_watch.see(_session.stage.arena, tick)
	if tick >= _course.size() * SimClock.TICK_RATE:
		@warning_ignore("return_value_discarded")
		_course.append(_session.world.loop().state_hash())
	if tick >= roundi(_args.number("--linger-seconds", 60.0) * SimClock.TICK_RATE):
		_close()


func _close() -> void:
	var picture: Rect2 = VehicleCull.screen_m(_watch.cast.rigs, 0.0)
	var play: PackedStringArray = _plays[_runs.size()].split(" ")
	var run: Dictionary = {"seed": play[0].to_int(), "arm": play[1], "dead": _watch.dead}
	run["seconds"] = _last / float(SimClock.TICK_RATE)
	run["seen_going"] = _watch.seen_going()
	run["most_seen"] = _watch.most_seen
	run["most_seen_tick"] = _watch.most_seen_tick
	run["most"] = _watch.most
	run["picture_m"] = [snappedf(picture.size.x, 0.1), snappedf(picture.size.y, 0.1)]
	run["rows"] = _watch.rows
	run["course"] = _course
	_runs.append(run)
	var told: Array = [_plays[_runs.size() - 1], _watch.dead, _watch.rows.size(), run["seen_going"]]
	told.append_array([_watch.most_seen, _watch.most])
	Log.info("linger", "seed %s: %d dead, %d went, %d in the picture; most %d / %d" % told)
	_watch = null
	_session = null
	_fight.queue_free()
	if _runs.size() < _plays.size():
		_open.call_deferred()
		return
	_write()


func _write() -> void:
	var out: Dictionary = {"schema": SCHEMA, "runs": _runs}
	var f: FileAccess = FileAccess.open(_args.text("--linger-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)
