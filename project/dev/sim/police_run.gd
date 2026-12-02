extends Node
## wk 04 AI-07: a headless police run in the sandbox city (police_run_episode.gd: World +
## CitySystem + CityHeat, the heat forced at A on tick 180, then Rivet on a scripted route away from
## A, on foot or in a car; police_run_tally.gd reads every step). Writes <out> (gtai.police-run/1,
## no wall clock: the same seed twice gives the same file; native and reference differ only in
## `backend`). Aggregate many with tools/police/police_run.mjs.
## Usage: godot --headless --path project res://dev/sim/police_run.tscn -- --out=<abs .json>
##   [--mode=foot|car] [--heat=1|2|3] [--seed=1] [--seconds=90] [--backend=native|ref]

const KNOWN_FLAGS: PackedStringArray = [
	"--out", "--mode", "--heat", "--seed", "--seconds", "--backend", "--cop-fire"
]
const Episode = preload("res://dev/sim/police_run_episode.gd")

var _out: String = ""
var _car: bool = false
var _level: int = 1
var _seed: int = 1
var _seconds: float = 90.0
var _native: bool = true


func _ready() -> void:
	if not _parse_args():
		get_tree().quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	var ep: Episode = Episode.new(_seed, _car, _level, _native)
	var out: Dictionary = ep.run(Episode.HEAT_AT + roundi(_seconds * SimClock.TICK_RATE))
	get_tree().quit(0 if write(_out, out) else 1)


static func write(path: String, out: Dictionary) -> bool:
	var dir_error: Error = DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE) if dir_error == OK else null
	if f == null or not f.store_string(JSON.stringify(out, " ", false) + "\n"):
		Log.error("police_run", "cannot write %s" % path)
		return false
	f.close()
	Log.info("police_run", "wrote %s" % path)
	return true


func _parse_args() -> bool:
	var a: ArenaArgs = ArenaArgs.parse()
	for flag: String in a.values:
		if not KNOWN_FLAGS.has(flag):
			return _bad(flag)
	_out = a.text("--out")
	var mode: String = a.text("--mode", "foot")
	var backend: String = a.text("--backend", "native")
	_car = mode == "car"
	_native = backend == "native"
	_level = int(a.number("--heat", 1.0))
	_seed = int(a.number("--seed", 1.0))
	_seconds = maxf(1.0, a.number("--seconds", 90.0))
	if not mode in ["foot", "car"] or not backend in ["native", "ref"] or _level < 1 or _level > 3:
		return _bad("--mode/--backend/--heat")
	if not _out.is_absolute_path():
		return _bad("--out=<abs .json>")
	return true


func _bad(what: String) -> bool:
	printerr("police_run: unknown or invalid argument %s" % what)
	return false
