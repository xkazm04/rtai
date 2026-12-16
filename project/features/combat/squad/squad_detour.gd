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
var _toward: Vector2 = Vector2.ZERO
var _best: float = INF
var _gain: int = -1


func clear() -> void:
	bend = Vector2.INF
	_moving = 0
	_best = INF
	_anchor = Vector2.INF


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
	if not seen.is_finite() or (e.arch.id == &"contractor" and e.has_shot_at(seen)):
		clear()
		return Vector2.INF
	if not bend.is_finite() and _moving >= STUCK:
		var probe: Vector2 = e.pos + e.vel.normalized() * 0.7
		if not pit.bounds.has_point(probe) or not map.clear_line(e.pos, probe):
			_start(m, pit, map, seen)
	if not bend.is_finite():
		return Vector2.INF
	var d: float = e.pos.distance_to(bend)
	if d < _best - STEP_M:
		_best = d
		_gain = pit.tick
	if d < ARRIVE_M or pit.tick - _gain >= STUCK or (seen - e.pos).dot(_toward) <= 0.0:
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
	if map.searches >= m.search_ceiling:
		return
	_moving = 0
	bend = _bend(e.pos, seen, pit.bounds, map)
	if not bend.is_finite():
		m.decision.note(W.NO_EXIT, pit.tick, e.pos)
		return
	_toward = e.pos.direction_to(seen)
	# Once a contractor has changed sides, keep walking round that side when its
	# usual approach resumes. Otherwise its original orbit feeds it back into the wall.
	var side: float = _toward.orthogonal().dot(bend - e.pos)
	if e.arch.id == &"contractor" and absf(side) > ARRIVE_M:
		e.strafe_sign = signf(side)
	m.decision.note(W.BLOCKED, pit.tick, bend)


## The wider grid can offer a way past the kerb. Prefer an in-bounds route. Otherwise
## try a clear step along the face toward the middle of the street.
func _bend(from: Vector2, to: Vector2, bounds: Rect2, map: GuardRouteMap) -> Vector2:
	for p: Vector2 in map.route(from, to):
		if not bounds.has_point(p) or from.distance_to(p) < ARRIVE_M:
			continue
		if map.clear_line(from, p):
			return from.move_toward(p, PASS_M)
	var side: float = signf(bounds.get_center().y - from.y)
	var inward: Vector2 = from + Vector2(0.0, side * PASS_M)
	if bounds.has_point(inward) and map.clear_line(from, inward):
		return inward
	return Vector2.INF
