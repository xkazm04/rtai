class_name SilentDispatch06
extends RefCounted
## A patrol only receives a point supplied by a sound or an observing partner.
## A known decoy gets one investigator. A live sighting takes precedence.
const MAX_GAP: float = 11.6
const REPEAT_RADIUS: float = 2.64
var decoy := Vector2.INF
var shared := Vector2.INF
var shared_for: int = 0
var relays: int = 0
var repeats: int = 0
var responder: int = -1


func reset() -> void:
	decoy = Vector2.INF
	shared = Vector2.INF
	shared_for = 0
	responder = -1


func choose(guards: Array[SilentWarden06], point: Vector2, radius: float) -> int:
	var next: int = prediction(guards, point, radius)
	decoy = point
	repeats += int(next != -1)
	return next


func prediction(guards: Array[SilentWarden06], point: Vector2, radius: float) -> int:
	if point.distance_squared_to(decoy) < REPEAT_RADIUS * REPEAT_RADIUS:
		return _nearest(guards, point, radius, -1)
	return -1


func observe(roof: SilentDeck06, guards: Array[SilentWarden06], pos: Vector2) -> void:
	shared_for = maxi(0, shared_for - 1)
	if shared_for > 0:
		return
	for i: int in guards.size():
		var witness: SilentWarden06 = guards[i]
		if not witness.sees or witness.certainty < .56 or witness.scrapped:
			continue
		var second: int = _nearest(guards, witness.at, MAX_GAP, i)
		if second < 0:
			continue
		if guards[second].listen(roof, pos):
			shared = pos
			shared_for = 163
			relays += 1
			responder = second
			return


func _nearest(guards: Array[SilentWarden06], point: Vector2, radius: float, skip: int) -> int:
	var best: int = -2
	var farthest: float = radius * radius
	for i: int in guards.size():
		var guard: SilentWarden06 = guards[i]
		if i == skip or guard.scrapped or guard.sees:
			continue
		var d: float = guard.at.distance_squared_to(point)
		if d < farthest:
			farthest = d
			best = i
	return best
