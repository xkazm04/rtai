extends "res://dev/gauntlet/gauntlet.gd"
## n33 foes: the gauntlet with a read-only observer after every headless tick. Same flags as
## dev/foes_n31/waiting_probe, plus --kinds-out=<abs json>: per enemy kind, what its living
## members do each tick (gtai.foes-kinds/1), and --tracks-out=<abs json>: every foe and Rivet
## every 6 ticks (gtai.foes-tracks/1). Both are written before the run result; the run is unchanged.

const Tally = preload("res://dev/foes_n33/kind_tally.gd")
const KINDS_FLAG: String = "--kinds-out"
const TRACKS_FLAG: String = "--tracks-out"
const KNOWN: PackedStringArray = [
	"--seed",
	"--bot",
	"--pick",
	"--waves",
	"--result",
	"--controls",
	"--pick-view",
	"--bot-salt",
	"--pick-filter",
	"--wave-timeout",
	"--kinds-out",
	"--tracks-out",
	"--foe-fire",
	"--foe-moves",
	"--foe-cover",
	"--foe-shooters",
	"--foe-sig",
	"--foe-gun-damage",
	"--foe-press",
	"--foe-wall",
	"--foe-flank",
	"--stalk",
	"--stalk-s"
]
const GAME_FLAGS: PackedStringArray = [
	"--foe-fire",
	"--foe-moves",
	"--foe-cover",
	"--foe-shooters",
	"--foe-gun-damage",
	"--foe-sig",
	"--foe-press",
	"--foe-wall",
	"--foe-flank",
]
const OUT_FLAGS: PackedStringArray = ["--kinds-out", "--tracks-out"]
const STALK_DEFAULT_S: String = "75"

var _kinds_path: String = ""
var _tracks_path: String = ""
var _tally: Tally
var _stalk: KindStalk


func _invalid_arg(args: ArenaArgs) -> String:
	var rest: ArenaArgs = ArenaArgs.new()
	for flag: String in args.values:
		if GAME_FLAGS.has(flag) and not TakeArgs.valid(flag, args.text(flag)):
			return "%s=%s" % [flag, args.text(flag)]
		if OUT_FLAGS.has(flag) and not args.text(flag).is_absolute_path():
			return "%s=%s" % [flag, args.text(flag)]
		if flag == "--stalk-s" and not args.text(flag).is_valid_float():
			return "%s=%s" % [flag, args.text(flag)]
		if not OUT_FLAGS.has(flag) and not GAME_FLAGS.has(flag) and not flag.begins_with("--stalk"):
			rest.values[flag] = args.values[flag]
	_kinds_path = args.text(KINDS_FLAG)
	_tracks_path = args.text(TRACKS_FLAG)
	if args.has("--stalk"):
		_stalk = KindStalk.new(args.text("--stalk-s", STALK_DEFAULT_S).to_float())
	return super._invalid_arg(rest)


func _bot() -> GauntletPilot:
	return StalkPilot.new() if _stalk != null else super._bot()


func _stalk_over() -> bool:
	var stalker: StalkPilot = pilot as StalkPilot
	if _stalk == null or stalker == null:
		return false
	return _stalk.feed(stalker, session.stage.arena, session.tick())


func _run_headless() -> void:
	_tally = Tally.new(run, not _tracks_path.is_empty())
	var arena: CombatArena = session.stage.arena
	var links: Array[Error] = [arena.struck.connect(_tally.on_struck)]
	links.append(arena.kill_landed.connect(_tally.on_kill_landed))
	links.append(Events.actor_killed.connect(_tally.on_killed))
	if links.count(OK) != links.size():
		Log.error("foes-kinds", "cannot listen to the arena")
	# The parent's loop, observed after each step; a freeze ends the run the way it does there.
	while not waves.done and session.tick() < RUN_TICKS:
		session.step()
		_tally.observe(session.stage)
		if pilot != null and (session.stage.arena as GauntletCombat).report_bot_freeze():
			_result_path = ""
			_end_run(false)
			return
		if _stalk_over():
			_end_run(true)
			return
	_write_all()
	super._run_headless()


func _end_run(window_over: bool) -> void:
	_write_all()
	var written: bool = _finish()
	get_tree().quit(0 if written and (window_over or waves.done) else 1)


func _write_all() -> void:
	Events.actor_killed.disconnect(_tally.on_killed)
	_write(_kinds_path, _tally.to_dict())
	if not _tracks_path.is_empty():
		_write(_tracks_path, _tally.tracks.to_dict(run, _tally.track_foes()))


func _write(path: String, out: Dictionary) -> void:
	if path.is_empty():
		return
	var dir_error: Error = DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE) if dir_error == OK else null
	if file == null or not file.store_string(JSON.stringify(out, "", false) + "\n"):
		Log.error("foes-kinds", "cannot write %s" % path)
		return
	file.close()
	Log.info("foes-kinds", "wrote %s" % path)
