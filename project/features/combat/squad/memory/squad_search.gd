class_name SquadSearch
extends RefCounted
## n43 hunters: how the squad looks for a Rivet it lost. It asks where he can be HIDING: the far
## side of every prop near the last place he was seen or heard, judged from the eye that lost him,
## and the last place itself. Each blind member takes the nearest place nobody else has; a place is
## done when a member stands close with a line to it. When all are done the circle widens. So the
## squad clears a street box by box, and ground it has cleared is safe until it has a new clue.
## (The rival, SquadSight's four spots round the last place on a two-second turn, walked men past
## the box he stood behind: docs/night/2026-12-22/n43-hunters.)

const PLAN_TICKS: int = 12
const REACH_M: float = 8.0
const WIDEN_M: float = 5.0
const WIDEST: int = 3
const MAX_PLACES: int = 14
## Corner spots stand this far off a prop's corner: body and a step.
const OFF_M: float = 0.9
const CLEAR_M: float = 3.0
const LOOK_M: float = 7.0
## A place against his heading counts as this much farther off.
const BACK_M: float = 4.0
## A place nobody can get to is given up after this long.
const TRY_TICKS: int = 6 * SimClock.TICK_RATE
## This close to a place is having looked at it, line or not.
const THERE_M: float = 1.2

## The rival, for the comparison only: SquadSight's four spots on a two-second turn.
static var fan: bool = false

## Where the member stood that saw him last.
var eye: Vector2 = Vector2.INF
var places: Array[Vector2] = []
var cleared: Array[bool] = []
## Member id -> index in `places`, and the tick it was sent there.
var given: Dictionary[int, int] = {}
var _sent: Dictionary[int, int] = {}
var _wide: int = 0
var _boxes: Array[Rect2] = []
var _fresh: bool = true


func clear() -> void:
	places.clear()
	cleared.clear()
	given.clear()
	_wide = 0
	_fresh = true


## Once per tick while he is lost.
func plan(pit: EnemyPit, map: GuardRouteMap, spot: Vector2, heading: Vector2) -> void:
	if not _fresh and pit.tick % PLAN_TICKS != 0:
		return
	if _fresh:
		_find(pit, map, spot, heading)
	_look(pit, map)
	if not cleared.has(false) and _wide < WIDEST:
		_wide += 1
		_find(pit, map, spot, heading)
		_look(pit, map)
	_give(pit)


## The place member `e` believes he may be: its own, else a watch post beside the last spot.
func spot_of(e: EnemyAgent, spot: Vector2, heading: Vector2, blind: int = 0) -> Vector2:
	if fan:
		@warning_ignore("integer_division")
		var k: int = (e.id + (blind - SquadSight.LOST_TICKS) / SquadSight.LEG_TICKS) % 4
		var to: Vector2 = heading if heading != Vector2.ZERO else Vector2.RIGHT
		var side: Array[Vector2] = [Vector2.ZERO, to, to.orthogonal(), -to.orthogonal()]
		return spot + side[k] * SquadSight.FAN_M
	if given.has(e.id):
		return places[given[e.id]]
	var on: Vector2 = heading if heading != Vector2.ZERO else Vector2.RIGHT
	return spot + on.rotated(TAU * float(e.id % 5) / 5.0) * CLEAR_M


func _find(pit: EnemyPit, map: GuardRouteMap, spot: Vector2, heading: Vector2) -> void:
	_fresh = false
	var reach: float = REACH_M + WIDEN_M * _wide
	var found: Array[Vector2] = []
	if _wide == 0:
		found.append(spot)
	var budget: int = map.cover_searches
	_boxes = map.boxes_near(spot, reach)
	for box: Rect2 in _boxes:
		var hide: Vector2 = _behind(box, spot, reach, pit, map)
		if hide.is_finite() and not _known(hide, found) and not _known(hide, places):
			found.append(hide)
	map.cover_searches = budget
	found.sort_custom(
		func(a: Vector2, b: Vector2) -> bool:
			return _cost(a, spot, heading) < _cost(b, spot, heading)
	)
	for at: Vector2 in found:
		if places.size() >= MAX_PLACES * (1 + _wide):
			break
		places.append(at)
		cleared.append(false)


## The corner or far side of `box` nearest `spot` that the eye which lost him could not see.
func _behind(box: Rect2, spot: Vector2, reach: float, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var from: Vector2 = eye if eye.is_finite() else spot
	var g: Rect2 = box.grow(OFF_M)
	var tries: Array[Vector2] = [
		EnemySenses.cover_spot(box, from, 0.35),
		g.position,
		Vector2(g.end.x, g.position.y),
		g.end,
		Vector2(g.position.x, g.end.y)
	]
	var best: Vector2 = Vector2.INF
	for at: Vector2 in tries:
		if not at.is_finite() or not pit.bounds.has_point(at) or at.distance_to(spot) > reach:
			continue
		if map.clear_line(from, at) or _solid(at):
			continue
		if not best.is_finite() or at.distance_to(spot) < best.distance_to(spot):
			best = at
	return best


func _solid(at: Vector2) -> bool:
	for box: Rect2 in _boxes:
		if box.grow(0.3).has_point(at):
			return true
	return false


static func _known(at: Vector2, among: Array[Vector2]) -> bool:
	for p: Vector2 in among:
		if p.distance_to(at) < 1.5:
			return true
	return false


static func _cost(at: Vector2, spot: Vector2, heading: Vector2) -> float:
	var back: bool = heading != Vector2.ZERO and (at - spot).dot(heading) < 0.0
	return at.distance_to(spot) + (BACK_M if back else 0.0)


func _look(pit: EnemyPit, map: GuardRouteMap) -> void:
	for i: int in places.size():
		if cleared[i]:
			continue
		for e: EnemyAgent in pit.agents:
			var d: float = e.pos.distance_to(places[i])
			if d <= THERE_M or (d <= LOOK_M and map.clear_line(e.pos, places[i])):
				cleared[i] = true
				break


## Every member without an open place takes the nearest one nobody else is on, in id order.
func _give(pit: EnemyPit) -> void:
	var taken: Dictionary[int, bool] = {}
	for id: int in given.keys():
		cleared[given[id]] = cleared[given[id]] or pit.tick - _sent[id] > TRY_TICKS
		if cleared[given[id]]:
			@warning_ignore("return_value_discarded")
			given.erase(id)
		else:
			taken[given[id]] = true
	for e: EnemyAgent in pit.agents:
		if given.has(e.id) or e.arch.speed_mps <= 0.0:
			continue
		var best: int = -1
		var best_d: float = INF
		for i: int in places.size():
			var d: float = e.pos.distance_to(places[i]) + 0.5 * i
			if not cleared[i] and not taken.has(i) and d < best_d:
				best = i
				best_d = d
		if best >= 0:
			given[e.id] = best
			_sent[e.id] = pit.tick
			taken[best] = true


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(places.size())
	out.put_32(_wide)
	for id: int in given:
		out.put_32(id)
		out.put_32(given[id])
