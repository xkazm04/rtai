class_name RivetSwipe
extends RefCounted
## n11 (the owner's "melee attack follows always only one direction"): a strike's drawn cell only
## shows where its art points that way; elsewhere the figure keeps its facing cell and the game
## draws the swing's arc along the aim (RivetSwipeView). The claw cell (`rivet_frames` 11) is drawn
## reaching toward the camera, and a blade's FIRE_SIDE/FIRE_CAM cells along the side and camera.
## `enabled` false (--rivet-swipe=off) is the before: the one drawn cell in every direction.

## Octant 0 = screen right, +1 = 45 degrees toward the camera (RivetFrames.oct_of).
const CLAW_DRAWN: PackedByteArray = [0, 1, 1, 1, 0, 0, 0, 0]
const BLADE_DRAWN: PackedByteArray = [1, 0, 1, 0, 1, 0, 0, 0]
const PLASMA: StringName = &"plasma_sword"

static var enabled: bool = true


static func claw_drawn(o: int) -> bool:
	return not enabled or CLAW_DRAWN[o] == 1


## The base strip's cell for a claw strike at octant `o`: the drawn reach, else the facing.
static func claw_cell(o: int, left: int) -> Vector2i:
	if claw_drawn(o):
		return Vector2i(RivetFrames.Cell.CLAW, left)
	return Vector2i(RivetFrames.BASE_OCT[o], 0)


static func blade_drawn(o: int) -> bool:
	return not enabled or BLADE_DRAWN[o] == 1


## True when the drawn cell has no swing of its own for this strike: bare claw off CLAW_DRAWN, or a
## blade whose held part is hidden (its strip draws the arc) off BLADE_DRAWN. A strip in
## RivetStrips.NO_ARC keeps its own held smear.
static func needs_arc(rig: CutRig, o: int) -> bool:
	if not enabled or not RivetFrames.drawn(rig) or rig.clips.strike_t < 0.0:
		return false
	var weapon: StringName = RivetFrames.weapon_of(rig)
	if MeleeHit.plasma_wide and weapon == PLASMA:  # n32 02e: the held blade and its smear
		return not RivetStrike.shows(rig.head_card)
	if weapon == &"":
		return RivetStrike.shows(rig.head_card) or not claw_drawn(o)
	return RivetStrips.hides_held(rig) and not blade_drawn(o)


## n32 melee 02e (--plasma-wide): from the cut's start (MeleeSwing.cut_start) the plasma sword's
## figure is the bladeless claw strike grid (RivetWindup.path_or) and RivetHeldView swings the held
## blade through the sweep curve, its smear behind it; the wind-up cell keeps the anticipation.
static func plasma_held(rig: CutRig, weapon: StringName) -> bool:
	if not enabled or not MeleeHit.plasma_wide or weapon != PLASMA:
		return false
	var t: float = rig.clips.strike_t  # the cut's first tick, its float noise under half a tick
	return t >= 0.0 and t >= MeleeSwing.cut_start(rig.clips.strike_ph) - SimClock.TICK_DT * 0.5


## RivetHeldView's placement: the cutout claw's carry while plasma_held (the strike grid has no
## drawn palm), else RivetFramesGrip.place.
static func place_held(rig: CutRig, part: Sprite2D, place_long: Callable) -> void:
	if plasma_held(rig, RivetFrames.weapon_of(rig)) and RivetStrike.shows(rig.head_card):
		place_long.call(rig)
	else:
		RivetFramesGrip.place(rig, part, place_long)


## RivetHeldView's blade line before the swing: the aim (rig.face_to) while plasma_held, so the
## drawn blade is the hit's own sweep about the aim (as RivetSwipeView's crescent), else `line`.
static func held_line(rig: CutRig, line: float) -> float:
	return rig.face_to if plasma_held(rig, RivetFrames.weapon_of(rig)) else line


## RivetHeldView's blade angle off the aim (MeleeSwing.angle, the combo's side); with
## --plasma-wide the plasma sword takes its table's single swing style, as RivetSwipeView does.
static func held_sweep(pilot: StagePilot, clips: RigClips, arc: float) -> float:
	var c: MeleeCombo = pilot.melee.combo
	var side: float = 1.0 if c.last_index % 2 == 1 else -1.0
	var style: StringName = &""
	if MeleeHit.plasma_wide and pilot.hold.held == PLASMA and c.table.single_swing:
		style = c.table.swing_style
	return MeleeSwing.angle(clips.strike_t, clips.strike_ph, side, arc, style)
