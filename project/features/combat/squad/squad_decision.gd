class_name SquadDecision
extends RefCounted
## Each member remembers why it chose, kept or abandoned an order. Keeping a choice
## never refreshes the progress clock. Debug history retains the last six transitions.

enum Why {
	NONE,
	POST,
	FLANK,
	KEPT,
	REACHED,
	LOST,
	URGENT,
	NO_PROGRESS,
	BLOCKED,
	CLEAR,
	PANIC,
	STUN,
	TAKEN,
	REMOVED,
	NEW_MAP,
	NO_EXIT,
	EXIT,
	DOUBLED_BACK,
	REGROUP,
	PARTNER_LOST
}

const FLAG: String = "--mind-n42"
const NOTES: int = 6
const RECONSIDER: int = 45
const STEP_M: float = 0.15
const ARRIVE_M: float = 0.6
const SIDE_M: float = 0.45
const S := EnemyAgent.State


class Note:
	var tick: int
	var why: Why
	var goal: Vector2


var history: Array[Note] = []
var why: Why = Why.NONE
var changed: int = -1
var target: Vector2 = Vector2.INF
var bounds: Rect2
var turn: SquadDetour = SquadDetour.new()
var look_again: int = -1
var _heading: Vector2 = Vector2.ZERO
var _gain: int = -1
var _best: float = INF
var _car: bool = false
var _post: bool = false
var _side: float = 0.0


static func observe(arena: CombatArena) -> void:
	var squad: ArenaSquad = arena.squad_ai
	var on: bool = GauntletCombat.regular_wave(arena)
	for e: EnemyAgent in squad.pit.agents:
		if e.arch.id not in [&"patrol_cop", &"contractor", &"swat", &"shield_robot"]:
			continue
		var m: SquadMind = squad.minds[e.id]
		if not on:
			m.decision = null
			continue
		if m.decision == null:
			m.decision = SquadDecision.new()
		m.decision.bounds = squad.pit.bounds
		m.decision.sense(m, squad.pit)


## The route grid includes the next block and padding beyond the kerbs. Rebuilding
## the map after losing a car must not make that space available to the squad.
static func rebuilt(arena: CombatArena, limit: float) -> void:
	if not is_finite(limit) or not GauntletCombat.regular_wave(arena):
		return
	var squad: ArenaSquad = arena.squad_ai
	if squad.pit.tactics == null or not squad.pit.tactics.reconsider:
		return
	squad.pit.bounds.end.x = minf(limit, squad.pit.bounds.end.x)
	for m: SquadMind in squad.minds.values():
		if m.decision != null:
			m.decision.bounds = squad.pit.bounds
			if m.decision.turn.bend.is_finite():
				m.decision.cancel(Why.NEW_MAP, squad.pit.tick)
				m.decision.turn.clear()
				m.plan_pending = true


func note(reason: Why, tick: int, goal: Vector2 = Vector2.INF) -> void:
	if not history.is_empty() and why == reason and history[-1].goal == goal:
		return
	why = reason
	changed = tick
	var item: Note = Note.new()
	item.tick = tick
	item.why = reason
	item.goal = goal
	if history.size() >= NOTES:
		history.remove_at(0)
	history.append(item)


func sense(m: SquadMind, pit: EnemyPit) -> void:
	var e: EnemyAgent = m.agent
	if pit.tick < m.stun_until or m.motion == S.PANIC:
		interrupt(e, pit, Why.STUN if pit.tick < m.stun_until else Why.PANIC)
		return
	var stuck: bool = turn.blocked(e)
	if not target.is_finite():
		return
	var d: float = e.pos.distance_to(target)
	if d < _best - STEP_M:
		_best = d
		_gain = pit.tick
	if _car and (pit.tactics.n40 == null or not pit.tactics.n40.cars.held.has(e.id)):
		cancel(Why.REMOVED, pit.tick)
	elif d <= (SquadCars.AT_M if _car else ARRIVE_M):
		_gain = pit.tick
		note(Why.REACHED, pit.tick, target)
	elif stuck or pit.tick - _gain >= RECONSIDER:
		interrupt(e, pit, Why.NO_PROGRESS)
		m.plan_pending = true


func interrupt(e: EnemyAgent, pit: EnemyPit, reason: Why) -> void:
	cancel(reason, pit.tick)
	if reason != Why.NO_PROGRESS:
		turn.clear()
	if pit.tactics.n40 == null:
		return
	var cars: SquadCars = pit.tactics.n40.cars
	if cars.held.has(e.id):
		note(reason, pit.tick, cars.held[e.id])
		cars.release(e.id)
		look_again = pit.tick + RECONSIDER


func cancel(reason: Why, tick: int) -> void:
	if target.is_finite() or turn.bend.is_finite():
		note(reason, tick, target if target.is_finite() else turn.bend)
	target = Vector2.INF
	_car = false


func remember(m: SquadMind, pit: EnemyPit, car: bool = false) -> void:
	var e: EnemyAgent = m.agent
	if m.plan_pending and not car:
		return
	if not car and (m.strafing or m.motion not in [S.FLANK, S.COVER]):
		cancel(Why.LOST, pit.tick)
		return
	if target == e.goal and _car == car:
		return
	if turn.bend.is_finite():
		turn.clear()
	var post: bool = m.motion == S.COVER or car
	if _car == car and _post == post and target.distance_to(e.goal) < SIDE_M:
		target = e.goal
		return
	_car = car
	_post = post
	target = e.goal
	_best = e.pos.distance_to(target)
	_gain = pit.tick
	var seen: Vector2 = pit.rivet_pos if e.sees else pit.tactics.sight.last
	_heading = e.pos.direction_to(seen) if seen.is_finite() else Vector2.ZERO
	_side = _heading.cross(target - e.pos)
	note(Why.POST if post else Why.FLANK, pit.tick, target)


## Follow a moving destination on the same side. A new order which would turn a
## moving member back across its approach waits for arrival, failure or new sight.
func prefers(m: SquadMind, pit: EnemyPit, next: Vector2) -> bool:
	var e: EnemyAgent = m.agent
	if not target.is_finite():
		return false
	var seen: Vector2 = pit.rivet_pos if e.sees else pit.tactics.sight.last
	if (
		_car
		or m.strafing
		or e.goal != target
		or target != target.clamp(bounds.position, bounds.end)
	):
		cancel(Why.LOST, pit.tick)
	elif e.pos.distance_to(target) <= ARRIVE_M:
		cancel(Why.REACHED, pit.tick)
	elif _post and e.token:
		cancel(Why.URGENT, pit.tick)
	elif seen.is_finite() and (seen - e.pos).dot(_heading) < 0.0:
		cancel(Why.DOUBLED_BACK, pit.tick)
	elif seen.is_finite() and absf(_side) > SIDE_M:
		var side: float = e.pos.direction_to(seen).cross(next - e.pos)
		if side * signf(_side) < -SIDE_M:
			note(Why.KEPT, pit.tick, target)
			return true
	return false
