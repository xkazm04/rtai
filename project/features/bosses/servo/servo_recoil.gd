class_name ServoRecoil
extends RefCounted
## n39 bossart round 2 (render only, --boss-poses): what Rivet's defence does to Servo's rig
## (BossHurt's reads, BossRecoilPose's motion). He is a top-down rig, so nothing shears: parts
## travel.
## - A parry throws him back off the guard: the body slides back, the head snaps back onto the
##   torso and both pads are flung back and wide (a plain parry BossHurt.PLAIN_K as far as a
##   perfect one; the wings slap back in ServoWings).
## - The counter-strike spins him: the whole body twists with the blow and shudders, shrinks
##   (driven down), the head pitches forward, the pads are dragged in behind him and the wings
##   whip FORWARD past his shoulders, the opposite of the parry's V.

## How far the pads fly at a perfect parry: back along his facing and out to the side (m).
const PAD_BACK_M: float = 1.0
const PAD_OUT_M: float = 0.5
## The counter-strike: the pads dragged in and behind (m), the body's shrink, the head's pitch.
const BLOW_PAD_IN_M: float = 0.45
const BLOW_PAD_BACK_M: float = 0.6
const BLOW_SHRINK: float = 0.1
## The head's travel along his facing: back at a parry, forward when struck (m).
const HEAD_BACK_M: float = 0.45
const HEAD_FWD_M: float = 0.3
## The wings: a perfect parry slaps them this far back (rad; ServoWings.PARRY_FLOP is the plain
## parry's), the counter-strike throws them this far forward.
const WING_BACK: float = 1.25
const WING_FWD: float = 0.7
## A hit glanced off his brace between blows: both wings swing this far forward, a shield.
const WING_GUARD: float = 0.55


## The body's facing as drawn: twisted by the counter-strike.
static func facing(f: BossFight, fwd: Vector2) -> Vector2:
	return fwd.rotated(BossRecoilPose.twist(f))


## The offset of pad `s` (-1 / +1) from where the blow's pose has it (m).
static func pad(f: BossFight, stance: BossStance, s: float, fwd: Vector2) -> Vector2:
	var rk: float = BossHurt.recoil_k(f, stance)
	var ck: float = BossHurt.counter_k(f)
	var side: Vector2 = fwd.orthogonal() * s
	var thrown: Vector2 = (-fwd * PAD_BACK_M + side * PAD_OUT_M) * rk
	return thrown + (-fwd * BLOW_PAD_BACK_M - side * BLOW_PAD_IN_M) * ck


## The body's scale: the counter-strike drives him down.
static func scale_k(f: BossFight) -> float:
	return 1.0 - BLOW_SHRINK * BossHurt.counter_k(f)


## The head's travel along his facing (m, + = forward).
static func head_m(f: BossFight, stance: BossStance) -> float:
	return HEAD_FWD_M * BossHurt.counter_k(f) - HEAD_BACK_M * BossHurt.recoil_k(f, stance)


## What the wings add to their sweep (rad, + = swept back).
static func wings(f: BossFight, stance: BossStance, plain_flop: float) -> float:
	var back: float = maxf(
		plain_flop * BossHurt.parry_k(f, stance), WING_BACK * BossHurt.recoil_k(f, stance)
	)
	back -= WING_GUARD if BossHurt.guarding(f) else 0.0  # a hit glanced: the racks close in front
	return back - WING_FWD * BossHurt.counter_k(f)
