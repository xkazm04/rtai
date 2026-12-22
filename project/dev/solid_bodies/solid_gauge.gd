extends "res://dev/gauntlet/gauntlet.gd"
## n44 solid: the gauntlet, with a read-only count of how Rivet and the enemies share the ground.
## Same flags, plus --solid-out=<abs json>, --solid-jobs=<style:seed,...> (played one after another
## in one process) and --solid-arms=<off,on,rival>: each job once per value. One JSON row a fight.
## --solid-ram: the bot sprints into every man on his feet (ram_pilot.gd).

const Log44 = preload("res://dev/solid_bodies/solid_log.gd")
const Ram = preload("res://dev/solid_bodies/ram_pilot.gd")
const Falls = preload("res://dev/solid_bodies/solid_falls.gd")
const Rival = preload("res://dev/solid_bodies/size_rival.gd")
const OUT_FLAG: String = "--solid-out"
const JOBS_FLAG: String = "--solid-jobs"
const ARMS_FLAG: String = "--solid-arms"
const CROWD_FLAG: String = "--solid-crowd"
const RAM_FLAG: String = "--solid-ram"
const SOLID_FLAG: String = "--solid-n44"

static var job: Dictionary[String, String] = {}
static var rival: bool = false
static var results: Array[Dictionary] = []

var _out_path: String = ""
var _crowd: Array[StringName] = []
var _seen: Log44 = Log44.new()
var _falls: Falls = Falls.new()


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
	for arm: String in args.text(ARMS_FLAG, "off,on").split(","):
		for named: String in args.text(JOBS_FLAG).split(","):
			_play(arm, named)
	var file: FileAccess = FileAccess.open(args.text(OUT_FLAG), FileAccess.WRITE)
	if file == null or not file.store_string(JSON.stringify(results) + "\n"):
		Log.error("solid", "cannot write %s" % args.text(OUT_FLAG))
	get_tree().quit(0)


func _play(arm: String, named: String) -> void:
	rival = arm == "rival"
	job = {
		"--bot-style": named.get_slice(":", 0),
		"--seed": named.get_slice(":", 1),
		SOLID_FLAG: "on" if rival else arm
	}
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
	_out_path = args.text(OUT_FLAG)
	for kind: String in args.text(CROWD_FLAG).split("+", false):
		_crowd.append(StringName(kind))
	var rest: ArenaArgs = ArenaArgs.new()
	for flag: String in args.values:
		if flag not in [OUT_FLAG, JOBS_FLAG, ARMS_FLAG, CROWD_FLAG, RAM_FLAG]:
			rest.values[flag] = args.values[flag]
	return super._invalid_arg(rest)


func _open_view(film: bool) -> void:
	_set_crowd()
	super._open_view(film)


func _set_crowd() -> void:
	if _crowd.is_empty():
		return
	var rules: DataTable = DataTable.open(GauntletStreet.TABLE, GauntletStreet.SCHEMA)
	var rows: DataTable = DataTable.open(EnemyRoster.TABLE, EnemyRoster.SCHEMA)
	waves._composer = Crowd.new(
		session.world.context().rng, rules, rows.array(rows.raw, "archetypes"), _crowd
	)


func _run_headless() -> void:
	_set_crowd()
	if rival:
		session.stage.arena.solid = Rival.new()
	if ArenaArgs.parse().has(RAM_FLAG):
		session.world.loop().set_input(Ram.new(pilot, session.stage))
	_seen.watch(session.stage)
	_falls.watch(session.stage.arena)
	while not waves.done and session.tick() < RUN_TICKS:
		session.step()
		_seen.observe()
		_falls.observe()
		if pilot != null and (session.stage.arena as GauntletCombat).report_bot_freeze():
			break
	var row: Dictionary = _seen.to_dict()
	row.merge(_falls.to_dict())
	row["arm"] = "rival" if rival else job.get(SOLID_FLAG, "as-is")
	row["style"] = job.get("--bot-style", "")
	row["seed"] = run.seed
	row["waves"] = run.wave
	row["alive"] = run.alive
	results.append(row)
	Log.info("solid", JSON.stringify(row))
	super._run_headless()
