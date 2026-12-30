class_name KrumpLook
extends RefCounted
## n45 boss-krump (render only, `--krump-look-n45`): what his drawing needs to remember from one
## tick to the next. THE SIDE HE SHOWS: he turns with Rivet all the time, and on the line between
## two of the eight drawn views he flickered from one to the other; now a view is kept until he has
## turned KEEP_RAD past its edge, and a front or back view is not mirrored under him. HIS FEET
## AFTER A BLOW: the drawing with the fist stuck in the floor (SPENT) was carried over the floor at
## 2.6 m/s, for he walks through his recoveries; now, once he goes, he is drawn going, stooped, the
## medal hanging. THE GENERAL STRUCK: his drawings of it are bent already, so the shear, the squash
## and the tip on top of them are MAN_BEND of what the suit gets.

const FLAG: String = "--krump-look-n45"
const VIEWS: int = 8
const KEEP_RAD: float = 0.16
## Faster than this (m/s) out of a blow, he walks: until the next beat.
const GOES_MPS: float = 0.6
const MAN_BEND: float = 0.35
## How deep he still stoops as he sets off (rad, share of his height).
const STOOP: float = 0.15
const STOOP_DIP: float = 0.08

## Tests force it (-1 = read the launch flags).
static var forced: int = -1

## Where the drawing faces; with the flag off, where he faces.
var facing: Vector2 = Vector2.DOWN
## True: he has set off out of the blow he is recovering from.
var going: bool = false
var _view: int = -1


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


## Once a frame, before anything of him is drawn.
func step(f: BossFight, mps: float) -> void:
	if not on():
		facing = f.body.facing
		return
	if f.state == BossFight.State.WINDUP and f.t <= 1:
		_view = -1  # a blow begins in the view nearest to where it goes
	_turn(f.body.facing)
	var after: bool = f.state == BossFight.State.RECOVER and f.t > KrumpSuitSheet.HOLD_TICKS
	going = after and (going or mps > GOES_MPS)


func _turn(to: Vector2) -> void:
	var wide: float = TAU / VIEWS
	var angle: float = to.angle()
	if _view < 0 or absf(angle_difference(_view * wide, angle)) > wide * 0.5 + KEEP_RAD:
		_view = posmod(roundi(angle / wide), VIEWS)
	var side: float = signf(facing.x) if facing.x != 0.0 else 1.0
	facing = Vector2.from_angle(_view * wide)
	if absf(facing.x) < 0.01:  # front or back: the side he has just shown
		facing.x = side * 0.01


## `pose` of the body in `f`, as this switch has it.
func amend(pose: KrumpPose, f: BossFight, on_foot: bool) -> void:
	if not on():
		return
	if on_foot and f.state == BossFight.State.DOWN:
		pose.squash *= MAN_BEND
		pose.tip = 0.0
	elif going and not on_foot:
		var k: float = 1.0 - clampf(float(f.t) / float(maxi(f.attack.recovery, 1)), 0.0, 1.0)
		pose.tip += STOOP * k * facing.x
		pose.squash += STOOP_DIP * k


## The general's colour while his stance is broken: dulled, but his gold and his face still show.
static func beaten() -> Color:
	return KrumpDraw.DOWN.lerp(Color.WHITE, 0.55) if on() else KrumpDraw.DOWN


## The throw of the general's card (BossThrow.bend).
static func bend(full: Transform2D) -> Transform2D:
	return Transform2D.IDENTITY.interpolate_with(full, MAN_BEND) if on() else full
