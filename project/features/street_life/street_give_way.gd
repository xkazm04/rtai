class_name StreetGiveWay
extends RefCounted
## One bystander making way for Rivet on his own feet (n45, `--bystander-steps-n45`). The spot is
## chosen once and walked to, instead of a goal dragged behind Rivet every tick. Rivet on the move:
## a step further out of his line, on the side he is already on. Rivet standing: away to the room
## the street keeps round him. No step ever closes in on Rivet: with no ground to give, he stands.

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
## This near Rivet himself no step of his may lead (0.6 m and a margin).
const KEEP_PX: float = 0.75 * PX
## How much of a walk is judged before it is taken (px).
const NEXT_PX: float = 4.0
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
	var to: Vector2 = _choose(env, pos, want, strip)
	if _closes_in(env, pos, pos + (to - pos).limit_length(NEXT_PX)):
		spot = pos  # the way there leads at him: stand and look
		return pos
	return to


func _choose(env: StreetEnv, pos: Vector2, want: Vector2, strip: Rect2) -> Vector2:
	var room: float = StreetLifeTable.shared().num(&"step_aside_m") * PX
	var moving: bool = env.going.length() > MOVING_PPS
	if not active():
		if not (_crowds(env, pos, room) or _crowds(env, want, room)):
			return want
		spot = _pick(env, pos, strip, room)
		_clear = 0
	elif moving and pos == spot and _crowds(env, pos, room):
		spot = _pick(env, pos, strip, room)  # he turned this way
	elif not moving and env.rivet.distance_to(spot) < room - 1.0:
		spot = _pick(env, pos, strip, room)  # he stopped beside him
	_clear = 0 if _crowds(env, want, room + SLACK_PX) else _clear + 1
	if _clear > LINGER:
		reset()
		return want
	return spot


## A step from `from` to `to` that brings him nearer to Rivet's line, or to Rivet, inside what is
## clear of it.
static func _closes_in(env: StreetEnv, from: Vector2, to: Vector2) -> bool:
	var moving: bool = env.going.length() > MOVING_PPS
	var near: float = _off_line(env, to) if moving else env.rivet.distance_to(to)
	var was: float = _off_line(env, from) if moving else env.rivet.distance_to(from)
	return near < (LINE_PX if moving else KEEP_PX) and near < was - 0.1


## In Rivet's way at `at`: near his line while he moves, within `room` of him while he stands.
static func _crowds(env: StreetEnv, at: Vector2, room: float) -> bool:
	if env.going.length() <= MOVING_PPS:
		return env.rivet.distance_to(at) < room
	return _off_line(env, at) < LINE_PX


static func _off_line(env: StreetEnv, at: Vector2) -> float:
	var end: Vector2 = env.rivet + env.going * AHEAD_S
	return Geometry2D.get_closest_point_to_segment(at, env.rivet, end).distance_to(at)


## Further off, never across: along the side of Rivet he is already on. `pos` = no ground to
## give there.
static func _pick(env: StreetEnv, pos: Vector2, strip: Rect2, room: float) -> Vector2:
	var side: float = 1.0 if pos.x >= env.rivet.x else -1.0
	if env.going.length() <= MOVING_PPS:
		var off: float = maxf((pos.x - env.rivet.x) * side, room)
		return Vector2(env.rivet.x + side * off, pos.y).clamp(strip.position, strip.end)
	var along: Vector2 = env.going.normalized()
	var across: Vector2 = along.orthogonal()
	var on_line: Vector2 = env.rivet + along * along.dot(pos - env.rivet)
	var lateral: float = across.dot(pos - env.rivet)
	var best: Vector2 = pos
	var gain: float = HAND_PX
	for way: Vector2 in [across, -across] as Array[Vector2]:
		if absf(lateral) > HAND_PX and way.dot(pos - on_line) < 0.0:
			continue  # the other side of him
		var at: Vector2 = on_line + way * LINE_PX + Vector2(side * BACK_PX, 0.0)
		at = at.clamp(strip.position, strip.end)
		if way.dot(at - pos) > gain:
			gain = way.dot(at - pos)
			best = at
	return best
