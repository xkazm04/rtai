extends "res://dev/gauntlet/gauntlet.gd"
## n39 squad: the gauntlet with the read-only group gauge after every headless tick. Same flags,
## plus --gauge-out=<abs json> (gtai.n39-squad-gauge/1), --turtle[=stand] (TurtlePilot; `turtle`
## in the json is the gauge over its ticks), --gauge-trace (a log line of positions each 0.5 s).

const Tally = preload("res://dev/n39_squad/gauge_tally.gd")
const Turtle = preload("res://dev/n39_squad/turtle_pilot.gd")
const Behind = preload("res://dev/n40_squad/gauge_behind.gd")
const Flight = preload("res://dev/n39_squad/gauge_flight.gd")
const OUT_FLAG: String = "--gauge-out"
const TURTLE_FLAG: String = "--turtle"
const TRACE_FLAG: String = "--gauge-trace"
## --gauge-timing[=<ms>]: a log line for every game step slower than <ms> (default 8).
const TIMING_FLAG: String = "--gauge-timing"

var _out_path: String = ""
var _tally: Tally = Tally.new()
var _behind: Behind = Behind.new()
var _stood: Tally = Tally.new()
var _flight: Flight = Flight.new()  # round 4: rounds that cross a mate in flight, per weapon
var _turtle: bool = false
var _stand: bool = false
var _trace: bool = false
var _slow_ms: float = 0.0
var _kills: int = 0


func _invalid_arg(args: ArenaArgs) -> String:
	_out_path = args.text(OUT_FLAG)
	if args.has(OUT_FLAG) and not _out_path.is_absolute_path():
		return "%s=%s" % [OUT_FLAG, _out_path]
	var rest: ArenaArgs = ArenaArgs.new()
	for flag: String in args.values:
		if flag == TURTLE_FLAG:
			_turtle = true
			_stand = args.text(TURTLE_FLAG) == "stand"
		elif flag == TRACE_FLAG:
			_trace = true
		elif flag == TIMING_FLAG:
			_slow_ms = maxf(args.text(TIMING_FLAG).to_float(), 0.0)
			_slow_ms = _slow_ms if _slow_ms > 0.0 else 8.0
		elif flag != OUT_FLAG:
			rest.values[flag] = args.values[flag]
	return super._invalid_arg(rest)


func _run_headless() -> void:
	while not waves.done and session.tick() < RUN_TICKS:
		var t0: int = Time.get_ticks_usec()
		session.step()
		var ms: float = (Time.get_ticks_usec() - t0) / 1000.0
		if _slow_ms > 0.0 and ms > _slow_ms:
			Log.info("gauge-timing", "tick %d step %.1f ms" % [session.tick(), ms])
		if _slow_ms > 0.0 and session.stage.arena.kills > _kills:
			_kills = session.stage.arena.kills
			Log.info("gauge-timing", "tick %d kill %d" % [session.tick(), _kills])
		_tally.observe(session.stage)
		_flight.observe(session.stage.arena)
		if _trace and session.tick() % 30 == 0:
			_trace_line(session.stage.arena)
		if pilot is Turtle and (pilot as Turtle).turtling:
			_stood.observe(session.stage)
			_behind.observe(session.stage.arena)
		if pilot != null and (session.stage.arena as GauntletCombat).report_bot_freeze():
			break
	_write_gauge()
	super._run_headless()


func _trace_line(arena: CombatArena) -> void:
	var parts: PackedStringArray = PackedStringArray()
	for foe: Fighter in arena.hostiles:
		if foe.alive():
			var out: Vector2 = foe.pos - arena.rivet.pos
			var mark: String = String(foe.archetype).left(2)
			@warning_ignore("return_value_discarded")
			parts.append("%s%d,%d" % [mark, roundi(out.x), roundi(foe.pos.y)])
	var at: Vector2 = arena.rivet.pos
	Log.info("trace", "%d R%d,%d %s" % [arena.tick, roundi(at.x), roundi(at.y), " ".join(parts)])


func _bot() -> GauntletPilot:
	if not _turtle:
		return super._bot()
	var turtle: Turtle = Turtle.new()
	turtle.stand = _stand
	return turtle


func _write_gauge() -> void:
	if _out_path.is_empty():
		return
	var dir_error: Error = DirAccess.make_dir_recursive_absolute(_out_path.get_base_dir())
	var file: FileAccess = FileAccess.open(_out_path, FileAccess.WRITE) if dir_error == OK else null
	var out: Dictionary = _tally.to_dict()
	out["seed"] = run.seed
	var tactics: SquadTactics = session.stage.arena.squad_ai.pit.tactics
	out["squad"] = tactics.counts() if tactics != null else {}
	out["flight"] = _flight.to_dict()
	if _turtle:
		out["turtle"] = _stood.to_dict()
		out["turtle_behind"] = _behind.to_dict()
	out["waves"] = run.wave
	out["tick"] = session.tick()
	if file == null or not file.store_string(JSON.stringify(out, "  ", true) + "\n"):
		Log.error("squad-gauge", "cannot write %s" % _out_path)
		return
	file.close()
	Log.info("squad-gauge", "wrote %s" % _out_path)
