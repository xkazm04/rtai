class_name FoeKerb
extends RefCounted
## n45 (--small-faults-n45, sim): a gunman does not walk on the spot. His ring round Rivet is wider
## than the street, and a step out of a mate's line can lead into the kerb: the street held his
## body and his legs went on, for seconds. Now the part of his way that leads out of the street is
## left out, and once he gets nowhere for WAIT_TICKS he stands where he can shoot from here, or
## takes another way for a stretch where he cannot. A riot cop or a thug stands where he is on
## Rivet already, with his club ready, and else goes another way too. SquadMind.kerb, null = off.

const WAIT_TICKS: int = 10
const PACE_MPS: float = 0.6
## Nowhere: less than this share of the way he wants.
const GAIN: float = 0.25
const STEP: float = GAIN * SimClock.TICK_DT
const TURNS: Array[float] = [0.25, -0.25, 0.5, -0.5, 0.75, -0.75, 1.0]
const STRETCH_M: float = 2.5
const TURN_TICKS: int = 60
const ARRIVED_M: float = 0.3
## A man with a club stands at the kerb this near to his reach; no way at all: he waits so long.
const NEAR_M: float = 1.5
const REST_TICKS: int = 30

var _held: int = 0
var _was: Vector2 = Vector2.INF
var _goal: Vector2 = Vector2.INF
var _until: int = -1
var _rest: int = -1
## Ways in a row that got him nowhere: the search begins past them.
var _tries: int = 0


static func make(arch: EnemyRoster.Archetype) -> FoeKerb:
	return FoeKerb.new() if arch.speed_mps > 0.0 and LaunchArgs.on(FoeFallen.FLAG) else null


## The way `mind`'s man goes this tick instead of `want`.
static func way(mind: SquadMind, want: Vector2, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	if mind.kerb == null or mind.mobile_goal.is_finite():
		return want
	return mind.kerb._way(mind.agent, want, pit, map)


func _way(e: EnemyAgent, want: Vector2, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var got: float = e.pos.distance_to(_was)
	_was = e.pos
	if _until >= 0 and e.melee() and _stays(e, pit):
		_until = -1
	if pit.tick < _until:
		_held = _held + 1 if got < e.arch.fight_speed_k * e.arch.speed_mps * STEP else 0
		if e.pos.distance_to(_goal) > ARRIVED_M and _held < WAIT_TICKS:
			return e.pos.direction_to(_goal) * e.arch.speed_mps
		_tries = _tries + 1 if _held >= WAIT_TICKS else 0  # the map did not know what is there
		_until = -1
		return _turn(e, want, pit, map) if _tries > 0 else want
	var inside: Vector2 = _inside(e.pos, want, pit.bounds)
	var stands: bool = got < want.length() * STEP
	_held = _held + 1 if stands and want.length() > PACE_MPS else 0
	_tries = 0 if got > want.length() * STEP else _tries
	if pit.tick < _rest and not _clear(e.pos, inside, map):
		return Vector2.ZERO
	if _held < WAIT_TICKS:
		return inside
	if _stays(e, pit):
		return inside if _clear(e.pos, inside, map) else Vector2.ZERO
	return _turn(e, want, pit, map)


## Another way for a stretch; ZERO when he has none (he stands, and looks again in WAIT_TICKS).
func _turn(e: EnemyAgent, want: Vector2, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	_held = 0
	_goal = _other_way(e, want, pit, map, _tries)
	if not _goal.is_finite():
		_rest = pit.tick + REST_TICKS
		return Vector2.ZERO
	_until = pit.tick + TURN_TICKS
	return e.pos.direction_to(_goal) * e.arch.speed_mps


## He can do his work from here.
static func _stays(e: EnemyAgent, pit: EnemyPit) -> bool:
	if e.melee():
		return e.sees and e.pos.distance_to(pit.rivet_pos) <= e.arch.attack_m + NEAR_M
	return e.has_shot_at(pit.rivet_pos) and SquadTactics.lane_open(e, pit)


## `want` without the part that leads out of the street he already stands at the edge of.
static func _inside(at: Vector2, want: Vector2, street: Rect2) -> Vector2:
	var step: Vector2 = want * SimClock.TICK_DT
	var to: Vector2 = (at + step).clamp(street.position, street.end)
	return Vector2(
		want.x if is_equal_approx(to.x, at.x + step.x) else 0.0,
		want.y if is_equal_approx(to.y, at.y + step.y) else 0.0
	)


static func _clear(at: Vector2, way_to: Vector2, map: GuardRouteMap) -> bool:
	return map.clear_line(at, at + way_to.normalized() * 0.7)


## A spot a stretch away with a free line to Rivet, the least turn from `want` first; else any he
## can walk to that does not lead the way he was held; INF when there is none.
static func _other_way(
	e: EnemyAgent, want: Vector2, pit: EnemyPit, map: GuardRouteMap, skip: int
) -> Vector2:
	var from: Vector2 = e.pos
	var second: Vector2 = Vector2.INF
	var street: Rect2 = pit.bounds.grow(-FoeWay.EDGE_M)
	for i: int in TURNS.size():
		var turn: float = TURNS[(i + skip) % TURNS.size()]
		var to: Vector2 = from + want.normalized().rotated(turn * PI) * STRETCH_M
		to = to.clamp(street.position, street.end)  # the kerb he stands on is no reason against it
		if from.distance_to(to) < 1.0 or not map.clear_line(from, to):
			continue
		e.pos = to
		var open: bool = SquadTactics.lane_open(e, pit) and map.sight_line(to, pit.rivet_pos)
		e.pos = from
		if open:
			return to
		if not second.is_finite():
			second = to
	return second
