class_name ServoReply3D
extends RefCounted
## Evidence consists of landed strikes in a sliding window, never button state
## or the equipped item. Commit one retaliation, then leave an ordinary cast.
const FLIGHT: int = 32
const STEP: float = .675
const SPREAD: float = .146
const PORT: float = .876
const GATE: int = 14
var casts: int
var blocked: int
var pierced: int
var close: bool
var axis: Vector2
var _history: Array[int] = []


func struck(d: DuelFighter3D) -> void:
	var inside: bool = d.distance() <= 4.32
	if close != inside:
		close = inside
		_history.clear()
	_history.append(d.tick)
	_trim(d.tick)


func _trim(tick: int) -> void:
	while _history and tick - _history[0] > ServoSpec3D.book().memory:
		@warning_ignore("return_value_discarded")
		_history.pop_front()


func choose(d: DuelFighter3D) -> DuelScore3D.Move:
	_trim(d.tick)
	if active(d) or _history.size() < 2:
		return null
	var id: StringName = &"shear" if close else &"mailshot"
	if close and d.distance() > 5.3:
		return null
	if not close and _history.size() >= 3 and _history[-1] - _history[-3] <= 11:
		id = &"salvo"
	_history.clear()
	casts += 1
	axis = d.boss.direction_to(d.player)
	d.brain.reason = id
	return ServoSpec3D.book().replies[id]


func guard(d: DuelFighter3D) -> bool:
	return closed(d) and axis.dot(d.boss.direction_to(d.player)) >= .55


static func closed(d: DuelFighter3D) -> bool:
	return (
		active(d) and d.broken == 0 and d.left >= GATE and d.duration - d.left >= 9 and d.hull > 0
	)


static func active(d: DuelFighter3D) -> bool:
	return d.move.id in ServoSpec3D.REPLIES


static func ranged(d: DuelFighter3D) -> bool:
	return d.move.id == &"mailshot" or d.move.id == &"salvo"


static func shot(d: DuelFighter3D, i: int, at: int) -> Vector2:
	var angle: float = i * SPREAD
	var direction := d.pattern.forward * cos(angle) + d.pattern.right() * sin(angle)
	return d.pattern.origin + d.pattern.right() * PORT * i + direction * (1.71 + at * STEP)


static func touches(d: DuelFighter3D, at: int) -> bool:
	var sides: int = 1 if d.move.id == &"salvo" else 0
	for i: int in range(-sides, sides + 1):
		if d.player.distance_to(shot(d, i, at)) <= d.move.reach:
			return true
	return false
