extends "res://dev/gauntlet/gauntlet.gd"
## n43 hunters: the gauntlet, headless, with HuntTally after every tick. The gauntlet's flags plus
##   --hunt-out=<abs json>         gtai.n43-hunt/1
##   --style-then=<style>@<tick>   the bot changes how it plays at that tick
##   --hunt-trace                  a log line of positions each half second

const Tally = preload("res://dev/squad_belief/hunt_tally.gd")
const OUT_FLAG: String = "--hunt-out"
const THEN_FLAG: String = "--style-then"
const TRACE_FLAG: String = "--hunt-trace"
const BATCH_FLAG: String = "--hunt-batch"

var _out_path: String = ""
var _tally: Tally = Tally.new()
var _then: String = ""
var _then_tick: int = -1
var _trace: bool = false


func _ready() -> void:
	super._ready()
	if session != null and _then_tick >= 0 and _then_tick <= 1:
		_switch()  # a windowed take: the style from the start


func _switch() -> void:
	if pilot is GauntletTestPlayer:
		(pilot as GauntletTestPlayer)._skill.style = BotStyle.named(_then)
		Log.info("hunt", "the bot plays %s from tick %d" % [_then, _then_tick])


func _invalid_arg(args: ArenaArgs) -> String:
	_out_path = args.text(OUT_FLAG)
	if args.has(OUT_FLAG) and not _out_path.is_absolute_path():
		return "%s=%s" % [OUT_FLAG, _out_path]
	var then: PackedStringArray = args.text(THEN_FLAG).split("@")
	if then.size() == 2:
		_then = then[0]
		_then_tick = then[1].to_int()
	_trace = args.has(TRACE_FLAG)
	var rest: ArenaArgs = ArenaArgs.new()
	for flag: String in args.values:
		if flag not in [OUT_FLAG, THEN_FLAG, TRACE_FLAG, BATCH_FLAG]:
			rest.values[flag] = args.values[flag]
	return super._invalid_arg(rest)


func _run_headless() -> void:
	while not waves.done and session.tick() < RUN_TICKS:
		if session.tick() == _then_tick:
			_switch()
		session.step()
		_tally.observe(session.stage.arena)
		if _tally.walk >= Tally.WALK_MOST:
			break
		if _trace and session.tick() % 30 == 0:
			_trace_line(session.stage.arena)
		if pilot != null and (session.stage.arena as GauntletCombat).report_bot_freeze():
			break
	_write()
	if _tally.walk >= Tally.WALK_MOST:
		get_tree().quit(0)  # the bot is wedged between two blocks; the row says so
		return
	super._run_headless()


func _trace_line(arena: CombatArena) -> void:
	var parts: PackedStringArray = PackedStringArray()
	for e: EnemyAgent in arena.squad_ai.pit.agents:
		var mark: String = "%s%d%s" % [String(e.arch.id).left(2), e.id, "+" if e.sees else "-"]
		@warning_ignore("return_value_discarded")
		parts.append("%s%.1f,%.1f%s" % [mark, e.pos.x, e.pos.y, _doing(arena, e)])
	var at: Vector2 = arena.rivet.pos
	var spot: Vector2 = Tally.believed(arena.squad_ai)
	var head: Array = [arena.tick, at.x, at.y, spot.x, spot.y, " ".join(parts)]
	Log.info("hunt", "%d R%.1f,%.1f B%.1f,%.1f %s" % head)


## /state, T with a token, S with a clear line for the round, C when he may fire.
func _doing(arena: CombatArena, e: EnemyAgent) -> String:
	var squad: ArenaSquad = arena.squad_ai
	var open: bool = squad.gaits.may_fire(squad.minds[e.id], squad.pit.tick)
	open = open and squad.pit.tactics.may_fire(e, squad.pit)
	var line: bool = SquadBonnet.sees(squad._map, squad.pit, e.pos)
	return "/%d%s%s%s" % [e.state, "T" if e.token else "", "S" if line else "", "C" if open else ""]


func _write() -> void:
	if _out_path.is_empty():
		return
	var out: Dictionary = _tally.to_dict()
	out["schema"] = "gtai.n43-hunt/1"
	out["seed"] = run.seed
	out["style"] = LaunchArgs.value("--bot-style")
	out["wave"] = run.wave
	out["alive"] = session.stage.arena.rivet.alive()
	out["tick"] = session.tick()
	out["hp"] = session.stage.arena.rivet.hp
	var dir_error: Error = DirAccess.make_dir_recursive_absolute(_out_path.get_base_dir())
	var file: FileAccess = FileAccess.open(_out_path, FileAccess.WRITE) if dir_error == OK else null
	if file == null or not file.store_string(JSON.stringify(out, "  ", true) + "\n"):
		Log.error("hunt", "cannot write %s" % _out_path)
		return
	file.close()
