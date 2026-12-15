class_name SquadCars
extends RefCounted
## n40 squad: the gauntlet's parked street cars are the wave's cover. While Rivet is slower than
## SLOW_MPS, a gunman that takes cover (cover_bias, no signature move of its own) with a free car
## spot within GO_M, whose run passes no nearer than PAST_M to Rivet, runs to it: behind the car
## from Rivet, the far long side's two spots (bonnet and boot) or the far end's one; PER_CAR men a
## car, MAX_HELD in all. At his spot he fights and fires over the car (SquadBonnet). When Rivet
## comes round, he takes the new far side of the same car (the car stays between them), or holds
## on LOST_TICKS; a Rivet at the car (NEAR_CAR_M) ends it.

const GO_M: float = 8.0
const PAST_M: float = 3.0
const TURN_M: float = 7.0
const END_M: float = 1.3
const GAP_M: float = 0.35
const PER_CAR: int = 2
const MAX_HELD: int = 2
const NEAR_CAR_M: float = 2.5
const AT_M: float = 0.35
const LOOK_TICKS: int = 12
const LOST_TICKS: int = 45
## A new car is taken only while Rivet moves slower than this (a fight that has settled).
const SLOW_MPS: float = 2.5

## This tick's car boxes (SquadCarBoxes: the street's parked cars, a stage's still car bodies).
var boxes: Array[Rect2] = []
## Member id -> its spot at a car, and the car.
var held: Dictionary[int, Vector2] = {}
var car_of: Dictionary[int, Rect2] = {}
## Member id -> ticks its spot has not hidden it (LOST_TICKS: it lets the car go).
var lost: Dictionary[int, int] = {}
var took: int = 0
var turned: int = 0
var over_rounds: int = 0
var stand_ticks: int = 0
var scatter: SquadCarBreak = SquadCarBreak.new() if SquadCarBreak.enabled() else null
var _where: SquadCarBoxes = SquadCarBoxes.new()


static func is_car(box: Rect2) -> bool:
	return SquadCarBoxes.is_car(box)


func note(arena: CombatArena, pit: EnemyPit) -> void:
	_where.read(arena, scatter != null)
	boxes = _where.boxes
	var alive: Dictionary[int, bool] = {}
	for e: EnemyAgent in pit.agents:
		if e.alive():
			alive[e.id] = true
	if scatter != null:
		scatter.prune(alive, pit.tick)
	for id: int in held.keys():
		if scatter != null and alive.has(id) and not boxes.has(car_of[id]):
			var squad: ArenaSquad = arena.squad_ai
			if squad != null and squad.minds.has(id):
				scatter.gone(squad.minds[id], held[id], car_of[id], pit)
		if not alive.has(id) or not boxes.has(car_of[id]):
			release(id)


func release(id: int) -> void:
	@warning_ignore("return_value_discarded")
	held.erase(id)
	if scatter != null:
		scatter.up(id)
	@warning_ignore("return_value_discarded")
	lost.erase(id)
	@warning_ignore("return_value_discarded")
	car_of.erase(id)


## The velocity of a member at or on its way to a car (INF: no car for it, its brain decides).
func order(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	if scatter != null and scatter.exits.has(e.id):
		return scatter.order(mind, pit, map)
	if boxes.is_empty() or e.melee() or mind.sig != null or e.arch.cover_bias <= 0.0:
		return Vector2.INF
	if held.has(e.id):
		return _keep(mind, pit, map)
	var full: bool = held.size() >= MAX_HELD
	if full or (pit.tick + e.id) % LOOK_TICKS != 0 or pit.rivet_vel.length() > SLOW_MPS:
		return Vector2.INF
	for box: Rect2 in boxes:
		var at: Vector2 = _spot_at(box, e, pit, GO_M, true)
		if at.is_finite():
			_take(e.id, box, at)
			took += 1
			Log.info(
				"squad", "n40 car: tick %d member %d takes the car at %s" % [pit.tick, e.id, at]
			)
			return _go(mind, pit, map)
	return Vector2.INF


## A holder keeps his car: a spot that stops hiding him is traded for the new far side of the same
## car (the car stays between them); with none he holds on LOST_TICKS; a Rivet at the car ends it.
func _keep(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	var box: Rect2 = car_of[e.id]
	if _at_car(box, pit.rivet_pos):
		release(e.id)
		return Vector2.INF
	if _hides(box, held[e.id], e, pit.rivet_pos):
		@warning_ignore("return_value_discarded")
		lost.erase(e.id)
		return _go(mind, pit, map)
	var again: Vector2 = _spot_at(box, e, pit, TURN_M, false)
	if again.is_finite():
		_take(e.id, box, again)
		turned += 1
		return _go(mind, pit, map)
	lost[e.id] = lost.get(e.id, 0) + 1
	if lost[e.id] > LOST_TICKS:
		release(e.id)
		return Vector2.INF
	return _go(mind, pit, map)


func _take(id: int, box: Rect2, at: Vector2) -> void:
	held[id] = at
	car_of[id] = box


func _go(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	var at: Vector2 = held[e.id]
	e.goal = at
	# FLANK on the way and ENGAGE at the car: never COVER, whose peek ends the token before the
	# round (the car man fights from his car; his token runs out as a strafer's does).
	mind.motion = EnemyAgent.State.FLANK
	e.state = EnemyAgent.State.FLANK
	if e.pos.distance_to(at) <= AT_M:
		mind.motion = EnemyAgent.State.ENGAGE
		e.state = EnemyAgent.State.ENGAGE
		stand_ticks += 1
		if scatter != null:
			scatter.stand(e.id, pit.tick)
		e.facing = e.pos.direction_to(pit.rivet_pos)
		return Vector2.ZERO
	if scatter != null:
		scatter.up(e.id)
	if not map.clear_line(e.pos, at):
		return mind.walk_to(at, map)
	return EnemyMotor.arrive(e, at, e.arch.speed_mps, 0.03)


## True while `at` behind `box` still hides `e` from Rivet, in range, Rivet not at the car.
func _hides(box: Rect2, at: Vector2, e: EnemyAgent, rivet: Vector2) -> bool:
	if _at_car(box, rivet):
		return false
	return at.distance_to(rivet) <= e.arch.attack_m and SquadBonnet.crosses(at, rivet, box)


static func _at_car(box: Rect2, rivet: Vector2) -> bool:
	return rivet.distance_to(rivet.clamp(box.position, box.end)) < NEAR_CAR_M


## The nearest free spot behind `box` within `reach` of `e` (`fresh`: also nearer than Rivet, and
## the car not full); INF when none.
func _spot_at(box: Rect2, e: EnemyAgent, pit: EnemyPit, reach: float, fresh: bool) -> Vector2:
	if fresh and car_of.values().count(box) >= PER_CAR:
		return Vector2.INF
	var best: Vector2 = Vector2.INF
	var best_d: float = reach
	for at: Vector2 in spots(box, pit.rivet_pos, e.radius()):
		var d: float = e.pos.distance_to(at)
		if d >= best_d or (fresh and _past_rivet(e.pos, at, pit.rivet_pos)) or _taken(at):
			continue
		if _hides(box, at, e, pit.rivet_pos) and pit.bounds.has_point(at):
			best_d = d
			best = at
	return best


## The spots behind `box` from `threat`: the far long side's two (bonnet and boot) and the far
## end's one. Callers keep those that hide and lie in the street (a kerb car's far long side is
## usually the wall, so the end is what is left).
static func spots(box: Rect2, threat: Vector2, radius: float) -> Array[Vector2]:
	var c: Vector2 = box.get_center()
	var half: Vector2 = box.size * 0.5
	var d: Vector2 = threat - c
	var off: float = radius + GAP_M
	var y: float = c.y - (signf(d.y) if d.y != 0.0 else 1.0) * (half.y + off)
	var x: float = c.x - (signf(d.x) if d.x != 0.0 else 1.0) * (half.x + off)
	return [Vector2(c.x - END_M, y), Vector2(c.x + END_M, y), Vector2(x, c.y)]


## True when the run from `from` to `at` passes within PAST_M of Rivet.
static func _past_rivet(from: Vector2, at: Vector2, rivet: Vector2) -> bool:
	return Geometry2D.get_closest_point_to_segment(rivet, from, at).distance_to(rivet) < PAST_M


func _taken(at: Vector2) -> bool:
	for spot: Vector2 in held.values():
		if spot.distance_to(at) < 0.8:
			return true
	return false
