class_name KingCoil
extends RefCounted
## n38 gap 1 (render only, on the fight's ticks, no RNG): with the floor zones off his body
## must tell his blows. On top of the attack poses (KingPoseCard), the whole figure does it about
## his feet (KingMotion lays it on its springs):
## - the tell: he coils, leaning back off the aim and crouching as the tell runs;
## - the lock: he is set, crouched lowest and held back hardest, trembling (the blow is coming
##   where he faces now; this is the beat to leave it);
## - the blow: he stretches up and throws his weight into it;
## - the recovery: he sags forward over the spent blow and rises back over its first half.
## The lean is on the screen's x (a blow up or down the screen tells by the crouch and the tremble).

const COIL_DEG: float = 9.0
const SET_DEG: float = 13.0
const TREMBLE_DEG: float = 2.2
const TREMBLE_RATE: float = 2.3
const BLOW_DEG: float = 14.0
const SAG_DEG: float = 7.0
const CROUCH: float = 0.9
const SET_CROUCH: float = 0.84
const EXTEND: float = 1.08
const SAG: float = 0.9


## A blow of his own body or hand (a coil makes sense): any shaped row on foot.
static func coils(f: BossFight) -> bool:
	var a: BossAttack = f.attack
	return a != null and a.shape != BossAttack.Shape.NONE


static func _k(f: BossFight, span: int) -> float:
	return clampf(float(f.t) / float(maxi(span, 1)), 0.0, 1.0)


## The lean he wants (degrees, + = right on screen) through a blow; 0 outside one.
static func lean_deg(f: BossFight) -> float:
	if not coils(f):
		return 0.0
	var a: BossAttack = f.attack
	var side: float = f.aim.x
	match f.state:
		BossFight.State.WINDUP:
			if f.t >= KingTrack.set_at(f):
				var shake: float = sin(float(f.t) * TREMBLE_RATE) * TREMBLE_DEG
				return -side * SET_DEG + shake
			return -side * COIL_DEG * smoothstep(0.0, 1.0, _k(f, KingTrack.set_at(f)))
		BossFight.State.ACTIVE:
			return side * BLOW_DEG
		BossFight.State.RECOVER:
			return side * SAG_DEG * (1.0 - _k(f, a.recovery))
	return 0.0


## The height his squash rests at now (1 = as drawn).
static func rest(f: BossFight) -> float:
	if not coils(f):
		return 1.0
	var a: BossAttack = f.attack
	match f.state:
		BossFight.State.WINDUP:
			if f.t >= KingTrack.set_at(f):
				return SET_CROUCH
			return lerpf(1.0, CROUCH, smoothstep(0.0, 1.0, _k(f, KingTrack.set_at(f))))
		BossFight.State.ACTIVE:
			return EXTEND
		BossFight.State.RECOVER:
			return lerpf(SAG, 1.0, smoothstep(0.0, 0.5, _k(f, a.recovery)))
	return 1.0
