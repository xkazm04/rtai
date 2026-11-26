extends RefCounted
## n32 foes (b2): cover re-picks of ranged squad members, read-only. A re-pick is a new cover spot
## taken (SquadCoverHold.spot changes to another finite spot; legacy and sticky alike); `reasons`
## counts the events that ended a sticky hold. Per cop-second over all ranged foe-ticks.

var ticks: int = 0
var repicks: int = 0
var reasons: Dictionary[String, int] = {}
var _spot: Dictionary[int, Vector2] = {}
var _events: Dictionary[int, int] = {}


func observe(stage: ArenaStage) -> void:
	var squad: ArenaSquad = stage.arena.squad_ai
	if squad == null:
		return
	for id: int in squad.minds:
		var mind: SquadMind = squad.minds[id]
		if mind.agent.melee() or not mind.agent.alive():
			continue
		ticks += 1
		var hold: SquadCoverHold = mind._hold
		var was: Vector2 = _spot.get(id, Vector2.INF)
		if hold.held() and hold.spot != was:
			repicks += int(was.is_finite())
			_spot[id] = hold.spot
		if hold.events != _events.get(id, 0):
			reasons[String(hold.last)] = reasons.get(String(hold.last), 0) + 1
			_events[id] = hold.events


func to_dict() -> Dictionary:
	var seconds: float = ticks * SimClock.TICK_DT
	return {
		"cop_seconds": snappedf(seconds, 0.01),
		"repicks": repicks,
		"per_cop_s": snappedf(repicks / seconds, 0.001) if seconds > 0.0 else 0.0,
		"reasons": reasons,
	}
