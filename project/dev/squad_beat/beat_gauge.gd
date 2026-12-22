extends "res://dev/gauntlet/gauntlet.gd"
## n43 conductor: the gauntlet with a read-only log of every enemy attack: when it was told, when
## it was due at first, when it arrived, from where, and what Rivet did about it. Same flags, plus
## --beat-out=<abs json> (gtai.n43-beats/1; tools/squad/beats.mjs turns it into numbers) and
## --beat-crowd=<kind+kind+...>: every wave is this crowd (a steady sample, or a film).
## --beat-jobs=<style:seed,...> plays them one after another in one process, --beat-out is then a
## folder; with --beat-arms=<off,on,rival> each is played once per arm (<out>/<arm>/<style>-<seed>).
## An arm may also be rule values to try, in ticks or metres: --beat-arms=on,few=2+pin=12.

const Log43 = preload("res://dev/squad_beat/beat_log.gd")
const Trace43 = preload("res://dev/squad_beat/beat_trace.gd")
const Rival = preload("res://dev/squad_beat/calendar_rival.gd")
const OUT_FLAG: String = "--beat-out"
## The calendar-only conductor in place of the cast phrase (the approach that lost).
const RIVAL_FLAG: String = "--beat-rival"
const CROWD_FLAG: String = "--beat-crowd"
## Where everybody stood goes into the log too (beat_trace.gd).
const TRACE_FLAG: String = "--beat-trace"
const PPM_FLAG: String = "--beat-ppm"  # pixels per metre, for a film
const JOBS_FLAG: String = "--beat-jobs"
const ARMS_FLAG: String = "--beat-arms"
const TUNE_FLAG: String = "--beat-tune"
const TURNS_FLAG: String = "--turns-n44"

## The fight a batch is playing: flag -> value over the command line's ({} = no batch).
static var job: Dictionary[String, String] = {}

var _out_path: String = ""
var _rival: bool = false
var _tune: String = ""
var _crowd: Array[StringName] = []
var _beats: Log43 = Log43.new()
var _trace: Trace43 = null


class Crowd:
	extends FoeLabComposer

	func _init(
		registry: RngRegistry, rules: DataTable, rows: Array, who: Array[StringName] = []
	) -> void:
		super(registry, rules, rows)
		roster = who


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	if not args.has(JOBS_FLAG) or not job.is_empty():
		super._ready()
		return
	for arm: String in args.text(ARMS_FLAG, "as-is").split(","):
		for named: String in args.text(JOBS_FLAG).split(","):
			_play(args.text(OUT_FLAG), arm, named)
	get_tree().quit(0)


func _play(folder: String, arm: String, named: String) -> void:
	var out: String = "%s/%s/%s.json" % [folder, arm, named.replace(":", "-")]
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	job = {"--bot-style": named.get_slice(":", 0), "--seed": named.get_slice(":", 1), OUT_FLAG: out}
	if arm != "as-is":
		job[SquadConductor.FLAG] = "off" if arm == "off" else "on"
	# n44: "turns" = with the lane, "turns-gunner" and "turns-winch" = one half of it
	job[TURNS_FLAG] = (
		"off" if not arm.begins_with("turns") else arm.trim_prefix("turns").trim_prefix("-")
	)
	job[TURNS_FLAG] = "on" if job[TURNS_FLAG].is_empty() else job[TURNS_FLAG]
	if arm == "rival":
		job[RIVAL_FLAG] = ""
	if arm.contains("="):
		job[TUNE_FLAG] = arm
	var line: PackedStringArray = OS.get_cmdline_user_args()
	for flag: String in job:
		@warning_ignore("return_value_discarded")
		line.append("%s=%s" % [flag, job[flag]])
	LaunchArgs.parse(line)
	var fight: Node = (load(scene_file_path) as PackedScene).instantiate()
	add_child(fight)
	fight.queue_free()
	job = {}


func _invalid_arg(args: ArenaArgs) -> String:
	args.values.merge(job, true)
	@warning_ignore("return_value_discarded")
	args.values.erase(JOBS_FLAG)
	@warning_ignore("return_value_discarded")
	args.values.erase(ARMS_FLAG)
	_out_path = args.text(OUT_FLAG)
	for kind: String in args.text(CROWD_FLAG).split("+", false):
		_crowd.append(StringName(kind))
	if args.has(OUT_FLAG) and not _out_path.is_absolute_path():
		return "%s=%s" % [OUT_FLAG, _out_path]
	camera_ppm = args.text(PPM_FLAG, str(camera_ppm)).to_float()
	_rival = args.has(RIVAL_FLAG)
	_tune = args.text(TUNE_FLAG)
	_trace = Trace43.new() if args.has(TRACE_FLAG) else null
	var rest: ArenaArgs = ArenaArgs.new()
	for flag: String in args.values:
		if flag not in [OUT_FLAG, RIVAL_FLAG, CROWD_FLAG, TRACE_FLAG, PPM_FLAG, TUNE_FLAG]:
			rest.values[flag] = args.values[flag]
	return super._invalid_arg(rest)


func _open_view(film: bool) -> void:
	_set_crowd()
	super._open_view(film)


func _set_crowd() -> void:
	if _rival:
		session.stage.arena.squad_ai.pit.conductor = Rival.new()
	if not _tune.is_empty():
		var tried: ConductorRules = ConductorRules.from_table(
			DataTable.open(ConductorRules.TABLE, ConductorRules.SCHEMA)
		)
		for pair: String in _tune.split("+"):
			var to: float = pair.get_slice("=", 1).to_float()
			var named: String = pair.get_slice("=", 0)
			tried.set(named, int(to) if tried.get(named) is int else to)
		session.stage.arena.squad_ai.pit.conductor.rules = tried
	if _crowd.is_empty():
		return
	var rules: DataTable = DataTable.open(GauntletStreet.TABLE, GauntletStreet.SCHEMA)
	var rows: DataTable = DataTable.open(EnemyRoster.TABLE, EnemyRoster.SCHEMA)
	waves._composer = Crowd.new(
		session.world.context().rng, rules, rows.array(rows.raw, "archetypes"), _crowd
	)


func _run_headless() -> void:
	_set_crowd()
	_beats.watch(session.stage.arena)
	while not waves.done and session.tick() < RUN_TICKS:
		session.step()
		_beats.observe(session.stage, run.wave)
		if _trace != null:
			_trace.observe(session.stage.arena)
		if pilot != null and (session.stage.arena as GauntletCombat).report_bot_freeze():
			break
	_write_beats()
	super._run_headless()


func _write_beats() -> void:
	if _out_path.is_empty():
		return
	var file: FileAccess = FileAccess.open(_out_path, FileAccess.WRITE)
	var out: Dictionary = _beats.to_dict()
	out["seed"] = run.seed
	out["waves"] = run.wave
	out["ticks"] = session.tick()
	out["alive"] = run.alive
	if _trace != null:
		out["trace"] = _trace.rows
	if file == null or not file.store_string(JSON.stringify(out) + "\n"):
		Log.error("beats", "cannot write %s" % _out_path)
		return
	file.close()
	Log.info("beats", "wrote %s" % _out_path)
