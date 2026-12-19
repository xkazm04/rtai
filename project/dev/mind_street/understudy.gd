extends "res://dev/gauntlet/gauntlet.gd"
## Staged clarity test. Choose one ordinary group, assign start marks once at the
## opening of wave 1, then leave the actors and hits to the game. The camera, view,
## scale, movement and HUD are those of the normal gauntlet.
## Set GTAI_MIND_CAST to pair, shield or shield-front. Use --seed=11 --waves=1
## --bot=average --sky-n39=rain and --start-loadout=plasma_rifle for the pair.
## Capture from tick 279. The previous frames include the change of starting marks.

const NEEDS_WINDOW: bool = true

var _marks: FileAccess
var _sample: int = 0


class Company:
	extends GauntletComposer

	func compose(_wave: int) -> Array[StringName]:
		if OS.get_environment("GTAI_MIND_CAST").begins_with("shield"):
			return [&"robot_gunner", &"shield_robot"]
		return [&"patrol_cop", &"patrol_cop", &"patrol_cop", &"patrol_cop"]


class StageHand:
	extends GauntletTestPlayer

	var _entered: int = -1
	var _original: Array[Fighter] = []
	var _pair: bool = not OS.get_environment("GTAI_MIND_CAST").begins_with("shield")

	func sample(tick: int) -> TickInput:
		if _run.wave != 1:
			return super.sample(tick)
		var stage: CombatArena = _stage.arena
		if _entered < 0:
			_entered = tick
			var marks: Array[Vector2] = [
				Vector2(4, -0.75), Vector2(5.5, 1.0), Vector2(9, -2.0), Vector2(10.2, 1.8)
			]
			if not _pair:
				var front: bool = OS.get_environment("GTAI_MIND_CAST") == "shield-front"
				marks = [Vector2(9.5, 0), Vector2(12, 0.1 if front else -0.1)]
			for i: int in stage.hostiles.size():
				var h: Fighter = stage.hostiles[i]
				_original.append(h)
				h.pos = stage.rivet.pos + marks[i]
				h.facing = Vector2.LEFT
			Log.info("understudy", "staged %s tick %d" % [marks, tick])
		if _pair and tick >= _entered + 50:
			for i: int in 2:
				var p: Fighter = _original[i]
				if p.alive():
					var dir: Vector2 = p.pos - stage.rivet.pos
					var actions: PlayerActions = _stage.pilot.actions
					var facing: int = PlayerCommand.pack_aim(
						dir.normalized(), actions, dir.length()
					)
					if tick == _entered + 50:
						facing |= 1 << actions.bit(&"weapon_next")
					return TickInput.new(facing | (1 << actions.bit(&"fire")))
		return TickInput.new(0)


func _bot() -> GauntletPilot:
	return StageHand.new()


func _ready() -> void:
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	super._ready()


func _open_view(film: bool) -> void:
	var rules: DataTable = DataTable.open(GauntletStreet.TABLE, GauntletStreet.SCHEMA)
	var roster: DataTable = DataTable.open(EnemyRoster.TABLE, EnemyRoster.SCHEMA)
	waves._composer = Company.new(
		session.world.context().rng, rules, roster.array(roster.raw, "archetypes")
	)
	super._open_view(film)
	if not _result_path.is_empty():
		_marks = FileAccess.open(_result_path + ".pairs.jsonl", FileAccess.WRITE)
		if _marks == null:
			Log.error("understudy", "cannot open pair trace for %s" % _result_path)
			get_tree().quit(2)
			return
		@warning_ignore("return_value_discarded")
		RenderingServer.frame_post_draw.connect(_observe_pair)


func _observe_pair() -> void:
	if session == null or cast == null or not cast.rigs.is_inside_tree():
		return
	var arena: CombatArena = session.stage.arena
	var actors: Array[Dictionary] = []
	for h: Fighter in arena.hostiles:
		actors.append(_actor(h, arena))
	var row: Dictionary = {
		"frame": _sample, "tick": session.tick(), "arena": arena.tick, "actors": actors
	}
	@warning_ignore("return_value_discarded")
	_marks.store_line(JSON.stringify(row, "", false))
	_sample += 1


static func _xy(p: Vector2) -> Array[float]:
	return [p.x, p.y] if p.is_finite() else []


func _actor(h: Fighter, arena: CombatArena) -> Dictionary:
	var out: Dictionary = {
		"id": h.id, "kind": h.archetype, "pos": _xy(h.pos), "hp": h.hp, "face": _xy(h.facing)
	}
	var squad: ArenaSquad = arena.squad_ai
	if squad != null and squad.minds.has(h.id):
		var mind: SquadMind = squad.minds[h.id]
		out["vel"] = _xy(mind.agent.vel)
		out["shot_tick"] = mind.agent.shot_tick
		if squad.pit.tactics == null:
			return out
		var rally: SquadRally = squad.pit.tactics.rally
		out["ordered"] = rally.ordered(h.id)
		out["calls"] = rally.calls
		out["place"] = _xy(rally.place(h.id))
		out["caller"] = rally.call.caller
		if mind.decision != null:
			out["reason"] = SquadDecision.Why.keys()[mind.decision.why]
			out["decided"] = mind.decision.changed
	return out


func _exit_tree() -> void:
	if RenderingServer.frame_post_draw.is_connected(_observe_pair):
		RenderingServer.frame_post_draw.disconnect(_observe_pair)
	if _marks != null:
		_marks.close()
	super._exit_tree()
