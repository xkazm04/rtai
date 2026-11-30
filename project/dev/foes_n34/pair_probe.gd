extends "res://dev/gauntlet/gauntlet.gd"
## n34 foes F2: the gauntlet with a read-only SWAT pair observer after every headless tick.
## --pair-out=<abs json> (gtai.foes-pair/1): living SWAT ticks, ticks classed `flank` by n33's
## KindClass (motion FLANK while moving, after flee/tell/fire/cover), and every mover leg (the
## pair's run_tick from start_run to clear_run) with its length, start-to-goal metres and
## whether it ended within 1 m of its goal; `classes`: every squad kind's KindClass ticks (F1's
## close+back share). The run itself is unchanged.

const KindClass = preload("res://dev/foes_n33/kind_class.gd")
const OUT_FLAG: String = "--pair-out"

var _out: String = ""
var _alive: int = 0
var _flank: int = 0
var _legs: Array[Dictionary] = []
var _classes: Dictionary[String, Dictionary] = {}
var _open: Dictionary[FoeSigPairGait, Dictionary] = {}
var _prev_pos: Dictionary[int, Vector2] = {}
var _prev_state: Dictionary[int, EnemyAgent.State] = {}


func _invalid_arg(args: ArenaArgs) -> String:
	var rest: ArenaArgs = ArenaArgs.new()
	for flag: String in args.values:
		if flag != OUT_FLAG:
			rest.values[flag] = args.values[flag]
	_out = args.text(OUT_FLAG)
	if not _out.is_absolute_path():
		return "%s=%s" % [OUT_FLAG, _out]
	return super._invalid_arg(rest)


func _run_headless() -> void:
	while not waves.done and session.tick() < RUN_TICKS:
		session.step()
		_observe(session.stage.arena)
		if pilot != null and (session.stage.arena as GauntletCombat).report_bot_freeze():
			_result_path = ""
			break
	_write()
	var written: bool = _finish()
	get_tree().quit(0 if waves.done and written else 1)


func _observe(arena: CombatArena) -> void:
	var squad: ArenaSquad = arena.squad_ai
	var tick: int = arena.tick
	var seen: Dictionary[FoeSigPairGait, bool] = {}
	for h: Fighter in arena.hostiles:
		if not h.alive() or not squad.owns(h):
			continue
		var mind: SquadMind = squad.minds.get(h.id)
		if mind == null:
			continue
		var before: EnemyAgent.State = _prev_state.get(h.id, mind.agent.state)
		var step: Vector2 = h.pos - _prev_pos.get(h.id, h.pos)
		_prev_pos[h.id] = h.pos
		_prev_state[h.id] = mind.agent.state
		var rel: bool = KindClass.released(mind, h, tick, before)
		var cls: String = KindClass.classify(mind, h, rel, step, squad.pit.rivet_pos)
		var row: Dictionary = _classes.get(String(h.archetype), {})
		var had: int = row.get(cls, 0)
		row[cls] = had + 1
		_classes[String(h.archetype)] = row
		if h.archetype != &"swat":
			continue
		_alive += 1
		if cls == "flank":
			_flank += 1
		var gait: FoeSigPairGait = mind.agent.gait as FoeSigPairGait
		if gait != null and gait.lead == null:
			seen[gait] = true
			_leg(gait, tick, squad.pit)
	for gait: FoeSigPairGait in _open.keys():
		if not seen.has(gait):
			_close(gait, tick, false)


func _leg(gait: FoeSigPairGait, tick: int, pit: EnemyPit) -> void:
	var open: Dictionary = _open.get(gait, {})
	if not open.is_empty() and open["run"] != gait.run_tick:
		_close(gait, tick, false)
		open = {}
	if open.is_empty() and gait.run_tick != FoeGait.NEVER:
		var mover: EnemyAgent = _runner(gait, pit)
		var from: Vector2 = mover.pos if mover != null else Vector2.ZERO
		_open[gait] = {
			"run": gait.run_tick,
			"goal": gait.flank,
			"from": from,
			"mover": mover,
			"wave": run.wave,
			"rivet": pit.rivet_pos
		}
	elif not open.is_empty():
		var mover: EnemyAgent = open["mover"]
		var goal: Vector2 = open["goal"]
		if mover != null and mover.pos.distance_to(goal) <= 1.0:
			open["arrived"] = true


func _runner(gait: FoeSigPairGait, pit: EnemyPit) -> EnemyAgent:
	for e: EnemyAgent in pit.agents:
		if e.gait == gait or (e.gait is FoeSigPairGait and (e.gait as FoeSigPairGait).lead == gait):
			if e.run_k != 1.0:
				return e
	return null


func _close(gait: FoeSigPairGait, tick: int, _dead: bool) -> void:
	var open: Dictionary = _open[gait]
	@warning_ignore("return_value_discarded")
	_open.erase(gait)
	var goal: Vector2 = open["goal"]
	var from: Vector2 = open["from"]
	var start: int = open["run"]
	_legs.append(
		{
			"wave": open["wave"],
			"start": open["run"],
			"ticks": tick - start,
			"goal_m": from.distance_to(goal) if goal.is_finite() else -1.0,
			"arrived": open.get("arrived", false)
		}
	)


func _write() -> void:
	var out: Dictionary = {
		"schema": "gtai.foes-pair/1",
		"seed": run.seed,
		"alive": _alive,
		"flank": _flank,
		"legs": _legs,
		"classes": _classes
	}
	var dir_error: Error = DirAccess.make_dir_recursive_absolute(_out.get_base_dir())
	var file: FileAccess = FileAccess.open(_out, FileAccess.WRITE) if dir_error == OK else null
	if file == null or not file.store_string(JSON.stringify(out, "  ", true) + "\n"):
		Log.error("foes-pair", "cannot write %s" % _out)
		return
	file.close()
