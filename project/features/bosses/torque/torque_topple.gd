class_name TorqueTopple
extends RefCounted
## How Torque goes down when he is beaten in sheets of his own (render only). The thug's fall
## sheet is another robot's body, so he does not switch to it: he rears back in his own drawing
## and topples onto his side about his feet, falling faster as he goes (gravity), lands with a
## small rebound and lies foreshortened on the lot. Times are in sim ticks since the kill.

## Ticks from the killing blow to his side hitting the ground.
const FALL_TICKS: int = 16
## Lying on his side: the card turned this far (radians) about his ground point.
const LIE: float = 1.45
## The rebound after the landing: its size (radians) and length (ticks).
const BOUNCE: float = 0.12
const BOUNCE_TICKS: int = 8
## Lying, his drawing is flattened to this share of its height (seen from above, a body on its
## side is narrower than one standing).
const FLAT: float = 0.8

var _fell: int = -1
var _side: float = 1.0
var _rang: bool = false


## Ticks since he was beaten, when he wears sheets of his own (`own`; he topples in them), else
## -1 (the thug's fall sheet draws). Rings `gait`'s landing dust once.
func since(f: BossFight, own: bool, gait: TorqueGait) -> int:
	if f.body.alive() or not own:
		return -1
	if _fell < 0:
		_fell = f.now()
		_side = fall_side(f.body.facing)
	var ticks: int = f.now() - _fell
	if lands(ticks) and not _rang:
		_rang = true
		gait.marks.append(
			TorqueGait.Event.new(TorqueGait.Mark.LAND, f.body.pos, f.body.facing, 1.0)
		)
	return ticks


## The turn `ticks` after the kill, to the side he started falling to.
func angle_now(ticks: int) -> float:
	return angle(ticks, _side) if ticks >= 0 else 0.0


## The card's turn `ticks` after the kill, toward `side` (+1 or -1): accelerating to LIE, then a
## short rebound that settles back on LIE.
static func angle(ticks: int, side: float) -> float:
	if ticks <= 0:
		return 0.0
	if ticks < FALL_TICKS:
		var t: float = float(ticks) / float(FALL_TICKS)
		return side * LIE * t * t
	var after: int = ticks - FALL_TICKS
	if after < BOUNCE_TICKS:
		return side * (LIE - BOUNCE * sin(PI * float(after) / float(BOUNCE_TICKS)))
	return side * LIE


## How flat he is drawn `ticks` after the kill: 1 standing, FLAT once down.
static func flat(ticks: int) -> float:
	var t: float = clampf(float(ticks) / float(FALL_TICKS), 0.0, 1.0)
	return lerpf(1.0, FLAT, t * t)


## The side he falls to: away from the way he faces on screen (a blow from the front sends him
## back); straight up or down the screen he falls to his right.
static func fall_side(facing: Vector2) -> float:
	return -1.0 if facing.x > 0.05 else 1.0


## True on the tick his side meets the ground (one landing ring of dust).
static func lands(ticks: int) -> bool:
	return ticks == FALL_TICKS
