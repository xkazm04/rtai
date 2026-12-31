class_name RollFire
extends RefCounted
## n45 (`--roll-fire-n45`): no round, flash or flame starts where Rivet holds no gun. He cannot fire
## in the roll (owner call r-2, StagePilot._fire), but the drawing lagged the fight at both ends.
## Coming up: the first round leaves in the tick the roll ends, over the last tumbling pose with
## empty hands; now that shot ends the pose, and the gun is up in the same tick. Going down: a round
## fired just before still flashed beside him, and the flames already out jumped to that spot; now
## the flash goes with the gun, and what is in the air keeps the muzzle it left. Off, as before.
## Render only.

const FLAG: String = "--roll-fire-n45"

## The process frame in which he was last drawn tumbling, and the last drawn muzzle (metres).
static var _frame: int = -1
static var _tip: Vector2 = Vector2.INF


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## Before the rig reads its row: a round of Rivet's ends the roll's drawing.
static func rise(rig: CutRig, feed: RigFeed, i: int) -> void:
	if feed.kinds[i] != BodyPlan.Kind.RIVET or feed.clip[i] != RigClips.Clip.SHOOT or not on():
		return
	rig.clips.roll_t = 0.0
	rig.remove_meta(RivetDodge.META)


## Each frame, once he is posed: is he drawn in a roll, with nothing in his hands?
static func note(rig: CutRig) -> void:
	if on() and (rig.clips.rolling() or RivetDodge.shows(rig)):
		_frame = Engine.get_process_frames()


static func tumbles() -> bool:
	return _frame == Engine.get_process_frames()


## Each frame a gun is his, on the shots' canvas `ci`: true while a roll has his hands (no flash).
## Until then the drawn muzzle is remembered; a pose without a measured one leaves none behind.
static func empty(ci: CanvasItem) -> bool:
	if on() and not tumbles():
		_tip = HeldMuzzle.at_m(ci, Vector2.INF)
	return tumbles()


## The muzzle a round in the air is drawn from: the drawn one, in a roll the last one, else `spot`.
static func tip(ci: CanvasItem, spot: Vector2) -> Vector2:
	return HeldMuzzle.at_m(ci, _tip if tumbles() and _tip.is_finite() else spot)


## Forget the frame and the muzzle (a test).
static func reset() -> void:
	_frame = -1
	_tip = Vector2.INF
