class_name ServoStrike
extends RefCounted
## Servo's rotor blows on the rig (--boss-brain rows; render only, reads the fight): the swipe
## throws the right pad out and across his front, the backhand the left one, the spin holds both
## out wide and turns the whole body once, the hop tucks them in. Every other attack, and the
## fight with the flag off, gets zero, so the rig stands as before.

## The pad that leads each one-pad blow (+1 = his right, ServoRig's side).
const LEAD: Dictionary[StringName, float] = {&"rotor_swipe": 1.0, &"rotor_backhand": -1.0}
const SPIN: StringName = &"rotor_spin"
const HOP: StringName = &"rotor_hop"
## The pull-back through the tell and the throw in the active window (metres).
const BACK_M: float = 0.7
const OUT_M: float = 0.9
const THROW_M: float = 1.5
const ACROSS_M: float = 2.6
## The spin: how far the pads stand out, and the ticks of wind-down the turn still runs.
const SPIN_OUT_M: float = 1.3
const SPIN_TAIL: int = 14
const HOP_IN_M: float = 0.5
const BUSY: Array[BossFight.State] = [
	BossFight.State.WINDUP, BossFight.State.ACTIVE, BossFight.State.RECOVER
]


## Pad `out` metres to the side (its sign is the side), from the rig's centre: its rest ahead of
## the wing, plus the blow's reach.
static func pad(f: BossFight, out: float, fwd: Vector2, side: Vector2) -> Vector2:
	return side * out + fwd * ServoRig.PAD_AHEAD_M + reach(f, signf(out), fwd, side)


## The offset of pad `s` (-1 / +1) from its rest (metres), `fwd` and `side` the rig's axes.
static func reach(f: BossFight, s: float, fwd: Vector2, side: Vector2) -> Vector2:
	if f.attack == null or f.state not in BUSY:
		return Vector2.ZERO
	var k: float = _tell_k(f)
	var hit: float = _hit_k(f)
	if f.attack.id == SPIN:
		return side * s * SPIN_OUT_M * maxf(k, hit) - fwd * BACK_M * maxf(k, hit)
	if f.attack.id == HOP:
		return -side * s * HOP_IN_M * k
	if LEAD.get(f.attack.id, 0.0) != s:
		return Vector2.ZERO
	var back: Vector2 = (side * s * OUT_M - fwd * BACK_M) * k
	return back.lerp(fwd * THROW_M - side * s * ACROSS_M, hit)


## The rig's facing: turned once round through the spin's active window and the first ticks of
## its wind-down.
static func turn(f: BossFight, fwd: Vector2) -> Vector2:
	if f.attack == null or f.attack.id != SPIN:
		return fwd
	var span: float = float(f.attack.active + SPIN_TAIL)
	if f.state == BossFight.State.ACTIVE:
		return fwd.rotated(TAU * float(f.t) / span)
	if f.state == BossFight.State.RECOVER and f.t < SPIN_TAIL:
		return fwd.rotated(TAU * float(f.attack.active + f.t) / span)
	return fwd


## 0..1 through the tell (eased: most of the pull-back comes early), 0 outside it.
static func _tell_k(f: BossFight) -> float:
	if f.state != BossFight.State.WINDUP:
		return 0.0
	return sqrt(clampf(float(f.t) / float(maxi(f.attack.windup, 1)), 0.0, 1.0))


## 1 in the active window, easing back to 0 over the recovery.
static func _hit_k(f: BossFight) -> float:
	if f.state == BossFight.State.ACTIVE:
		return 1.0
	if f.state == BossFight.State.RECOVER:
		return maxf(1.0 - float(f.t) / float(maxi(f.attack.recovery, 1)), 0.0)
	return 0.0
