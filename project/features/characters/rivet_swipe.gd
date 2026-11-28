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
## n32 melee 02f: the held plasma blade's code-drawn glow (world px, 32 per m; x2 at 64 px/m).
## The strip blade measures 15.5 px across at 64 px/m (look_64_off_on.png top row), its white
## centre about 5 px: an amber halo and a white-hot core from the guard to the tip.
const GLOW_HALO: Color = Color(1.0, 0.8, 0.22, 0.95)
const GLOW_CORE: Color = Color(1.0, 0.957, 0.839)  # #fff4d6
const GLOW_HALO_PX: float = 8.0
const GLOW_CORE_PX: float = 2.6
## The guard's share of the grip-to-tip line (the held art's hilt before it).
const GLOW_GUARD_U: float = 0.3
## The tip narrows to this share of the width over its last tenth.
const GLOW_TIP_K: float = 0.35
const GLOW_NODE: String = "PlasmaGlow"
## n32 melee 02f: the strike grid's drawn claw off Rivet's ground point (the rig), per octant
## (RivetFrames.oct_of), world px: the held plasma blade's hilt sits there (the cutout claw under
## the grid strays 20-60 px). 0, 2 and 7 measured on the 02f stills at 64 px/m (the strike
## column; CLAW_FOLLOW the follow-through, CLAW_WINDUP the wind-up the cut starts in); 1 between
## 0 and 2, 3-5 mirror 1, 0, 7, 6 between 5 and 7 (unmeasured).
const CLAW_AT: Array[Vector2] = [
	Vector2(39.5, -19.5),
	Vector2(10.0, -10.0),
	Vector2(-21.2, -0.4),
	Vector2(-10.0, -10.0),
	Vector2(-39.5, -19.5),
	Vector2(-42.5, -49.6),
	Vector2(0.0, -55.0),
	Vector2(42.5, -49.6),
]
const CLAW_WINDUP: Array[Vector2] = [
	Vector2(-35.0, -49.5),
	Vector2(-34.0, -50.0),
	Vector2(-33.8, -50.9),
	Vector2(34.0, -50.0),
	Vector2(35.0, -49.5),
	Vector2(32.5, -40.3),
	Vector2(0.0, -45.0),
	Vector2(-32.5, -40.3),
]
const CLAW_FOLLOW: Array[Vector2] = [
	Vector2(31.2, -7.0),
	Vector2(12.0, -6.0),
	Vector2(-7.5, -5.7),
	Vector2(-12.0, -6.0),
	Vector2(-31.2, -7.0),
	Vector2(-61.0, -12.0),
	Vector2(0.0, -20.0),
	Vector2(61.0, -12.0),
]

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
	var from: float = MeleeSwing.cut_start(rig.clips.strike_ph) - SimClock.TICK_DT * 0.5
	return t >= 0.0 and t >= from and not RivetWindup.past_follow(rig)  # 04h: ends at last cut + 6


## RivetHeldView's placement: the cutout claw's carry while plasma_held (the strike grid has no
## drawn palm), else RivetFramesGrip.place.
static func place_held(rig: CutRig, part: Sprite2D, place_long: Callable) -> void:
	if plasma_held(rig, RivetFrames.weapon_of(rig)) and RivetStrike.shows(rig.head_card):
		place_long.call(rig)
		part.global_position = rig.global_position + claw_at(rig)  # 02f: on the drawn claw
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


## n32 melee 02f: the drawn claw off the rig for the strike grid's column now (RivetStrike.col_of).
static func claw_at(rig: CutRig) -> Vector2:
	var col: int = RivetStrike.col_of(rig.clips)
	var table: Array[Vector2] = CLAW_WINDUP if col == 0 else (CLAW_AT if col == 1 else CLAW_FOLLOW)
	return table[RivetFrames.oct_of(rig)]


## n32 melee 02f: the glow over the held plasma blade while plasma_held (halo + core, guard to
## `tip_px`, the art's tip in the sprite's own px), hidden otherwise. Lives under `part`.
static func glow_held(rig: CutRig, part: Sprite2D, tip_px: Vector2) -> void:
	var on: bool = plasma_held(rig, RivetFrames.weapon_of(rig)) and RivetStrike.shows(rig.head_card)
	var glow: Node2D = part.get_node_or_null(GLOW_NODE) as Node2D
	if glow == null and not on:
		return
	if glow == null:
		glow = _make_glow(part)
	glow.visible = on
	if not on:
		return
	var tip: Vector2 = part.to_global(tip_px + part.offset)
	var guard: Vector2 = part.global_position.lerp(tip, GLOW_GUARD_U)
	glow.global_transform = Transform2D.IDENTITY  # global points, widths in world px
	for line: Node in glow.get_children():
		(line as Line2D).points = PackedVector2Array([guard, tip])


static func _make_glow(part: Sprite2D) -> Node2D:
	var glow: Node2D = Node2D.new()
	glow.name = GLOW_NODE
	part.add_child(glow)
	glow.add_child(glow_line(GLOW_HALO, GLOW_HALO_PX))
	glow.add_child(glow_line(GLOW_CORE, GLOW_CORE_PX))
	return glow


## One glow line: `color`, `width` world px, round ends, the tip narrowing to GLOW_TIP_K.
static func glow_line(color: Color, width: float) -> Line2D:
	var line: Line2D = Line2D.new()
	line.default_color = color
	line.width = width
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	var c: Curve = Curve.new()
	@warning_ignore("return_value_discarded")
	c.add_point(Vector2(0.0, 1.0))
	@warning_ignore("return_value_discarded")
	c.add_point(Vector2(0.9, 1.0))
	@warning_ignore("return_value_discarded")
	c.add_point(Vector2(1.0, GLOW_TIP_K))
	line.width_curve = c
	return line
