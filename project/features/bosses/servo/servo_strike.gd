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
const THROW_M: float = 1.5
const ACROSS_M: float = 2.6
## The spin: how far the pads stand out, and the ticks of wind-down the turn still runs.
const SPIN_OUT_M: float = 1.3
const SPIN_TAIL: int = 14
const HOP_IN_M: float = 0.5
## n37 kit. The thrust: the right pad pulls back to his centre line and stabs LANCE_OUT_M ahead.
## The slam: both pads meet over his head (SLAM_UP_M high) and come down on the ring. The vault
## tucks like the hop. The break-off throws both pads forward (they blow him back).
const LANCE: StringName = &"rotor_lance"
const SLAM: StringName = &"pad_slam"
const VAULT: StringName = &"rotor_vault"
const BACKSTEP: StringName = &"rotor_backstep"
const LANCE_BACK_M: float = 1.2
## n38 c12: the drawn-back pad stays out at his side, in front of the wing (inward it went under
## his body and vanished at 32 px/m).
const LANCE_OUT_SIDE_M: float = 0.6
const LANCE_OUT_M: float = 4.2
const SLAM_IN_M: float = 1.2
const SLAM_UP_M: float = 1.3
const SLAM_APART_M: float = 1.1
const BLOW_M: float = 0.9
## n38 c12 (gap 1, zones off): three wind-ups told apart by the body at 32 px/m.
## The swipe and backhand COIL: the body twists away from the leading pad (TWIST_RAD at the
## tell's end) and the pad swings wide, then the twist snaps back as the blow lands.
## The thrust DRAWS BACK: the pad pulls straight back at his side and the body leans back.
## The led dash TUCKS: both pads come in tight to the body and the body leans into the lane.
const TWIST_RAD: float = 0.45
const SWIPE_OUT_M: float = 1.5
const DASH: StringName = &"rotor_dash_lead"
const DASH_IN_M: float = 0.9
## The tell's lean along the facing at its end (m): the rig's old -0.25 for every other tell.
const LEANS: Dictionary[StringName, float] = {
	&"rotor_lance": -0.7, &"rotor_dash_lead": 0.35, &"rotor_dash": 0.35
}
const LEAN_M: float = -0.25
## n39 bossart (--boss-poses): the tells are STRUCK, then held. A pose that grows over a 0.9 s
## wind-up has barely begun at 150 ms (the pose meter's tick 9: the led dash and the vault shared
## 87 % of their outline there), so the whole pull-back is reached in SNAP_TICKS and held.
const SNAP_TICKS: int = 12
## The vault's own tell: both pads swing back and out like arms before a jump, the body crouches
## back; the dash leans further into its lane. And the rack wings, his biggest shape, move:
## radians swept BACK (+) or cocked FORWARD (-) at the tell's end and in the active window.
const VAULT_BACK_M: float = 1.5
const VAULT_OUT_M: float = 0.5
const POSE_LEANS: Dictionary[StringName, float] = {
	&"rotor_vault": -0.6, &"rotor_hop": -0.6, &"rotor_dash_lead": 0.6, &"rotor_dash": 0.6
}
const WING_TELL: Dictionary[StringName, float] = {
	&"rotor_dash_lead": 0.6,
	&"rotor_dash": 0.6,
	&"rotor_dash_hot": 0.6,
	&"rotor_vault": -0.45,
	&"rotor_hop": -0.45,
	&"pad_slam": -0.35,
}
const WING_HIT: Dictionary[StringName, float] = {
	&"rotor_dash_lead": 0.75,
	&"rotor_dash": 0.75,
	&"rotor_dash_hot": 0.75,
	&"rotor_vault": 0.6,
	&"rotor_hop": 0.6,
	&"pad_slam": 0.3,
}
## A one-pad blow (the swipe, the backhand, the thrust) sweeps only its own side's wing back
## with the drawn pad, then throws it forward with the blow.
## The spin winds the wings like a pinwheel: one back, one forward, the way he will turn.
const SPIN_TWIST: float = 0.4
const WING_LEAD_TELL: float = 0.5
const WING_LEAD_HIT: float = -0.35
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
	if f.attack.id == HOP or f.attack.id == VAULT:
		if BossPoseFlag.on():
			return (-fwd * VAULT_BACK_M + side * s * VAULT_OUT_M) * k
		return -side * s * HOP_IN_M * k
	if f.attack.id == SLAM:
		return _slam(f, s, fwd, side, k, hit)
	if f.attack.id == BACKSTEP:
		return fwd * BLOW_M * maxf(k, hit)
	if f.attack.id == DASH and f.state == BossFight.State.WINDUP:
		return -side * s * DASH_IN_M * k
	if f.attack.id == LANCE and s > 0.0:
		var pull: Vector2 = (-fwd * LANCE_BACK_M + side * s * LANCE_OUT_SIDE_M) * k
		return pull.lerp(fwd * LANCE_OUT_M - side * s * ServoRig.PAD_OUT_M, hit)
	if LEAD.get(f.attack.id, 0.0) != s:
		return Vector2.ZERO
	var back: Vector2 = (side * s * SWIPE_OUT_M - fwd * BACK_M) * k
	return back.lerp(fwd * THROW_M - side * s * ACROSS_M, hit)


## The slam: the pads come in over his head through the tell, then land SLAM_APART_M either side
## of the ring's centre (the fight's origin: where the blow was told).
static func _slam(
	f: BossFight, s: float, fwd: Vector2, side: Vector2, k: float, hit: float
) -> Vector2:
	var up: Vector2 = (-side * s * SLAM_IN_M - fwd * BACK_M) * k
	var ahead: float = f.origin.distance_to(f.body.pos) - ServoRig.PAD_AHEAD_M
	var down: Vector2 = fwd * ahead - side * s * (ServoRig.PAD_OUT_M - SLAM_APART_M)
	return up.lerp(down, hit)


## How high pad `s` is carried over its rest (m): the slam's pads rise through its tell.
static func lift(f: BossFight) -> float:
	if f.attack == null or f.attack.id != SLAM or f.state != BossFight.State.WINDUP:
		return 0.0
	return SLAM_UP_M * _tell_k(f)


## The rig's facing: turned once round through the spin's active window and the first ticks of
## its wind-down; coiled away from the leading pad through a swipe's or backhand's tell.
static func turn(f: BossFight, fwd: Vector2) -> Vector2:
	if f.attack != null and LEAD.has(f.attack.id):
		return fwd.rotated(-LEAD[f.attack.id] * TWIST_RAD * _tell_k(f) * _tell_k(f))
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
	var span: int = maxi(f.attack.windup, 1)
	if BossPoseFlag.on():
		span = mini(span, SNAP_TICKS)
	return sqrt(clampf(float(f.t) / float(span), 0.0, 1.0))


## 1 in the active window, easing back to 0 over the recovery.
static func _hit_k(f: BossFight) -> float:
	if f.state == BossFight.State.ACTIVE:
		return 1.0
	if f.state == BossFight.State.RECOVER:
		return maxf(1.0 - float(f.t) / float(maxi(f.attack.recovery, 1)), 0.0)
	return 0.0


## The tell's lean along the facing (m) at share `k` of it (ServoRig._lean).
static func lean(f: BossFight, k: float) -> float:
	if BossPoseFlag.on():
		var own: float = POSE_LEANS.get(f.attack.id, LEANS.get(f.attack.id, LEAN_M))
		return own * _tell_k(f)
	return LEANS.get(f.attack.id, LEAN_M) * k


## n39 (--boss-poses): how far the rack wing on side `s` (-1 / +1) is swept back (+ radians) or
## cocked forward (-) by the blow now; 0 between blows and with the flag off.
static func sweep(f: BossFight, s: float) -> float:
	if f == null or f.attack == null or f.state not in BUSY or not BossPoseFlag.on():
		return 0.0
	var id: StringName = f.attack.id
	var tell: float = WING_TELL.get(id, 0.0)
	var hit: float = WING_HIT.get(id, 0.0)
	var lead: float = LEAD.get(id, 1.0 if id == LANCE else 0.0)
	if lead != 0.0:
		tell = WING_LEAD_TELL if lead == s else 0.0
		hit = WING_LEAD_HIT if lead == s else 0.0
	elif id == SPIN:
		tell = SPIN_TWIST * s
	if f.state == BossFight.State.WINDUP:
		return tell * _tell_k(f)
	return hit * _hit_k(f)
