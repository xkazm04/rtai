class_name SquadDetour
extends RefCounted
## A view over a parked car is not a route. After sustained effort without a step,
## follow one visible bend. A moving actor keeps its turn until the bend is clear.

const STUCK: int = 18
const STEP_M: float = 0.15
const SPEED_MPS: float = 0.6
const PASS_M: float = 4.0
const ARRIVE_M: float = 0.35
const S := EnemyAgent.State
const W := SquadDecision.Why

var bend: Vector2 = Vector2.INF
var _anchor: Vector2 = Vector2.INF
var _moving: int = 0
var _last: int = -2
var _toward: Vector2 = Vector2.ZERO
var _best: float = INF
var _gain: int = -1


func clear() -> void:
	bend = Vector2.INF
	_moving = 0
	_best = INF
	_anchor = Vector2.INF
	_toward = Vector2.ZERO


## Sample actual post-collision positions, independent of the intended speed.
func blocked(e: EnemyAgent) -> bool:
	if e.pos.distance_to(_anchor) > STEP_M or e.vel.length_squared() < SPEED_MPS * SPEED_MPS:
		_anchor = e.pos
		_moving = 0
	else:
		_moving += 1
	return _moving >= STUCK


func velocity(m: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = m.agent
	if e.arch.id != &"contractor" and e.arch.id != &"patrol_cop":
		return Vector2.INF
	var seen: Vector2 = pit.rivet_pos if e.sees else pit.tactics.sight.last
	if e.arch.id == &"contractor" and e.has_shot_at(seen):
		clear()
		return Vector2.INF
	if not bend.is_finite() and _moving >= STUCK:
		var probe: Vector2 = e.pos + e.vel.normalized() * 0.7
		if not pit.bounds.has_point(probe) or not map.clear_line(e.pos, probe):
			_start(m, pit, map, seen)
	if not bend.is_finite():
		return Vector2.INF
	if _toward == Vector2.ZERO and seen.is_finite():
		_face(e, seen)
	var d: float = e.pos.distance_to(bend)
	if d < _best - STEP_M:
		_best = d
		_gain = pit.tick
	var lost: bool = seen.is_finite() and (seen - e.pos).dot(_toward) < 0.0
	if d < ARRIVE_M or pit.tick - _gain >= STUCK or lost:
		m.decision.note(W.CLEAR if d < ARRIVE_M else W.LOST, pit.tick, bend)
		clear()
		m.plan_pending = true
		return Vector2.INF
	m.strafing = false
	m.motion = S.ENGAGE
	e.state = m.motion
	e.goal = bend
	return e.pos.direction_to(bend) * e.arch.speed_mps


func _start(m: SquadMind, pit: EnemyPit, map: GuardRouteMap, seen: Vector2) -> void:
	var e: EnemyAgent = m.agent
	if seen.is_finite() and map.searches >= m.search_ceiling:
		return
	_moving = 0
	bend = (
		_bend(e.pos, seen, pit.bounds, map) if seen.is_finite() else _inward(e.pos, pit.bounds, map)
	)
	if not bend.is_finite():
		m.decision.note(W.NO_EXIT, pit.tick, e.pos)
		return
	# A legal change can start by braking right at the wall. Count that once, then
	# require actual gain even if the actor keeps trying to reverse.
	var away: float = maxf(0.0, -e.vel.dot(e.pos.direction_to(bend)))
	var brake: int = ceili(away * SimClock.TICK_RATE / maxf(e.arch.accel_mps2, SPEED_MPS))
	_best = e.pos.distance_to(bend)
	_gain = pit.tick + mini(brake, STUCK)
	m.decision.note(W.BLOCKED, pit.tick, bend)


func _face(e: EnemyAgent, seen: Vector2) -> void:
	_toward = e.pos.direction_to(seen)
	# Once a contractor has changed sides, keep walking round that side when its
	# usual approach resumes. Otherwise its original orbit feeds it back into the wall.
	var side: float = _toward.orthogonal().dot(bend - e.pos)
	if e.arch.id == &"contractor" and absf(side) > ARRIVE_M:
		e.strafe_sign = signf(side)


## The wider grid can offer a way past the kerb. Prefer an in-bounds route. Otherwise
## try a clear step along the face toward the middle of the street.
func _bend(from: Vector2, to: Vector2, bounds: Rect2, map: GuardRouteMap) -> Vector2:
	for p: Vector2 in map.route(from, to):
		if not bounds.has_point(p) or from.distance_to(p) < ARRIVE_M:
			continue
		if map.clear_line(from, p):
			return from.move_toward(p, PASS_M)
	var inward: Vector2 = _inward(from, bounds, map)
	return from.move_toward(inward, PASS_M) if inward.is_finite() else Vector2.INF


## No sight or report yet. Follow the face into the open street without inferring
## where the player is from the hidden end of the grid path.
func _inward(from: Vector2, bounds: Rect2, map: GuardRouteMap) -> Vector2:
	var inward: Vector2 = Vector2(from.x, bounds.get_center().y)
	if from.distance_to(inward) > ARRIVE_M and map.clear_line(from, inward):
		return inward
	return Vector2.INF


## A riot officer can see over a low wall while strafing directly into it.
## After one search leg without a step, walk along a clear face into the street.
func unstuck(m: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = m.agent
	if not m.strafing or not e.sees or m.motion != S.ENGAGE:
		clear()
		return Vector2.INF
	if pit.tick != _last + 1:
		clear()
	_last = pit.tick
	if bend.is_finite():
		if e.pos.distance_to(bend) <= ARRIVE_M or not map.clear_line(e.pos, bend) or blocked(e):
			clear()
			return Vector2.INF
	else:
		if not blocked(e) or _moving < SquadSight.LEG_TICKS:
			return Vector2.INF
		_moving = 0
		if map.clear_line(e.pos, e.pos + e.vel.normalized() * 0.7):
			return Vector2.INF
		bend = _inward(e.pos, pit.bounds, map)
		if not bend.is_finite():
			return Vector2.INF
	return e.pos.direction_to(bend) * e.arch.speed_mps
