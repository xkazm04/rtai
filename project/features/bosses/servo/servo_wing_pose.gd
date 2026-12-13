class_name ServoWingPose
extends RefCounted
## n39 bossart (--boss-poses, render only): Servo's rack wings, his biggest shape, move with the
## blow. Each wing sweeps about its root (ServoWings): radians swept BACK (+) or cocked FORWARD
## (-) at the tell's end and in the active window. The dash sweeps both back like a dart, the
## vault and the slam cock them forward, a one-pad blow (the swipe, the backhand, the thrust)
## takes its own side's wing back with the drawn pad and throws it forward with the blow, the
## spin winds them like a pinwheel, and a drone call (swarm, carpet, dive, rack spit) eases both
## back and spreads the pads wide: "the racks are open", one look for all four, since the drones
## themselves say which.

const TELL: Dictionary[StringName, float] = {
	&"rotor_dash_lead": 0.6,
	&"rotor_dash": 0.6,
	&"rotor_dash_hot": 0.6,
	&"rotor_vault": -0.45,
	&"rotor_hop": -0.45,
	&"pad_slam": -0.35,
	&"swarm_call": 0.3,
	&"carpet_call": 0.3,
	&"dive_call": 0.3,
	&"rack_spit": 0.3,
}
const HIT: Dictionary[StringName, float] = {
	&"rotor_dash_lead": 0.75,
	&"rotor_dash": 0.75,
	&"rotor_dash_hot": 0.75,
	&"rotor_vault": 0.6,
	&"rotor_hop": 0.6,
	&"pad_slam": 0.3,
	&"swarm_call": 0.3,
	&"carpet_call": 0.3,
	&"dive_call": 0.3,
	&"rack_spit": 0.3,
}
const CALLS: Array[StringName] = [&"swarm_call", &"carpet_call", &"dive_call", &"rack_spit"]
## A call's pads stand this far out to their sides (m) from the tell's end through the call.
const CALL_OUT_M: float = 1.0
const SPIN_TWIST: float = 0.4
const LEAD_TELL: float = 0.5
const LEAD_HIT: float = -0.35


## How far the wing on side `s` (-1 / +1) is swept by the blow now; 0 between blows and with
## the flag off.
static func sweep(f: BossFight, s: float) -> float:
	if f == null or f.attack == null or f.state not in ServoStrike.BUSY or not BossPoseFlag.on():
		return 0.0
	var id: StringName = f.attack.id
	var tell: float = TELL.get(id, 0.0)
	var hit: float = HIT.get(id, 0.0)
	var lead: float = ServoStrike.LEAD.get(id, 1.0 if id == ServoStrike.LANCE else 0.0)
	if lead != 0.0:
		tell = LEAD_TELL if lead == s else 0.0
		hit = LEAD_HIT if lead == s else 0.0
	elif id == ServoStrike.SPIN:
		tell = SPIN_TWIST * s
	if f.state == BossFight.State.WINDUP:
		return tell * ServoStrike.tell_k(f)
	return hit * ServoStrike.hit_k(f)


## A drone call's pads: metres out to their sides now (0: not a call, or the flag is off).
static func call_out(f: BossFight) -> float:
	if f == null or f.attack == null or f.attack.id not in CALLS or not BossPoseFlag.on():
		return 0.0
	return CALL_OUT_M * maxf(ServoStrike.tell_k(f), ServoStrike.hit_k(f))
