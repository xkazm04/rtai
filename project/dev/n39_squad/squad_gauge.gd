extends "res://dev/gauntlet/gauntlet.gd"
## n39 squad: the gauntlet with the read-only group gauge after every headless tick. Same flags,
## plus --gauge-out=<abs json> (gtai.n39-squad-gauge/1). The run itself is unchanged.

const Tally = preload("res://dev/n39_squad/gauge_tally.gd")
const OUT_FLAG: String = "--gauge-out"

var _out_path: String = ""
var _tally: Tally = Tally.new()


func _invalid_arg(args: ArenaArgs) -> String:
	_out_path = args.text(OUT_FLAG)
	if args.has(OUT_FLAG) and not _out_path.is_absolute_path():
		return "%s=%s" % [OUT_FLAG, _out_path]
	var rest: ArenaArgs = ArenaArgs.new()
	for flag: String in args.values:
		if flag != OUT_FLAG:
			rest.values[flag] = args.values[flag]
	return super._invalid_arg(rest)


func _run_headless() -> void:
	while not waves.done and session.tick() < RUN_TICKS:
		session.step()
		_tally.observe(session.stage)
		if pilot != null and (session.stage.arena as GauntletCombat).report_bot_freeze():
			break
	_write_gauge()
	super._run_headless()


func _write_gauge() -> void:
	if _out_path.is_empty():
		return
	var dir_error: Error = DirAccess.make_dir_recursive_absolute(_out_path.get_base_dir())
	var file: FileAccess = FileAccess.open(_out_path, FileAccess.WRITE) if dir_error == OK else null
	var out: Dictionary = _tally.to_dict()
	out["seed"] = run.seed
	out["waves"] = run.wave
	out["tick"] = session.tick()
	if file == null or not file.store_string(JSON.stringify(out, "  ", true) + "\n"):
		Log.error("squad-gauge", "cannot write %s" % _out_path)
		return
	file.close()
	Log.info("squad-gauge", "wrote %s" % _out_path)
