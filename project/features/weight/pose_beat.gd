class_name PoseBeat
extends RefCounted
## n43 weight (render only): how a body travels into its next drawing. `pull` is the spring's rate
## (radians a tick: a body is most of the way there in about 2.5 / pull ticks), `damp` its
## damping (under 1 it goes past and comes back: momentum), `linger` how many ticks the old
## drawing may stay on screen while the limbs are still nearer to it than to the new one, and
## `reach` the most of the way a blow still has to go on the tick it lands.

enum Kind { TELL, STRIKE, SPENT, REST, HURT, TURN, STEP }

## How heavy a body is: its rates are the table's divided by this.
const MASS: Dictionary[StringName, float] = {
	&"king": 1.15, &"torque": 0.9, &"suit": 1.4, &"general": 0.85, &"machine": 0.8
}
const PULL: Dictionary[Kind, float] = {
	Kind.TELL: 0.58,
	Kind.STRIKE: 1.05,
	Kind.SPENT: 0.42,
	Kind.REST: 0.34,
	Kind.HURT: 0.62,
	Kind.TURN: 0.8,
	Kind.STEP: 0.55,
}
const DAMP: Dictionary[Kind, float] = {
	Kind.TELL: 0.8,
	Kind.STRIKE: 0.5,
	Kind.SPENT: 0.75,
	Kind.REST: 0.95,
	Kind.HURT: 0.45,
	Kind.TURN: 0.9,
	Kind.STEP: 0.9,
}
const LINGER: Dictionary[Kind, int] = {
	Kind.TELL: 2,
	Kind.STRIKE: 0,
	Kind.SPENT: 5,
	Kind.REST: 6,
	Kind.HURT: 0,
	Kind.TURN: 1,
	Kind.STEP: 2,
}
## Ticks before a blow lands in which the limbs already set out, and how far they may get.
const SET_OUT: int = 3
## A boss's blows are told apart by his outline: the nearer two of his wind-ups are to each other
## (the general's sabre), the less of it he gives away. A machine has two tells at the most.
const SET_OUT_K: Dictionary[StringName, float] = {
	&"king": 0.1, &"torque": 0.3, &"suit": 0.07, &"general": 0.04, &"machine": 0.5
}
const LAND_K: float = 0.14
## A boss is caught off balance on the very tick of the contact (the frame that is held): this
## share of the way into the drawing of it is still to go.
const CAUGHT_K: float = 0.45

## A machine whose tell is one held drawing coils away from the blow meanwhile: this share of the
## way, over this many ticks. The bosses' own bodies already load through a tell.
const COIL_K: float = 0.12
const COIL_TICKS: int = 14
## A machine that was going faster than BRAKE_FROM (px a tick; a walk is under 2) and stops within
## a tick keeps this much of the lost speed in his upper body: he tips on over his feet.
const BRAKE_FROM: float = 3.0
const TIP_K: float = 0.6
const TIP_MOST: float = 12.0


static func pull(kind: Kind, body: StringName) -> float:
	return PULL[kind] / MASS.get(body, 1.0)


static func caught(kind: Kind, body: StringName) -> float:
	return CAUGHT_K if kind == Kind.HURT and body != &"machine" else 1.0


## The speed a body has just lost, or nothing: `was` and `now` in px a tick.
static func lost(was: Vector2, now: Vector2) -> Vector2:
	if was.length() < BRAKE_FROM or now.length() > was.length() * 0.5:
		return Vector2.ZERO
	return (was - now).limit_length(TIP_MOST)


## How much of the way to the blow a body is asked to be, `ticks` into its load or its setting out.
static func gone(ticks: int, loads: bool, body: StringName) -> float:
	if loads:
		return -COIL_K * smoothstep(0.0, 1.0, float(ticks) / COIL_TICKS)
	return SET_OUT_K.get(body, 0.2) * minf(float(ticks) / SET_OUT, 1.0)


## The beat of a boss whose drawing changes on this tick of fight `f`.
static func of(f: BossFight, hurt: bool) -> Kind:
	if hurt or f.state == BossFight.State.DOWN:
		return Kind.HURT
	match f.state:
		BossFight.State.WINDUP:
			return Kind.TELL
		BossFight.State.ACTIVE:
			return Kind.STRIKE
		BossFight.State.RECOVER:
			return Kind.SPENT
	return Kind.REST


## A blow is about to land: the limbs may set out for it.
static func sets_out(f: BossFight) -> bool:
	return f.state == BossFight.State.WINDUP and f.locked and f.tell_left() <= SET_OUT
