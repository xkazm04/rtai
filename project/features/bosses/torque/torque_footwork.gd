class_name TorqueFootwork
extends RefCounted
## Torque's feet between his blows (--boss-brain only; torque.json `phrase`). In a breath he
## PROWLS: off to the edge of Rivet's reach, circling him at a walk, always facing him. Out of a
## breath he STEPS IN: one quick bound to his striking distance, and the phrase begins there.
## A walk that cover stops (a car or a crate between him and a far Rivet) goes ROUND it: the
## brain's own walk has no detour, and he stood against the car for good.

## He has not got STUCK_M away from a spot for STUCK_TICKS: cover holds him.
const STUCK_M: float = 0.6
const STUCK_TICKS: int = 30
const DETOUR_TICKS: int = 50

var tuning: TorqueTuning
## Ticks of step-in left.
var step_left: int = 0
var steps: int = 0
var detours: int = 0
var _stuck: int = 0
var _detour: int = 0
var _side: float = 1.0
var _anchor: Vector2 = Vector2.INF


func _init(p_tuning: TorqueTuning) -> void:
	tuning = p_tuning


## One tick of the breath: hold `keep` metres, circle to `side`, face Rivet.
func prowl(f: BossFight, brain: BossBrain, side: float, keep: float) -> void:
	var read: BossRead = brain.seen
	var to: Vector2 = read.rel / read.dist if read.dist > 0.01 else f.body.facing
	brain.mover.face(f, brain, to)
	f.body.pos += prowl_move(to, read.dist, side, keep) * tuning.prowl_mps * SimClock.TICK_DT


## The prowl's unit move: in or out toward `keep` (full speed a metre off it), plus the circle.
func prowl_move(to: Vector2, dist: float, side: float, keep: float) -> Vector2:
	var radial: float = clampf(dist - keep, -1.0, 1.0)
	return (to * radial + to.orthogonal() * side * tuning.prowl_strafe_k).limit_length(1.0)


## The breath is over with Rivet `dist` away: a step-in begins when he stands more than
## step_min_m outside `keep` (and not so far that the dash is the answer). Returns its ticks.
func begin_step(dist: float, keep: float, dash_m: float) -> int:
	var gap: float = dist - keep
	if gap < tuning.step_min_m or dist > dash_m:
		return 0
	step_left = maxi(BossAttack.ticks(gap / tuning.step_mps), 1)
	steps += 1
	return step_left


## One tick of the step-in (it re-aims; it stops at `keep`).
func step_in(f: BossFight, brain: BossBrain, keep: float) -> void:
	var read: BossRead = brain.seen
	var to: Vector2 = read.rel / read.dist if read.dist > 0.01 else f.body.facing
	step_left = step_left - 1 if read.dist > keep else 0
	f.body.facing = to
	f.body.pos += to * minf(tuning.step_mps * SimClock.TICK_DT, maxf(read.dist - keep, 0.0))


func stepping() -> bool:
	return step_left > 0


## After the brain's walk this tick: he meant to close on a Rivet beyond `keep` and stands where
## he stood STUCK_TICKS ago (cover pushed him back): go round it for DETOUR_TICKS, swapping the
## side each time. `from`: where he stood before this tick's walk.
func unstick(f: BossFight, brain: BossBrain, from: Vector2, keep: float) -> void:
	var read: BossRead = brain.seen
	if read.dist <= keep + 1.0:
		_stuck = 0
		_detour = 0
		return
	if _detour > 0:
		_detour -= 1
		var to: Vector2 = read.rel / read.dist
		var way: Vector2 = (to * 0.25 + to.orthogonal() * _side).normalized()
		f.body.pos = from + way * tuning.detour_mps * SimClock.TICK_DT
		return
	_stuck = _stuck + 1 if _anchor.distance_to(f.body.pos) < STUCK_M else 0
	if _stuck == 0:
		_anchor = f.body.pos
	if _stuck >= STUCK_TICKS:
		_stuck = 0
		_detour = DETOUR_TICKS
		_side = -_side
		detours += 1
