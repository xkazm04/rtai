extends "res://dev/tell_reader/flat_census.gd"
## n45 small-faults: the flat census's fights, and the tick and place of every round a man fires
## while he is drawn lying down: where to point a film (tools/film/take.mjs --unit=tick).
##   node tools/dev/run.mjs project/dev/small_faults/slam_look.tscn --bot=average --flat-seeds=1-6

var _watch: FootWatch = null
var _seen: int = 0
var _at: int = -1


func _process(_delta: float) -> void:
	super._process(SimClock.TICK_DT)
	if session == null or session.stage == null or session.stage.arena.squad_ai == null:
		return
	var arena: CombatArena = session.stage.arena
	if arena.tick == _at:
		return
	_at = arena.tick
	if _watch == null:
		_watch = FootWatch.new(arena)
	_watch.step()
	if _watch.shots_flat == _seen:
		return
	_seen = _watch.shots_flat
	for h: Fighter in arena.hostiles:
		var mind: SquadMind = arena.squad_ai.minds.get(h.id)
		if mind != null and mind.agent.shot_tick == arena.tick:
			var told: Array = [h.archetype, h.id, _at, h.pos, arena.rivet.pos]
			Log.info("flat", "lying shot: %s %d tick %d at %s, Rivet %s" % told)
