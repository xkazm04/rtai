class_name KingHop
extends RefCounted
## n37 grounding (render only): how high the King's feet are off the street in a leap and in the
## bounding run (KingMotion lays it on his figure, the contact shadow shrinks under it).

const BOUND_HOP_M: float = 0.16
const GRAVITY: float = 9.8
const HOP_MAX_M: float = 1.1
## A leap under this is lower, down to HOP_SPOT_K of the arc on the spot.
const HOP_FULL_M: float = 2.5
const HOP_SPOT_K: float = 0.65


## The leap's height now (m): the arc a jump of its length needs, smaller for a short step.
static func hop_of(f: BossFight) -> float:
	var a: BossAttack = f.attack
	var km: KingMoves = f.moves as KingMoves
	var tracks: bool = km != null and km.track.on  # n38: a led tell tracks until its lock
	var from: int = KingTrack.set_at(f) if tracks else 0 if a.lead > 0 else a.windup - a.lock
	var span: float = float(maxi(a.windup - from, 1))
	var u: float = clampf(float(f.t - from) / span, 0.0, 1.0)
	var top: float = minf(GRAVITY * pow(span * SimClock.TICK_DT, 2.0) / 8.0, HOP_MAX_M)
	var far: float = f.origin.distance_to(f.body.pos) / maxf(1.0 - u, 0.05)
	return top * clampf(far / HOP_FULL_M, HOP_SPOT_K, 1.0) * 4.0 * u * (1.0 - u)


## The low hop between two footfalls of the bounding run (`bound` counts footfalls).
static func bound_hop(bound: float) -> float:
	return BOUND_HOP_M * sin(PI * fposmod(bound, 1.0))
