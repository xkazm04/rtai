extends "res://dev/foes_n31/play_take.gd"
## n33 foes b50: the war machine's WINDUP windows of a play_take run. Headless: step to the wave's
## first spawn, then through --take-s seconds more (a take starts 1 s before the spawn), grouping
## every WINDUP tick of every war machine into one window per attack. Product code is only read.

const GROUP: StringName = &"war_machine"

var _open: Dictionary[int, Dictionary] = {}
var _windows: Array[Dictionary] = []


func _run_headless() -> void:
	while not waves.done and session.tick() < RUN_TICKS and run.wave < _wave:
		session.step()
		_note_spawn()
	var end: int = session.tick() + _frames_total + 120
	while not waves.done and run.wave <= _wave and session.tick() < end:
		session.step()
		_watch(session.stage.arena)
	for id: int in _open.keys():
		_close(id)
	_result_path = ""
	Log.info("ring-ticks", JSON.stringify({"spawn_tick": _spawn_tick, "windows": _windows}))
	_summary("scout")
	@warning_ignore("return_value_discarded")
	_finish()
	get_tree().quit(0 if _spawn_tick >= 0 else 1)


func _watch(arena: CombatArena) -> void:
	var squad: ArenaSquad = arena.squad_ai
	if squad == null:
		return
	for h: Fighter in arena.hostiles:
		if h.archetype != GROUP or not squad.minds.has(h.id):
			continue
		var mind: SquadMind = squad.minds[h.id]
		var walker: FoeWalker = mind.walker
		var winding: bool = h.alive() and mind.agent.state == EnemyAgent.State.WINDUP
		if not winding:
			if _open.has(h.id):
				_close(h.id)
			continue
		var radius: float = walker.ring_radius(mind.agent)
		var row: Dictionary = {
			"tick": arena.tick,
			"attack": String(walker.attack.id),
			"melee": walker.attack.melee,
			"radius_m": snappedf(radius, 0.001),
			"machine": [snappedf(h.pos.x, 0.01), snappedf(h.pos.y, 0.01)],
			"rivet": [snappedf(arena.rivet.pos.x, 0.01), snappedf(arena.rivet.pos.y, 0.01)],
			"dist_m": snappedf(h.pos.distance_to(arena.rivet.pos), 0.01),
			"landing": [snappedf(walker.landing.x, 0.01), snappedf(walker.landing.y, 0.01)],
		}
		if not _open.has(h.id):
			_open[h.id] = {"id": h.id, "start_tick": arena.tick}
		var win: Dictionary = _open[h.id]
		win["end_tick"] = arena.tick
		win["last"] = row


func _close(id: int) -> void:
	var win: Dictionary = _open[id]
	@warning_ignore("return_value_discarded")
	_open.erase(id)
	_windows.append(win)
