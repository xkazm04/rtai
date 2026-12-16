class_name SquadRegroup
extends RefCounted
## Two survivors may use the ordinary fallback when one saw a nearby loss. They
## call first, meet within sight, and resume their own orders if the call breaks.

const SEE_M: float = 9.0
const MEMORY: int = SimClock.TICK_RATE
const STEP_M: float = 2.4
const STOPPED: int = SquadDecision.RECONSIDER * 2
const W := SquadDecision.Why

var pair: bool = false
var _last: Dictionary[int, Vector2] = {}
var _witness: Dictionary[int, int] = {}
var _ready: Dictionary[int, bool] = {}
var _lost: Dictionary[int, SquadDecision.Why] = {}
var _anchor: Dictionary[int, Vector2] = {}
var _moved: Dictionary[int, int] = {}


## Only remember a disappearing member whose last position a survivor could see.
func observe(squad: ArenaSquad, map: GuardRouteMap) -> void:
	var pit: EnemyPit = squad.pit
	_ready.clear()
	_lost.clear()
	for id: int in _last:
		if not squad.minds.has(id):
			_notice(_last[id], pit, map)
	for id: int in _witness.keys():
		if not squad.minds.has(id) or _witness[id] < pit.tick:
			@warning_ignore("return_value_discarded")
			_witness.erase(id)
	_last.clear()
	for e: EnemyAgent in pit.agents:
		_last[e.id] = e.pos
		var m: SquadMind = squad.minds[e.id]
		if m.stun_until <= pit.tick and m.motion != EnemyAgent.State.PANIC:
			_ready[e.id] = true


func _notice(at: Vector2, pit: EnemyPit, map: GuardRouteMap) -> void:
	for e: EnemyAgent in pit.agents:
		if e.pos.distance_to(at) <= SEE_M and map.clear_line(e.pos, at):
			_witness[e.id] = pit.tick + MEMORY


func filter_ready(who: Array[EnemyAgent]) -> void:
	for i: int in range(who.size() - 1, -1, -1):
		if not _ready.has(who[i].id):
			who.remove_at(i)


## No splitting across a wall and no clamping two places together at a kerb.
func meeting(who: Array[EnemyAgent], pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	if who.size() != 2 or not (_witness.has(who[0].id) or _witness.has(who[1].id)):
		return Vector2.INF
	var a: Vector2 = who[0].pos
	var b: Vector2 = who[1].pos
	if a.distance_to(b) > SEE_M or not map.clear_line(a, b):
		return Vector2.INF
	if not SquadBonnet.sees(map, pit, a) and not SquadBonnet.sees(map, pit, b):
		return Vector2.INF
	var mid: Vector2 = (a + b) * 0.5
	var away: Vector2 = pit.rivet_pos.direction_to(mid)
	var spread: Vector2 = away.orthogonal() * (SquadRally.LINE_GAP_M * 0.5)
	for length: float in [STEP_M, STEP_M * 0.5, 0.0]:
		var place: Vector2 = mid + away * length
		if place.distance_to(pit.rivet_pos) < SquadPick.REACH_M:
			continue
		var left: Vector2 = place - spread
		var right: Vector2 = place + spread
		if not pit.bounds.has_point(left) or not pit.bounds.has_point(right):
			continue
		if a.dot(spread) > b.dot(spread):
			left = place + spread
			right = place - spread
		if map.clear_line(a, left) and map.clear_line(b, right):
			return place
	return Vector2.INF


## A delayed partner may legitimately wait for others at the line. Only measure
## motion while walking in and never during the caller's signal.
func _blocked(id: int, goal: Vector2, tick: int) -> bool:
	var at: Vector2 = _last[id]
	if (
		not _anchor.has(id)
		or at.distance_to(_anchor[id]) >= SquadDecision.STEP_M
		or at.distance_to(goal) <= SquadRally.ARRIVED_M
	):
		_anchor[id] = at
		_moved[id] = tick
	return tick - _moved[id] >= STOPPED


## A leader cannot give a call while stunned. If the partner drops, the remaining
## member stops waiting immediately. A larger line can still keep going.
func prune(places: Dictionary[int, Vector2], call: SquadCall, tick: int) -> int:
	var count: int = places.size()
	var calling: bool = call.signalling(tick)
	var silent: bool = calling and not _ready.has(call.caller)
	for id: int in places.keys():
		if _ready.has(id):
			if calling or not _blocked(id, places[id], tick):
				continue
			_lost[id] = W.NO_PROGRESS
		@warning_ignore("return_value_discarded")
		places.erase(id)
	if silent or places.size() < SquadRally.LINE_MIN:
		for id: int in places:
			_lost[id] = W.PARTNER_LOST
		call.since = -1
		places.clear()
	return count - places.size()


func check_push(push: SquadPush, tick: int) -> void:
	if not push.active():
		return
	var left: int = 0
	for id: int in _ready:
		left += int(push.has(id))
	if (
		left >= SquadPush.MIN_LEFT
		and (not push.call.signalling(tick) or _ready.has(push.call.caller))
	):
		return
	for id: int in _ready:
		if push.has(id):
			_lost[id] = W.PARTNER_LOST
	push.call.since = -1
	push.end()


## A timed overlap can close the experiment before an ordinary pair finishes.
func leave(rally: SquadRally) -> void:
	if not pair:
		return
	rally.call.since = -1
	rally.push.call.since = -1
	rally.push.end()
	rally._place.clear()


## During the signal the caller turns. Their partner brakes while facing the
## street instead of continuing toward a post they have just given up.
static func answer(mind: SquadMind, call: SquadCall, group: SquadRegroup) -> Vector2:
	if mind.agent.id == call.caller:
		return call.hold(mind)
	if group == null or not group.pair:
		return Vector2.INF
	mind.strafing = false
	mind.motion = EnemyAgent.State.ENGAGE
	mind.agent.state = mind.motion
	return Vector2.ZERO


func report(squad: ArenaSquad, rally: SquadRally) -> void:
	var tick: int = squad.pit.tick
	for id: int in _lost:
		var m: SquadMind = squad.minds.get(id)
		if m != null and m.decision != null:
			m.decision.note(_lost[id], tick, m.agent.pos)
			m.plan_pending = true
	var starts: bool = tick == rally.ordered_tick
	if starts:
		_anchor.clear()
		_moved.clear()
		pair = rally._place.size() == 2
	elif not rally.active() or rally.call.signalling(tick):
		return
	for id: int in rally._place:
		var m: SquadMind = squad.minds.get(id)
		if m == null or m.decision == null:
			continue
		if starts and pair:
			m.decision.cancel(W.LOST, tick)
			m.decision.turn.clear()
		# A larger line can release its old car after the call. Keep both notes.
		if starts or m.decision.why == W.REMOVED:
			m.decision.note(W.REGROUP, tick, rally.place(id))
