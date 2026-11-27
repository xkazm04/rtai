extends RefCounted
## n32 foes (b3): every cover walk of a ranged squad member, read-only. A walk is a stretch of ticks
## in motion COVER, not strafing, more than FoeGait.ARRIVED_M from its destination; a new spot
## (> SPOT_M away) starts a new walk. Its start reason: peek_return (token holder back to its hide),
## end_<hold reason> (a hold event since the last walk start), first (first cover of this cop),
## repick (was in COVER, new spot), resume (was in COVER, same spot) or redraw (came back to
## COVER from strafe / flank / engage). `bucket`: ticks waiting_cause counted cover(_short).

const SPOT_M: float = 0.5
const FIELDS: Array[String] = [
	"wave", "reason", "walked_m", "ticks", "bucket", "toward", "straight_m", "spot_rivet_m"
]


class Walk:
	extends RefCounted
	var to: Vector2 = Vector2.INF
	var reason: String = ""
	var wave: int = -1
	var ticks: int = 0
	var bucket: int = 0
	var walked: float = 0.0
	var last: Vector2 = Vector2.INF
	var toward: bool = false
	var straight: float = 0.0
	var spot_rivet: float = 0.0


## One row per walk, FIELDS order.
var walks: Array = []
var _open: Dictionary[int, Walk] = {}
var _was_cover: Dictionary[int, bool] = {}
var _seen: Dictionary[int, bool] = {}
var _events: Dictionary[int, int] = {}
var _last_to: Dictionary[int, Vector2] = {}
var _rivet: Vector2 = Vector2.ZERO
var _tick: int = 0


## `marks` maps foe id -> the cause waiting_cause counted this tick; `waves` maps id -> wave.
func observe(
	stage: ArenaStage, marks: Dictionary[int, String], waves: Dictionary[int, int]
) -> void:
	var squad: ArenaSquad = stage.arena.squad_ai
	if squad == null:
		return
	_rivet = stage.arena.rivet.pos
	_tick = stage.arena.tick
	for id: int in squad.minds:
		var mind: SquadMind = squad.minds[id]
		if mind.agent.melee():
			continue
		if not mind.agent.alive():
			_close(id)
			continue
		var mark: String = marks.get(id, "")
		var wave: int = waves.get(id, -1)
		_step(id, mind, mark, wave)
	marks.clear()


func _step(id: int, mind: SquadMind, mark: String, wave: int) -> void:
	var e: EnemyAgent = mind.agent
	var cover: bool = mind.motion == EnemyAgent.State.COVER and not mind.strafing
	var to: Vector2 = mind.destination()
	var walking: bool = (
		cover
		and not mind.mobile_goal.is_finite()
		and to.is_finite()
		and e.pos.distance_to(to) > FoeGait.ARRIVED_M
	)
	var w: Walk = _open.get(id, null)
	if not walking or (w != null and w.to.distance_to(to) > SPOT_M):
		_close(id)
		w = null
	if walking and w == null:
		w = _start(id, mind)
		_open[id] = w
	if walking:
		w.ticks += 1
		w.bucket += int(mark.begins_with("cover"))
		w.walked += e.pos.distance_to(w.last)
		w.last = e.pos
		w.wave = wave if w.wave < 0 else w.wave
	_was_cover[id] = cover
	_seen[id] = _seen.get(id, false) or cover


func _start(id: int, mind: SquadMind) -> Walk:
	var e: EnemyAgent = mind.agent
	var events: int = mind._hold.events
	var w: Walk = Walk.new()
	w.to = mind.destination()
	w.reason = "redraw"
	if _tick < mind._return_until:
		w.reason = "peek_return"
	elif not _seen.get(id, false):
		w.reason = "first"
	elif events > _events.get(id, 0):
		w.reason = "end_" + String(mind._hold.last)
	elif _was_cover.get(id, false):
		var before: Vector2 = _last_to.get(id, Vector2.INF)
		var again: bool = before.distance_to(w.to) <= SPOT_M
		w.reason = "resume" if again else "repick"
	_events[id] = events
	_last_to[id] = w.to
	w.last = e.pos
	w.spot_rivet = w.to.distance_to(_rivet)
	w.toward = w.spot_rivet < e.pos.distance_to(_rivet)
	w.straight = e.pos.distance_to(w.to)
	return w


func _close(id: int) -> void:
	var w: Walk = _open.get(id, null)
	if w == null or not _open.erase(id):
		return
	(
		walks
		. append(
			[
				w.wave,
				w.reason,
				snappedf(w.walked, 0.01),
				w.ticks,
				w.bucket,
				w.toward,
				snappedf(w.straight, 0.01),
				snappedf(w.spot_rivet, 0.01),
			]
		)
	)


func to_dict() -> Dictionary:
	for id: int in _open.keys():
		_close(id)
	return {"fields": FIELDS, "walks": walks}
