class_name TorqueGait
extends RefCounted
## How Torque's body leaves the ground and meets it again (render only, stepped on the sim tick).
## A sprinter on spring legs never slides: beyond a prowl he BOUNDS. His dash in is a row of low
## bounds, the hop back one arc, the dart of a spin a skip, the wall-kick's second half one high
## LEAP, the lunge a low charge; a blow that shoves him is a SHOVE (his soles skid, no lift);
## forwards at speed he RUNS in low bounds (the walk cycle would blur);
## sideways or backwards at a prowl he SHUFFLES like a boxer (small quick skips, his guard to
## Rivet: a walk cycle drawn across its own travel is the slide this class exists to end). Each
## push-off, footfall, landing and skid is an event for the dust (TorqueDust); a landing plants
## him (a short squash). The card lifts, leans and squashes by what this says.

enum Kind { PROWL, BOUND, HOP, DART, LEAP, LUNGE, SHOVE, SHUFFLE, RUN }
enum Mark { PUSH, STEP, LAND, SKID }

## Slower than this he is not travelling (a turn on the spot, a nudge).
const MOVING_MPS: float = 1.5
## Ground covered per bound when the move gives no span of its own (the dash: one zig of his weave).
const STRIDE_M: Dictionary[Kind, float] = {
	Kind.BOUND: 2.4, Kind.LUNGE: 3.6, Kind.SHUFFLE: 0.55, Kind.RUN: 1.7
}
## A span longer than this is covered in equal bounds, not one floating arc.
const LONGEST_M: float = 3.4
## The top of a full bound (m); shorter spans rise in proportion (never under SHORT_K of it).
const LIFT_M: Dictionary[Kind, float] = {
	Kind.BOUND: 0.3,
	Kind.HOP: 0.45,
	Kind.DART: 0.4,
	Kind.LEAP: 1.2,
	Kind.LUNGE: 0.1,
	Kind.SHUFFLE: 0.09,
	Kind.RUN: 0.16
}
## Travel more than this far off his facing (cosine) is not a forward walk: he shuffles.
const FORWARD_DOT: float = 0.64
## Forwards faster than this the walk cycle would blur (1.4 m a cycle): he RUNS in low bounds.
const RUN_MPS: float = 4.5
## A skip or a running bound never lasts under this long (s): a fast shuffle lengthens its skips.
const SHORTEST_S: float = 0.15
const FULL_M: float = 2.6
const SHORT_K: float = 0.3
const PLANT_TICKS: int = 5
const PLANT_SQUASH: float = 0.86
const STRETCH: float = 0.06
## Lean into travel: radians at LEAN_FULL_MPS or faster; eased per tick.
const LEAN_MAX: float = 0.26
const LEAN_FULL_MPS: float = 18.0
const LEAN_EASE: float = 0.35
const SKID_EVERY: int = 3

var kind: Kind = Kind.PROWL
var lift_m: float = 0.0
var lean: float = 0.0
var squash: float = 1.0
## Bounds begun in this move (the card swaps the flight pose on it).
var bounds: int = 0
## Events since the last drain (TorqueDust takes them).
var marks: Array[Event] = []
var _at: Vector2 = Vector2.INF
var _run: float = 0.0
var _stride: float = FULL_M
var _top: float = 0.0
var _plant: int = 0
var _dir: Vector2 = Vector2.RIGHT
var _ticks: int = 0


## One mark his feet leave: where (m), which way he was travelling, how hard (0..1).
class Event:
	extends RefCounted
	var mark: Mark
	var at: Vector2
	var dir: Vector2
	var k: float
	var born: int = 0

	func _init(p_mark: Mark, p_at: Vector2, p_dir: Vector2, p_k: float) -> void:
		mark = p_mark
		at = p_at
		dir = p_dir
		k = p_k


static func airborne(k: Kind) -> bool:
	return k != Kind.PROWL and k != Kind.SHOVE


## A move that starts and ends without a kick of dust or a landing plant.
static func quiet(k: Kind) -> bool:
	return k == Kind.SHUFFLE or k == Kind.RUN


## One sim tick: the body is at `at` (m) and the fight says the move is `want`, covering `span_m`
## in all when the move knows it (the hop, a dart, the leap; 0 = unknown).
func step(at: Vector2, want: Kind, span_m: float = 0.0) -> void:
	var d: Vector2 = at - _at if _at.is_finite() else Vector2.ZERO
	_at = at
	var mps: float = d.length() / SimClock.TICK_DT
	if mps >= MOVING_MPS:
		_dir = d.normalized()
	var next: Kind = want if mps >= MOVING_MPS else Kind.PROWL
	if next != kind:
		_switch(next, at, span_m)
	if kind == Kind.SHUFFLE or kind == Kind.RUN:
		_stride = maxf(STRIDE_M[kind], mps * SHORTEST_S)
	_ticks += 1
	if airborne(kind):
		_fly(at, d.length())
	else:
		lift_m = 0.0
		if kind == Kind.SHOVE and _ticks % SKID_EVERY == 0:
			marks.append(Event.new(Mark.SKID, at, _dir, clampf(mps / LEAN_FULL_MPS, 0.0, 1.0)))
	_settle(mps)


## The arc of a bound of `stride` metres `run` metres in, topping out at `top`.
static func arc(run: float, stride: float, top: float) -> float:
	return top * sin(PI * fposmod(run / maxf(stride, 0.01), 1.0))


## The stride and top of a move covering `span_m`: equal bounds of at most LONGEST_M (the leap is
## always one arc), rising with their length.
static func plan(k: Kind, span_m: float) -> Vector2:
	var stride: float = STRIDE_M[k] if STRIDE_M.has(k) else FULL_M
	if span_m > 0.0:
		stride = span_m if k == Kind.LEAP else span_m / float(ceili(span_m / LONGEST_M))
	var whole: bool = k in [Kind.LEAP, Kind.SHUFFLE, Kind.RUN]
	var rise: float = 1.0 if whole else clampf(stride / FULL_M, SHORT_K, 1.0)
	var top: float = LIFT_M[k] if LIFT_M.has(k) else 0.0
	return Vector2(stride, top * rise)


func _switch(next: Kind, at: Vector2, span_m: float) -> void:
	if airborne(kind) and not quiet(kind):
		_plant = PLANT_TICKS
		marks.append(Event.new(Mark.LAND, at, _dir, clampf(_top / LIFT_M[Kind.HOP], 0.3, 1.0)))
	kind = next
	_ticks = 0
	_run = 0.0
	bounds = 0
	if airborne(next):
		var p: Vector2 = plan(next, span_m)
		_stride = p.x
		_top = p.y
		if not quiet(next):
			marks.append(Event.new(Mark.PUSH, at, _dir, clampf(_top / LIFT_M[Kind.HOP], 0.3, 1.0)))


func _fly(at: Vector2, moved: float) -> void:
	var before: int = floori(_run / _stride)
	_run += moved
	if floori(_run / _stride) > before:
		bounds += 1
		if kind != Kind.SHUFFLE:
			marks.append(Event.new(Mark.STEP, at, _dir, 0.3 if kind == Kind.RUN else 0.5))
	lift_m = arc(_run, _stride, _top)


func _settle(mps: float) -> void:
	var back: float = -0.6 if kind == Kind.SHOVE else (0.0 if kind == Kind.SHUFFLE else 1.0)
	var target: float = clampf(mps / LEAN_FULL_MPS, 0.0, 1.0) * LEAN_MAX * _dir.x * back
	lean = lerpf(lean, target, LEAN_EASE)
	if _plant > 0:
		_plant -= 1
		squash = lerpf(1.0, PLANT_SQUASH, float(_plant) / float(PLANT_TICKS))
	elif _top > 0.0 and airborne(kind):
		squash = 1.0 + STRETCH * lift_m / _top
	else:
		squash = 1.0


## A prowl forwards at RUN_MPS or more is a run.
static func runs(travel: Vector2, facing: Vector2) -> bool:
	return travel.length() >= RUN_MPS * SimClock.TICK_DT and not shuffles(travel, facing)


## A prowl that travels across or against `facing` is a shuffle, not a walk.
static func shuffles(travel: Vector2, facing: Vector2) -> bool:
	return (
		travel.length() >= MOVING_MPS * SimClock.TICK_DT
		and travel.normalized().dot(facing) < FORWARD_DOT
	)
