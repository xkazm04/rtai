extends "res://dev/gauntlet/gauntlet.gd"
## n43 conductor: the gauntlet with a read-only log of every enemy attack: when it was told, when
## it was due at first, when it arrived, from where, and what Rivet did about it. Same flags, plus
## --beat-out=<abs json> (gtai.n43-beats/1; tools/squad/beats.mjs turns it into numbers).

const Log43 = preload("res://dev/squad_beat/beat_log.gd")
const Rival = preload("res://dev/squad_beat/calendar_rival.gd")
const OUT_FLAG: String = "--beat-out"
## The calendar-only conductor in place of the cast phrase (the approach that lost).
const RIVAL_FLAG: String = "--beat-rival"

var _out_path: String = ""
var _rival: bool = false
var _beats: Log43 = Log43.new()


func _invalid_arg(args: ArenaArgs) -> String:
	_out_path = args.text(OUT_FLAG)
	if not _out_path.is_absolute_path():
		return "%s=%s" % [OUT_FLAG, _out_path]
	_rival = args.has(RIVAL_FLAG)
	var rest: ArenaArgs = ArenaArgs.new()
	for flag: String in args.values:
		if flag not in [OUT_FLAG, RIVAL_FLAG]:
			rest.values[flag] = args.values[flag]
	return super._invalid_arg(rest)


func _run_headless() -> void:
	_beats.watch(session.stage.arena)
	if _rival:
		session.stage.arena.squad_ai.pit.conductor = Rival.new()
	while not waves.done and session.tick() < RUN_TICKS:
		session.step()
		_beats.observe(session.stage, run.wave)
		if pilot != null and (session.stage.arena as GauntletCombat).report_bot_freeze():
			break
	_write_beats()
	super._run_headless()


func _write_beats() -> void:
	var file: FileAccess = FileAccess.open(_out_path, FileAccess.WRITE)
	var out: Dictionary = _beats.to_dict()
	out["seed"] = run.seed
	out["waves"] = run.wave
	out["ticks"] = session.tick()
	out["alive"] = run.alive
	if file == null or not file.store_string(JSON.stringify(out) + "\n"):
		Log.error("beats", "cannot write %s" % _out_path)
		return
	file.close()
	Log.info("beats", "wrote %s" % _out_path)
