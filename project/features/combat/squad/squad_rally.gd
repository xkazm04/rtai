class_name SquadRally
extends RefCounted
## n39 squad, round 2: the fallback, a decision the player can watch. Before, past a cop's morale
## each survivor ran 4 m away from Rivet for 1.5 s and came back on its own. Now, once a wave,
## half of it down, the gunmen near him that can break (falls_back) are ordered back together to
## ONE spot BACK_M off on the side they hold (behind a prop, or at the next arrivals). A token
## holder backs off firing as the rearguard, the rest run gun low. They hold a line HOLD_TICKS,
## then come on as that line (round 3: SquadPush). Nobody is ordered past him. Round 4: one cop
## calls it first (SquadCall), and the man Rivet is on stays and fights (SquadPick). The same order
## answers a soul (n39 ghosts): SOUL_ROUTED members sent running by one regroup after the flinch.

const S := EnemyAgent.State
const LOST: float = 0.5
const MIN_LEFT: int = 3
const LINE_MIN: int = 2
const NEAR_M: float = 12.0
const BACK_M: float = 13.0
const FAR_M: float = 16.0
const LINE_GAP_M: float = 1.4
const ARRIVED_M: float = 1.2
const COVER_M: float = 5.0
## A way back that comes this close to Rivet is no way back.
const PASS_M: float = 3.0
const MAX_TICKS: int = 4 * SimClock.TICK_RATE
const HOLD_TICKS: int = SimClock.TICK_RATE
const SOUL_ROUTED: int = 2
const AGAIN_TICKS: int = 10 * SimClock.TICK_RATE

var spot: Vector2 = Vector2.INF
## Fallbacks ordered so far, and the tick of the last one (the gauge, SquadMarksView).
var calls: int = 0
var ordered_tick: int = -1
## Members let go of the order on the way back, this run (round 4, SquadPick.release).
var released: int = 0
var push: SquadPush = SquadPush.new()
## Round 4: the cop who calls the order, and the beat before the line moves (SquadCall).
var call: SquadCall = SquadCall.new()
var _place: Dictionary[int, Vector2] = {}
var _until: int = -1
var _hold_until: int = -1
var _spent: bool = false
var _was_fallen: float = 0.0
var _next_soul: int = 0
## Members already ordered: their morale break is spent, a PANIC now can only be a soul's.
var _marked: Dictionary[int, bool] = {}
var _tick: int = 0
var _released_before: int = 0


func active() -> bool:
	return _until >= 0


func ordered(id: int) -> bool:
	return _place.has(id)


## An ordered member's place on the line (INF: not ordered).
func place(id: int) -> Vector2:
	return _place.get(id, Vector2.INF)


## A gunman that goes where the squad sends it and whose morale can break.
static func falls_back(e: EnemyAgent, roster: EnemyRoster) -> bool:
	return not e.melee() and e.arch.morale < 1.0 and SquadSlots.steerable(e, roster)


## Members a soul sent running (n39 ghosts: SoulDread enters the squad's PANIC from its side):
## in PANIC without a morale break of their own.
func routed(squad: ArenaSquad) -> int:
	var n: int = 0
	for mind: SquadMind in squad.minds.values():
		var own: bool = mind.agent.broke and not _marked.has(mind.agent.id)
		n += int(mind.motion == S.PANIC and not own)
	return n


## Once per tick. `fallen`: the wave's share down; `scared`: members a soul routed (`routed`).
func note(pit: EnemyPit, map: GuardRouteMap, fallen: float, scared: int) -> void:
	if fallen < _was_fallen:
		_spent = false
		_marked.clear()
	_was_fallen = fallen
	_tick = pit.tick
	push.note(pit)
	if active():
		_progress(pit)
		return
	var lost: bool = not _spent and fallen >= LOST
	if lost or (scared >= SOUL_ROUTED and pit.tick >= _next_soul):
		_spent = _order(pit, map) and lost or _spent  # round 4: tried again while too few may go


## Where an ordered member (or one on the push) goes this tick (INF: its own brain decides).
func velocity(mind: SquadMind, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	if not _place.has(e.id):
		return push.velocity(mind, map)
	if call.signalling(_tick):  # round 4: the call first, then the line moves
		return call.hold(mind) if e.id == call.caller else Vector2.INF
	var at: Vector2 = _place[e.id]
	var there: bool = e.pos.distance_to(at) <= ARRIVED_M
	mind.strafing = false
	if there or (e.token and e.sees):
		if mind.destination().is_finite():
			mind.forget_route()
		mind.motion = S.ENGAGE
		e.state = S.ENGAGE
		return Vector2.ZERO if there else e.pos.direction_to(at) * e.arch.speed_mps
	mind.motion = S.FLANK
	e.state = S.FLANK
	return mind.walk_to(at, map)


func _order(pit: EnemyPit, map: GuardRouteMap) -> bool:
	var away: Vector2 = _side(pit)
	var who: Array[EnemyAgent] = SquadPick.called(pit, away)
	if who.size() < MIN_LEFT:
		return false
	push.end()
	spot = _cover(pit.rivet_pos + away * BACK_M, away, pit, map)
	var across: Vector2 = away.orthogonal()
	who.sort_custom(
		func(a: EnemyAgent, b: EnemyAgent) -> bool:
			var x: float = a.pos.dot(across)
			var y: float = b.pos.dot(across)
			return a.id < b.id if x == y else x < y
	)
	for k: int in who.size():
		var at: Vector2 = spot + across * ((k - (who.size() - 1) * 0.5) * LINE_GAP_M)
		_place[who[k].id] = at.clamp(pit.bounds.position, pit.bounds.end)
		who[k].broke = true
		_marked[who[k].id] = true
	call.give(who, pit.rivet_pos, spot, pit.tick)
	_released_before = released
	_until = pit.tick + MAX_TICKS + SquadCall.SIGNAL_TICKS
	_hold_until = -1
	ordered_tick = pit.tick
	calls += 1
	Log.info("squad", "fall back: %d to %s at tick %d" % [who.size(), spot.round(), pit.tick])
	return true


## The way back: toward the members still walking in, else the middle of the gunmen near him.
func _side(pit: EnemyPit) -> Vector2:
	var mid: Vector2 = Vector2.ZERO
	var far: Vector2 = Vector2.ZERO
	var near_n: int = 0
	var far_n: int = 0
	for e: EnemyAgent in pit.agents:
		var d: float = e.pos.distance_to(pit.rivet_pos)
		if d > FAR_M:
			far += e.pos
			far_n += 1
		elif d <= NEAR_M and falls_back(e, pit.roster):
			mid += e.pos
			near_n += 1
	var toward: Vector2 = far / far_n if far_n > 0 else mid / maxi(near_n, 1)
	var away: Vector2 = pit.rivet_pos.direction_to(toward)
	return away if away != Vector2.ZERO else Vector2.RIGHT


## `at` moved behind the nearest prop within COVER_M (seen from Rivet), else `at` in bounds.
func _cover(at: Vector2, away: Vector2, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var best: Vector2 = at.clamp(pit.bounds.position, pit.bounds.end)
	if map == null:
		return best
	var budget: int = map.cover_searches
	var boxes: Array[Rect2] = map.boxes_near(at, COVER_M)
	map.cover_searches = budget
	var best_d: float = INF
	for box: Rect2 in boxes:
		var p: Vector2 = box.get_center() + away * (maxf(box.size.x, box.size.y) * 0.5 + 1.0)
		var d: float = p.distance_to(at)
		if maxf(box.size.x, box.size.y) <= COVER_M and pit.bounds.has_point(p) and d < best_d:
			best = p
			best_d = d
	return best


func _progress(pit: EnemyPit) -> void:
	if not call.signalling(pit.tick):
		released += SquadPick.release(_place, pit)  # round 4: caught on the way, he fights
	var left: int = 0
	var arrived: int = 0
	for e: EnemyAgent in pit.agents:
		if _place.has(e.id):
			left += 1
			arrived += int(e.pos.distance_to(_place[e.id]) <= ARRIVED_M)
	if _hold_until < 0 and arrived >= LINE_MIN and arrived >= left - 1:  # one straggler is let be
		_hold_until = pit.tick + HOLD_TICKS
	if left == 0 or pit.tick >= _until or (_hold_until >= 0 and pit.tick >= _hold_until):
		if arrived >= LINE_MIN:
			push.start(_place, spot, pit)
		var say: String = "fall back ends: %d of %d on the line at %d, %d let go"
		Log.info("squad", say % [arrived, left, pit.tick, released - _released_before])
		_place.clear()
		spot = Vector2.INF
		_until = -1
		_next_soul = pit.tick + AGAIN_TICKS
