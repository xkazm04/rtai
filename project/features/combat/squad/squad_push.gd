class_name SquadPush
extends RefCounted
## n39 squad, round 3: the regroup's second half. Before, the line a fallback formed (SquadRally)
## broke up the tick its hold ended: every member went back to its own slot at its own pace and
## "they come again together" read as the squad trickling back. Now the line comes on AS a
## line: its centre walks at Rivet at PACE_MPS, each member keeps its place on it (the line
## turns to face him), the guns fire as they walk. It ends STOP_M from him, after MAX_TICKS, or
## when fewer than MIN_LEFT are left on it; then every member's own brain carries on.
## Round 4: it opens with a call (SquadCall): the man at one end of the line turns along it
## toward its middle and shouts, the line holds SIGNAL_TICKS, then walks.

const S := EnemyAgent.State
const PACE_MPS: float = 2.0
const STOP_M: float = 8.0
const MAX_TICKS: int = 4 * SimClock.TICK_RATE
const MIN_LEFT: int = 2
## How hard a member closes on its place as the place walks on (1/s).
const GAIN: float = 2.5
## Farther from its place than this, a member walks a route to it (round a prop).
const ROUTE_M: float = 2.5

## The line's centre (INF: no push), and the pushes so far (the gauge, SquadMarksView).
var centre: Vector2 = Vector2.INF
var calls: int = 0
var started_tick: int = -1
var call: SquadCall = SquadCall.new()
var _tick: int = 0
var _offset: Dictionary[int, float] = {}
var _until: int = -1
var _rivet: Vector2 = Vector2.ZERO
var _bounds: Rect2 = Rect2()


func active() -> bool:
	return _until >= 0


func has(id: int) -> bool:
	return _offset.has(id)


## The line at `spot` (each member's place on it in `places`) comes on at the Rivet of `pit`.
func start(places: Dictionary[int, Vector2], spot: Vector2, pit: EnemyPit) -> void:
	end()
	var across: Vector2 = spot.direction_to(pit.rivet_pos).orthogonal()
	for id: int in places:
		_offset[id] = (places[id] - spot).dot(across)
	if _offset.size() < MIN_LEFT:
		end()
		return
	centre = spot
	_call(places, spot, pit)
	_rivet = pit.rivet_pos
	_bounds = pit.bounds
	_until = pit.tick + MAX_TICKS + SquadCall.SIGNAL_TICKS
	started_tick = pit.tick
	calls += 1


## Once per tick: the centre walks on, or the push ends.
func note(pit: EnemyPit) -> void:
	_tick = pit.tick
	if not active():
		return
	_rivet = pit.rivet_pos
	var left: int = 0
	for e: EnemyAgent in pit.agents:
		left += int(_offset.has(e.id))
	if left < MIN_LEFT or pit.tick >= _until or centre.distance_to(_rivet) <= STOP_M:
		end()
		return
	if not call.signalling(pit.tick):
		centre += centre.direction_to(_rivet) * PACE_MPS * SimClock.TICK_DT


## The place of `id` on the line this tick (INF: not on it).
func place(id: int) -> Vector2:
	if not _offset.has(id) or not centre.is_finite():
		return Vector2.INF
	var across: Vector2 = centre.direction_to(_rivet).orthogonal()
	var at: Vector2 = centre + across * _offset[id]
	return at.clamp(_bounds.position, _bounds.end) if _bounds.has_area() else at


## Where a member on the line goes this tick (INF: not on it, its own brain carries on).
func velocity(mind: SquadMind, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	var at: Vector2 = place(e.id)
	if not at.is_finite():
		return Vector2.INF
	if call.holds(e.id, _tick):
		return call.hold(mind)
	mind.strafing = false
	mind.motion = S.ENGAGE
	e.state = S.ENGAGE
	if e.pos.distance_to(at) > ROUTE_M:
		return mind.walk_to(at, map)
	if mind.destination().is_finite():
		mind.forget_route()
	var on: Vector2 = centre.direction_to(_rivet) * PACE_MPS + (at - e.pos) * GAIN
	return on.limit_length(e.arch.speed_mps)


## The living man at the line's end (the larger offset; ties to the lower id) calls it, turned
## toward the line's middle.
func _call(places: Dictionary[int, Vector2], spot: Vector2, pit: EnemyPit) -> void:
	var end_id: int = -1
	for e: EnemyAgent in pit.agents:
		if not _offset.has(e.id):
			continue
		var d: float = absf(_offset[e.id])
		var best: float = absf(_offset[end_id]) if end_id >= 0 else -1.0
		if d > best or (d == best and e.id < end_id):
			end_id = e.id
	if end_id >= 0:
		var mid: bool = places[end_id].is_equal_approx(spot)
		call.give_by(end_id, Vector2.INF if mid else spot, pit.tick)


func end() -> void:
	_offset.clear()
	centre = Vector2.INF
	_until = -1
