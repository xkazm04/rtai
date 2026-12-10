class_name KingMotion
extends RefCounted
## n37 grounding (render only, on the fight's ticks, no RNG): the King's drawn body answers his
## sim body. His card is one drawing per facing: the weight is in how it moves about his feet:
## - a lean into the way he travels (a spring: it overshoots and rocks back when he stops);
## - a bounding run above RUN_MPS (the dash, the charge): the walk rows would turn eight times a
##   second, so the legs take one row per footfall, BOUND_M apart, with a low hop between them;
## - a hop arc for the slam's leap (the height a jump of that length needs: g T^2 / 8), the
##   contact shadow shrinking under him (RigCastShadows.CAST_LIFT), a squash on landing;
## - a braced skid when something else moves him (Rivet's blade shoves him): standing legs, the
##   body thrown the way he slides, never the walk cycle.
## Footfalls, skids and landings are reported in `marks` for KingGroundFx (dust, scuffs).

enum Mode { STAND, WALK, BOUND, SKID, HOP }

const MOVING_MPS: float = 0.5
## A gain over this in one tick is a blow (his push-off gains 1.2 m/s a tick); its slide's ticks.
const KICK_MPS: float = 4.0
const KICK_TICKS: int = 14
const RUN_MPS: float = 8.0
const BOUND_M: float = 1.9  # metres between footfalls of the bounding run; the hop between
const BOUND_HOP_M: float = 0.16
const GRAVITY: float = 9.8
const HOP_MAX_M: float = 1.1
## A leap under this is lower, down to HOP_SPOT_K of the arc on the spot.
const HOP_FULL_M: float = 2.5
const HOP_SPOT_K: float = 0.45
const LEAN_WALK_DEG: float = 4.0
const LEAN_RUN_DEG: float = 15.0
const LEAN_SKID_DEG: float = 11.0
const LEAN_TELL_DEG: float = 8.0
const LEAN_BLOW_DEG: float = 10.0
## The lean's and the squash's springs (stiffness, damping): under-damped on purpose.
const LEAN_K: float = 240.0
const LEAN_D: float = 17.0
const SQUASH_K: float = 320.0
const SQUASH_D: float = 15.0
const SQUASH_LAND: float = -2.4
const SQUASH_START: float = -1.3
const SQUASH_STOP: float = -1.8
const SQUASH_HIT: float = -0.9
const SQUASH_MIN: float = 0.8
const SLUMP: float = 0.86
## A hit rocks him this hard away from the blow (radians/s into the lean's spring).
const ROCK: float = 3.2
const SQUASH_MAX: float = 1.12
## A skidding body scuffs the street every this many ticks.
const SKID_EVERY: int = 3

var mode: Mode = Mode.STAND
## Radians, + = clockwise on screen (he leans right).
var lean: float = 0.0
## The figure's height factor about his feet (1 = as drawn).
var squash: float = 1.0
## He sags (the stance broke: KingFooting): the squash rests at SLUMP until he is up.
var slump: bool = false
## Metres his feet are off the street.
var hop_m: float = 0.0
## The legs row a mode forces (-1 = the walk cycle's own).
var legs_row: int = -1
## What happened this step, for the dust: [kind, where (m), which way (unit)].
var marks: Array[Array] = []
var _lean_v: float = 0.0
var _squash_v: float = 0.0
var _at: Vector2 = Vector2.INF
var _speed: float = 0.0
var _bound: float = 0.0
var _skid_t: int = 0
var _kicked: int = 0


## The fight as it stands now, `ticks` sim ticks after the last call (a frame may span several).
func step(f: BossFight, ticks: int = 1) -> void:
	var dt: float = SimClock.TICK_DT * float(maxi(ticks, 1))
	var vel: Vector2 = (f.body.pos - _at) / dt if _at != Vector2.INF else Vector2.ZERO
	_at = f.body.pos
	var speed: float = vel.length()
	var was: Mode = mode
	mode = mode_of(f, speed)
	var km: KingMoves = f.moves as KingMoves
	var burst: bool = f.state == BossFight.State.ACTIVE or mode == Mode.HOP  # his charge, his leap
	burst = burst or (km != null and km.steps.left > 0)  # his sidestep, his cut-off
	var struck: bool = speed - _speed > KICK_MPS and not burst
	_kicked = KICK_TICKS if struck else maxi(_kicked - maxi(ticks, 1), 0)
	if _kicked > 0 and mode in [Mode.WALK, Mode.BOUND]:
		mode = Mode.SKID  # no push-off of his own gains this much in a tick: he was struck
	var dir: Vector2 = vel / speed if speed > 0.01 else Vector2.ZERO
	_events(f, was, dir)
	_bound_step(speed * float(maxi(ticks, 1)), dir, f.body.pos)
	hop_m = hop_of(f) if mode == Mode.HOP else bound_hop(_bound) if mode == Mode.BOUND else 0.0
	legs_row = _legs_row()
	_settle(deg_to_rad(lean_deg(f, mode, vel)), maxi(ticks, 1))
	_speed = speed


## A hit: he rocks `away` from it (its screen side) and gives under it.
func rock(away: Vector2) -> void:
	_lean_v += signf(away.x) * ROCK * maxf(absf(away.x), 0.35)
	_squash_v += SQUASH_HIT


## The springs, one sim tick at a time: the lean toward `want`, the squash back to 1.
func _settle(want: float, ticks: int) -> void:
	var dt: float = SimClock.TICK_DT
	for _i: int in ticks:
		_lean_v += ((want - lean) * LEAN_K - _lean_v * LEAN_D) * dt
		lean += _lean_v * dt
		var rest: float = SLUMP if slump else 1.0
		_squash_v += ((rest - squash) * SQUASH_K - _squash_v * SQUASH_D) * dt
		squash = clampf(squash + _squash_v * dt, SQUASH_MIN, SQUASH_MAX)


## What moves him this tick. He moves himself between blows, in a leap and in a charge; any
## other travel is somebody else's doing (a shove).
static func mode_of(f: BossFight, speed: float) -> Mode:
	var a: BossAttack = f.attack
	if f.state == BossFight.State.WINDUP and a != null and a.leap_m > 0.0 and f.locked:
		return Mode.HOP  # the slam is a jump even when its ring is at his own feet
	if speed <= MOVING_MPS:
		return Mode.STAND
	var charging: bool = a != null and a.shape == BossAttack.Shape.CHARGE
	var own: bool = f.state == BossFight.State.IDLE
	own = own or (charging and f.state in [BossFight.State.ACTIVE, BossFight.State.RECOVER])
	own = own or (f.state == BossFight.State.WINDUP and not f.locked)
	if not own:
		return Mode.SKID
	return Mode.BOUND if speed > RUN_MPS else Mode.WALK


## The lean he wants (degrees, + = right on screen): into his travel, back off the aim through a
## charging tell, into the blow while it is live.
static func lean_deg(f: BossFight, m: Mode, vel: Vector2) -> float:
	var speed: float = vel.length()
	var side: float = vel.x / speed if speed > 0.01 else 0.0
	match m:
		Mode.WALK:
			return side * LEAN_WALK_DEG * minf(speed / 5.0, 1.5)
		Mode.BOUND, Mode.HOP:
			return side * LEAN_RUN_DEG
		Mode.SKID:
			return side * LEAN_SKID_DEG * minf(speed / RUN_MPS, 1.0)
	var a: BossAttack = f.attack
	if a == null:
		return 0.0
	if f.state == BossFight.State.WINDUP and KingPoses.CHARGING.has(a.id):
		return -f.aim.x * LEAN_TELL_DEG * float(f.t) / float(maxi(a.windup, 1))
	if f.state == BossFight.State.ACTIVE and a.shape != BossAttack.Shape.NONE:
		return f.aim.x * LEAN_BLOW_DEG
	return 0.0


## The leap's height now (m): the arc a jump of its length needs, smaller for a short step.
static func hop_of(f: BossFight) -> float:
	var a: BossAttack = f.attack
	var from: int = 0 if a.lead > 0 else a.windup - a.lock
	var span: float = float(maxi(a.windup - from, 1))
	var u: float = clampf(float(f.t - from) / span, 0.0, 1.0)
	var top: float = minf(GRAVITY * pow(span * SimClock.TICK_DT, 2.0) / 8.0, HOP_MAX_M)
	var far: float = f.origin.distance_to(f.body.pos) / maxf(1.0 - u, 0.05)
	return top * clampf(far / HOP_FULL_M, HOP_SPOT_K, 1.0) * 4.0 * u * (1.0 - u)


## The low hop between two footfalls of the bounding run (`bound` counts footfalls).
static func bound_hop(bound: float) -> float:
	return BOUND_HOP_M * sin(PI * fposmod(bound, 1.0))


func _bound_step(speed: float, dir: Vector2, at: Vector2) -> void:
	if mode != Mode.BOUND:
		_bound = 0.0
		return
	var before: int = floori(_bound)
	_bound += speed * SimClock.TICK_DT / BOUND_M
	if floori(_bound) > before:
		marks.append([&"step", at, dir])


func _legs_row() -> int:
	match mode:
		Mode.BOUND:
			return 1 + posmod(floori(_bound), 4)
		Mode.SKID, Mode.HOP:
			return 0
	return -1


## The beats a mode change or a hit makes: a kick of the squash spring and a mark for the dust.
func _events(f: BossFight, was: Mode, dir: Vector2) -> void:
	if was == Mode.HOP and mode != Mode.HOP:
		_squash_v += SQUASH_LAND
		marks.append([&"land", f.body.pos, Vector2.ZERO])
	if mode == Mode.BOUND and was != Mode.BOUND:
		_squash_v += SQUASH_START
		marks.append([&"push", f.body.pos, dir])
	if mode == Mode.STAND and _speed > RUN_MPS * 0.5:
		_squash_v += SQUASH_STOP
		marks.append([&"stop", f.body.pos, dir])
	_skid_t = _skid_t + 1 if mode == Mode.SKID else 0
	if mode == Mode.SKID and _skid_t % SKID_EVERY == 1:
		marks.append([&"skid", f.body.pos, dir])
