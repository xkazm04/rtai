class_name ServoWingPose
extends RefCounted
## n39 bossart (--boss-poses, render only): Servo's rack wings, his biggest shape, move with the
## blow. Each wing sweeps about its root (ServoWings): radians swept BACK (+) or cocked FORWARD
## (-) at the tell's end and in the active window. The dash sweeps both back like a dart, the
## vault and the slam cock them forward, a one-pad blow (the swipe, the backhand, the thrust)
## takes its own side's wing back with the drawn pad and throws it forward with the blow, the
## spin winds them like a pinwheel. A drone call opens the racks, and since round 2 each call
## has its own look (round 1 gave all four one, and carpet against spit measured 0.235):
## - the swarm: both wings eased back in a shallow V, the pads spread wide: the racks are open;
## - the carpet run: banked like a bomber, his left wing far back and his right cocked forward,
##   the right pad stretched out ahead along the run and the left pulled in behind;
## - the dive: both wings cocked FORWARD over his head and the pads brought together in front,
##   a pincer closing on Rivet;
## - the rack spit: both wings folded hard back and the pads pushed out ahead side by side, the
##   whole rig one long barrel pointing at him.

const TELL: Dictionary[StringName, float] = {
	&"rotor_dash_lead": 0.6,
	&"rotor_dash": 0.6,
	&"rotor_dash_hot": 0.6,
	&"rotor_vault": -0.45,
	&"rotor_hop": -0.45,
	&"pad_slam": -0.35,
}
const HIT: Dictionary[StringName, float] = {
	&"rotor_dash_lead": 0.75,
	&"rotor_dash": 0.75,
	&"rotor_dash_hot": 0.75,
	&"rotor_vault": 0.6,
	&"rotor_hop": 0.6,
	&"pad_slam": 0.3,
}
## A drone call's wings: (his left, his right) radians, + swept back, from the tell's end
## through the call.
const CALL_WINGS: Dictionary[StringName, Vector2] = {
	&"swarm_call": Vector2(0.3, 0.3),
	&"carpet_call": Vector2(0.8, -0.45),
	&"dive_call": Vector2(-0.6, -0.6),
	&"rack_spit": Vector2(0.9, 0.9),
}
## A call's pads: (out to the pad's own side, ahead) metres; `CALL_BANK` more ahead on his right
## pad and as much behind on his left (the carpet run's bank).
const CALL_PADS: Dictionary[StringName, Vector2] = {
	&"swarm_call": Vector2(1.0, 0.0),
	&"carpet_call": Vector2(0.3, 0.0),
	&"dive_call": Vector2(-0.45, 0.7),
	&"rack_spit": Vector2(-0.55, 1.1),
}
const CALL_BANK: Dictionary[StringName, float] = {&"carpet_call": 0.9}
const SPIN_TWIST: float = 0.4
const LEAD_TELL: float = 0.5
const LEAD_HIT: float = -0.35


## How far the wing on side `s` (-1 / +1) is swept by the blow now; 0 between blows and with
## the flag off.
static func sweep(f: BossFight, s: float) -> float:
	if f == null or f.attack == null or f.state not in ServoStrike.BUSY or not BossPoseFlag.on():
		return 0.0
	var id: StringName = f.attack.id
	if CALL_WINGS.has(id):
		var wings: Vector2 = CALL_WINGS[id]
		return (wings.x if s < 0.0 else wings.y) * _call_k(f)
	var tell: float = TELL.get(id, 0.0)
	var hit: float = HIT.get(id, 0.0)
	var lead: float = ServoStrike.LEAD.get(id, 1.0 if id == ServoStrike.LANCE else 0.0)
	if lead != 0.0:
		tell = LEAD_TELL if lead == s else 0.0
		hit = LEAD_HIT if lead == s else 0.0
	elif id == ServoStrike.SPIN:
		tell = SPIN_TWIST * s
	if f.state == BossFight.State.WINDUP:
		return lerpf(tell * ServoStrike.tell_k(f), hit, ServoStrike.hit_k(f))
	return hit * ServoStrike.hit_k(f)


## True while a drone call's pose shows (false with the flag off).
static func calling(f: BossFight) -> bool:
	return f != null and f.attack != null and CALL_PADS.has(f.attack.id) and BossPoseFlag.on()


## A drone call's pad `s` (-1 his left / +1 his right): its offset from rest (m) in the rig's
## axes; ZERO when no call shows.
static func call_pad(f: BossFight, s: float, fwd: Vector2, side: Vector2) -> Vector2:
	if not calling(f):
		return Vector2.ZERO
	var at: Vector2 = CALL_PADS[f.attack.id]
	var ahead: float = at.y + s * CALL_BANK.get(f.attack.id, 0.0)
	return (side * s * at.x + fwd * ahead) * _call_k(f)


static func _call_k(f: BossFight) -> float:
	return maxf(ServoStrike.tell_k(f), ServoStrike.hit_k(f))
