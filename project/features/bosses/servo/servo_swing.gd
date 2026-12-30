class_name ServoSwing
extends RefCounted
## --servo-look-n45 (render only, reads the fight each sim tick): Servo's blows travel. Without it a
## pad stands wound up in one picture and 6 m further on, thrown, in the next, and his backhand's
## pad stops in front of him while the blow still bites 75 degrees to either side. Here every blow
## leaves its wind-up SWING ticks before it lands and arrives on the tick it can bite. The pad of a
## swipe or a backhand swings round him in an arc, meets Rivet where the blow meets him and rakes
## after him as far as the blow reaches (its own cone, no further), then comes home. In the vault he
## turns round in the air, so he lands facing Rivet instead of being turned in one picture.

const FLAG: String = "--servo-look-n45"
## The ticks a blow is on its way, all of them inside the wind-up, and how it gathers speed.
const SWING: int = 8
const GATHER: float = 1.15
## How fast the pad rakes after Rivet through the active window (radians and metres a tick), and
## how far it swings on past him once it has bitten (radians a tick).
const RAKE: float = 0.16
const RAKE_M: float = 0.35
const PAST: float = 0.05
## The pad's middle stops this far short of Rivet's, and never nearer to Servo than NEAR_M.
const SHORT_M: float = 0.6
const NEAR_M: float = 2.4
## How much of the pad's way round the body goes with it, and the most of it (radians).
const BODY_K: float = 0.35
const BODY_MOST: float = 0.4
## The fastest his drawn body turns (radians a tick): a blow at a Rivet behind him turns him 130
## degrees in one tick, which is over long before that blow lands.
const TURN: float = 0.3
## He comes down on a crate and the arena puts him beside it, up to 1.8 m away, on the tick his blow
## bites. More than SHOVED_M in a tick (no move of his own is that fast) he slides there instead:
## this share of the way is left after each tick. Past MOVED_M it is no push.
const SHOVED_M: float = 0.55
const MOVED_M: float = 4.0
const SLIDE_K: float = 0.8
## Both pads of a dash: tucked in the tell, together in front of him as he flies.
const RAM_IN_M: float = 1.35
const RAM_AHEAD_M: float = 0.9

static var forced: int = -1

## Where the pad is about him: radians off his aim, metres from his middle.
var bearing: float = 0.0
var out_m: float = NEAR_M
## How far from his own place he is drawn (m).
var slip: Vector2 = Vector2.ZERO
var _last: Vector2 = Vector2.INF
var _on: bool = on()
var _face: Vector2 = Vector2.ZERO


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


## 0 in the held wind-up .. 1 on the first tick the blow can bite; 0 with the switch off.
static func share(f: BossFight) -> float:
	if f.attack == null or not on():
		return 0.0
	var gone: int = -1
	if f.state == BossFight.State.WINDUP:
		gone = f.t - (f.attack.windup - SWING)
	elif f.state == BossFight.State.ACTIVE:
		gone = SWING + f.t
	return pow(clampf(float(gone) / float(SWING + 1), 0.0, 1.0), GATHER)


## The vault: how far round he has turned in the air (radians). He lands turned (ServoKit).
static func flip(f: BossFight) -> float:
	if f.attack == null or f.attack.id != ServoStrike.VAULT or not on():
		return 0.0
	if f.state == BossFight.State.ACTIVE:
		return PI if f.t < 1 else 0.0
	if f.state != BossFight.State.WINDUP:
		return 0.0
	var from: float = roundf(f.attack.windup * ServoKit.VAULT_FROM)
	return PI * smoothstep(from, float(f.attack.windup), float(f.t))


## The side (-1 / +1) whose pad swings in an arc now, 0 for every other blow and between blows.
func side_of(f: BossFight) -> float:
	if not _on or f.attack == null or f.state not in ServoStrike.BUSY:
		return 0.0
	return ServoStrike.LEAD.get(f.attack.id, 0.0)


## One sim tick: which way he is drawn, and where the pad has to be. On its way it heads for
## Rivet; from the first tick that bites it can only rake after him.
func step(f: BossFight) -> void:
	if not _on:
		return
	_slide(f.body.pos)
	var faced: Vector2 = f.body.facing.rotated(flip(f))
	var off: float = _face.angle_to(faced) if _face != Vector2.ZERO else 0.0
	_face = faced.rotated(clampf(off, -TURN, TURN) - off)
	if side_of(f) == 0.0 or f.state == BossFight.State.RECOVER:
		return
	var rel: Vector2 = f.brain.seen.rel if f.brain != null else f.aim * f.attack.range_m
	rel -= slip
	var half: float = deg_to_rad(f.attack.arc_deg) * 0.5
	var to: float = clampf(f.aim.angle_to(rel), -half, half)
	var far: float = clampf(rel.length() - SHORT_M, NEAR_M, f.attack.range_m)
	if share(f) < 1.0:
		bearing = to
		out_m = far
	elif f.landed:
		bearing = clampf(bearing + side_of(f) * PAST, -half, half)
	else:
		bearing = move_toward(bearing, to, RAKE)
		out_m = move_toward(out_m, far, RAKE_M)


## The drawn facing: coiled away from the pad, then round with it, then home.
func facing(f: BossFight) -> Vector2:
	if not _on:
		return ServoStrike.turn(f, f.body.facing)
	var fwd: Vector2 = _face if _face != Vector2.ZERO else f.body.facing
	var s: float = side_of(f)
	if s == 0.0:
		return ServoStrike.turn(f, fwd)
	var with: float = clampf(bearing * BODY_K, -BODY_MOST, BODY_MOST)
	var k: float = ServoStrike.tell_k(f)
	return fwd.rotated(lerpf(-s * ServoStrike.TWIST_RAD * k * k, with, ServoStrike.hit_k(f)))


## The swinging pad `s` (side_of) on the floor (m), for a body drawn at `o` facing `fwd`.
func pad(f: BossFight, s: float, o: Vector2, fwd: Vector2) -> Vector2:
	var side: Vector2 = fwd.orthogonal()
	var k: float = ServoStrike.hit_k(f)
	var from: Vector2 = side * s * ServoRig.PAD_OUT_M + fwd * ServoRig.PAD_AHEAD_M
	from += (side * s * ServoStrike.SWIPE_OUT_M - fwd * ServoStrike.BACK_M) * ServoStrike.tell_k(f)
	var a0: float = f.aim.angle_to(from)
	if a0 * s > 0.0 and absf(a0) > PI * 0.5:
		a0 -= TAU * signf(a0)  # wound past his back: it still comes round its own side
	var at: Vector2 = f.aim.rotated(lerpf(a0, bearing, k)) * lerpf(from.length(), out_m, k)
	return o.lerp(f.body.pos + slip, k) + at


func _slide(at: Vector2) -> void:
	slip *= SLIDE_K
	var by: Vector2 = at - _last if _last.is_finite() else Vector2.ZERO
	_last = at
	if by.length() > SHOVED_M and by.length() < MOVED_M:
		slip -= by * SLIDE_K
