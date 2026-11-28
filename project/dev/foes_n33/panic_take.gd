extends "res://dev/foes_n31/play_take.gd"
## Record the trial in the same gauntlet as the idle probe. Each event names its actor and frame.

const IdleProbe = preload("res://dev/foes_n33/idle_probe.gd")

var _scale: float = -1.0
var _retreating: Dictionary[int, bool] = {}
var _events: Dictionary[int, Array] = {}


func _invalid_arg(args: ArenaArgs) -> String:
	_scale = IdleProbe.read_scale(args)
	if _scale < 0.0:
		return "%s=%s" % [IdleProbe.PANIC_FLAG, args.text(IdleProbe.PANIC_FLAG)]
	return super._invalid_arg(args)


func _open_street(args: ArenaArgs) -> GauntletSession:
	var street: GauntletSession = super._open_street(args)
	if street != null:
		street.stage.arena.squad_ai.pit.roster.ranged_panic_scale = _scale
	return street


func _aim() -> void:
	super._aim()
	if not _capturing:
		return
	var arena: CombatArena = session.stage.arena
	var squad: ArenaSquad = arena.squad_ai
	for h: Fighter in arena.hostiles:
		if not h.alive() or h.archetype != _follow or not squad.minds.has(h.id):
			continue
		var mind: SquadMind = squad.minds[h.id]
		var panic: bool = mind.motion == EnemyAgent.State.PANIC
		if panic != _retreating.get(h.id, false):
			_event(h, "retreat" if panic else "regroup", mind.agent.timer)
			_retreating[h.id] = panic
		if mind.agent.shot_tick == arena.tick:
			_event(h, "round", mind.agent.timer)


func _event(h: Fighter, action: String, timer: int) -> void:
	var second: int = _written / HZ
	if not _events.has(second):
		_events[second] = []
	var row: Dictionary = {
		"actor": h.id,
		"action": action,
		"tick": session.tick(),
		"frame": _written + 1,
		"followed": _track.id,
		"timer": timer,
		"pos_m": [snappedf(h.pos.x, 0.001), snappedf(h.pos.y, 0.001)],
	}
	_events[second].append(row)


func _summary(mode: String) -> void:
	for second: int in _per_s.size():
		if _events.has(second):
			_per_s[second]["events"] = _events[second]
	super._summary(mode)
