class_name StreetGiveWay
extends RefCounted
## One bystander making way for Rivet on his own feet (n45, `--bystander-steps-n45`). The spot is
## chosen once and walked to, instead of a goal dragged behind Rivet every tick. Rivet on the move:
## a step out of his line. Rivet standing: away to the room the street keeps round him.

const PX: float = SimConst.PX_PER_M
## A goal this near is where he is (px): as before, and with real steps under a hand's width.
const SNAP_PX: float = 5.0
const HAND_PX: float = 2.5
## Rivet faster than this is on his way somewhere.
const MOVING_PPS: float = 1.5 * PX
## How far ahead his line is looked along (s), and how far to its side still counts as in it.
const AHEAD_S: float = 0.7
const LINE_PX: float = 1.1 * PX
## The half step along the pavement that goes with the step to the side.
const BACK_PX: float = 0.4 * PX
## What a metre walked weighs against a metre of clearance when the side is chosen.
const WALK_COST: float = 0.35
## He goes back once Rivet is this much further off than he had to be, and a moment more.
const SLACK_PX: float = 0.6 * PX
const LINGER: int = 20

## Where he is going, or waits, out of the way; NOWHERE while nobody is in it.
var spot: Vector2 = StreetEnv.NOWHERE
## How far he may shift without a step.
var snap_px: float = SNAP_PX
var _clear: int = 0


func active() -> bool:
	return spot != StreetEnv.NOWHERE


func reset() -> void:
	spot = StreetEnv.NOWHERE
	_clear = 0


## Where he should be this tick: `want` while Rivet leaves it and him alone, else the spot aside.
## With the switch off: out of Rivet's way of it as before, to be set straight there.
func goal(env: StreetEnv, pos: Vector2, want: Vector2, strip: Rect2) -> Vector2:
	snap_px = HAND_PX if env.give_way else SNAP_PX
	if not env.give_way:
		return env.aside(want, strip)
	if env.rivet == StreetEnv.NOWHERE:
		reset()
		return want
	var room: float = StreetLifeTable.shared().num(&"step_aside_m") * PX
	var moving: bool = env.going.length() > MOVING_PPS
	if not active():
		if not (_crowds(env, pos, room) or _crowds(env, want, room)):
			return want
		spot = _pick(env, pos, strip, room)
		_clear = 0
	elif not moving and env.rivet.distance_to(spot) < room - 1.0:
		spot = _pick(env, pos, strip, room)  # he stopped beside him
	_clear = 0 if _crowds(env, want, room + SLACK_PX) else _clear + 1
	if _clear > LINGER:
		reset()
		return want
	return spot


## In Rivet's way at `at`: near his line while he moves, within `room` of him while he stands.
static func _crowds(env: StreetEnv, at: Vector2, room: float) -> bool:
	if env.going.length() <= MOVING_PPS:
		return env.rivet.distance_to(at) < room
	return _off_line(env, at) < LINE_PX


static func _off_line(env: StreetEnv, at: Vector2) -> float:
	var end: Vector2 = env.rivet + env.going * AHEAD_S
	return Geometry2D.get_closest_point_to_segment(at, env.rivet, end).distance_to(at)


static func _pick(env: StreetEnv, pos: Vector2, strip: Rect2, room: float) -> Vector2:
	var side: float = 1.0 if pos.x >= env.rivet.x else -1.0
	if env.going.length() <= MOVING_PPS:
		return Vector2(env.rivet.x + side * room, pos.y).clamp(strip.position, strip.end)
	# Out of his line, to whichever side the pavement gives more room for the shorter walk.
	var across: Vector2 = env.going.orthogonal().normalized()
	var on_line: Vector2 = (
		env.rivet + env.going.normalized() * env.going.normalized().dot(pos - env.rivet)
	)
	var best: Vector2 = pos
	var most: float = -INF
	for way: Vector2 in [across, -across] as Array[Vector2]:
		var at: Vector2 = on_line + way * LINE_PX + Vector2(side * BACK_PX, 0.0)
		at = at.clamp(strip.position, strip.end)
		var worth: float = minf(_off_line(env, at), LINE_PX) - WALK_COST * pos.distance_to(at)
		if worth > most:
			most = worth
			best = at
	return best
