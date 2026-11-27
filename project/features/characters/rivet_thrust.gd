class_name RivetThrust
extends RefCounted
## n17 rivet-strike (DEFECTS #5; owner "attach movement with melee"): a lunging hit (a
## melee_weapons.json row with `lunge_ticks`, the katana's 2.5 m thrust) travels its whole lunge
## on the lunge_ticks just before contact, but the figure held one wind-up cell through the dash: a
## whole-figure slide. Where the weapon has a drawn thrust strip (rivet_eq_<weapon>_thrust.png, the
## asset lane's it454 cells: 0 the side, 1 the camera, 2 the drawn left; front foot forward, back
## foot pushing, the blade level at full reach) it is drawn from the lunge's first tick through the
## contact (the active ticks); the recovery takes the strike cell again. Only on the octants whose
## blade strike is drawn (RivetSwipe.blade_drawn): elsewhere the facing and the game arc stand.
## The drawn pose carries its own lean (no RivetLean on it). `--rivet-thrust=off` (CastFlags) =
## before. Render only: the hit is matched to the strike clip by its wind-up and active ticks.
## Past the contact (the recovery and the strike hold) a weapon with a drawn recovery strip
## (RECOVER_FILE, the asset lane's it458 cells in the same order: the blade drawn back level toward
## the guard, both feet planted, no arc) draws it instead of the slash strike cell, whose swing arc
## read wrong after a straight thrust. `--rivet-thrust-recover=off` (CastFlags) = the strike cell.
## n33 fight 04b (staged, on): the cut follows the sim. The press drew the thrust at full reach
## (the lunge's first tick was already past when the late clip started) and held one recovery cell
## 23 ticks, then jumped to the guard (evidence/n33-fight/04-moves/04b-cause.md). Staged: the
## wind-up cell (RivetWindup.FILE / LEFT_FILE) until CUT_LAG_TICKS past the wind-up (the lunge
## has arrived: the sim's contact is one tick later), the thrust through the active ticks, then the
## recovery and hold step back: the recovery cell, the wind-up cell, and (octants with no left
## strip) the equipped strip's Eq.REST cell (RivetStrike.placed -> settle), each a share of it.
## Drawing only: damage, reach, the sweep's ticks and the combo are the sim's.
## staged=false = the before (no launch flag yet).

enum Stage { NONE, WIND, CUT, RECOVER, REWIND, SETTLE }

const FILE: String = "_thrust.png"
const RECOVER_FILE: String = "_thrust_recover.png"
const CELLS: int = 3
const SIDE: int = 0
const CAM: int = 1
const LEFT: int = 2
## The cut drawn this many ticks past the clip's wind-up (the view's clip leads the sim's tick_in).
const CUT_LAG_TICKS: int = 1
## The recovery's steps after the cut (RECOVER, REWIND, SETTLE); a left strip has no SETTLE cell.
const STEPS: Array[int] = [Stage.RECOVER, Stage.REWIND, Stage.SETTLE]
## n33 04b: the equipped strip's REST cell draws his boots off the cell's middle (its blade
## fills the right): the boots' middle per art key in cell px (the lowest 8 % of the figure's
## alpha), so the settle stands on his ground point (the first 04b strip drew it 160 px left).
const REST_BOOTS_X: Dictionary[String, float] = {
	"p70/rivet_eq_katana.png": 73.5, "p55/rivet_eq_katana.png": 22.0
}
## The camera cell's boots above the cell bottom (strip px): its blade reaches down the cell
## toward the viewer, below the boots (read at 2x/4x with a 10 px ruler: the planted boot's bottom
## at row 176 of 256 at p70, 124 of 141 at p55; it454's 250/134 were the blade's tip).
const CAM_FEET: Dictionary[String, float] = {"p70": 79.0, "p55": 16.0}
## The recovery's camera cell, read the same way (its blade tip touches the cell floor): p70 both
## boots at row 188 of 256; p55 the front boot 135, the back 114 of 141, seated between them.
const RECOVER_CAM_FEET: Dictionary[String, float] = {"p70": 67.0, "p55": 16.0}

static var enabled: bool = true
static var recover: bool = true
static var staged: bool = true
static var _hits: Dictionary[StringName, Array] = {}


## The weapon's thrust strip while `rig`'s strike lunges or makes contact on the equipped strip
## or its drawn left strip (`path`) at a drawn-blade octant, else `path`.
static func path_or(rig: CutRig, art: String, weapon: StringName, path: String) -> String:
	if not enabled or weapon == &"" or not RivetSwipe.blade_drawn(RivetFrames.oct_of(rig)):
		return path
	var eq: String = RivetStrips.DIR + art + "/rivet_eq_" + String(weapon)
	if path != eq + ".png" and path != eq + "_left.png":
		return path
	var file: String = ""
	if staged and RivetStrips.has_file(eq + FILE):  # 04b: only a weapon with a drawn thrust
		file = file_of(stage(rig, weapon), path == eq + "_left.png")
	else:
		file = FILE if thrusting(rig, weapon) else (RECOVER_FILE if recovering(rig, weapon) else "")
	return eq + file if file != "" and RivetStrips.has_file(eq + file) else path


## The strip suffix a stage draws ("" = the equipped strip: none, or SETTLE's REST cell).
static func file_of(st: int, left: bool) -> String:
	match st:
		Stage.WIND, Stage.REWIND:
			return RivetWindup.LEFT_FILE if left else RivetWindup.FILE
		Stage.CUT:
			return FILE
		Stage.RECOVER:
			return RECOVER_FILE
	return ""


## n33 04b: the lunging hit's drawn stage at the rig's clip time (Stage.NONE: not a lunge).
static func stage(rig: CutRig, weapon: StringName) -> int:
	var t: float = rig.clips.strike_t
	var ph: Vector3 = rig.clips.strike_ph
	if t < 0.0 or lunge_ticks(weapon, ph) <= 0:
		return Stage.NONE
	var dt: float = SimClock.TICK_DT
	var end: float = ph.x + ph.y - dt * 0.5
	if t < minf(ph.x + CUT_LAG_TICKS * dt, ph.x + ph.y - dt) - dt * 0.5:
		return Stage.WIND
	if t < end:
		return Stage.CUT
	if not recover:
		return Stage.NONE
	var n: int = STEPS.size() - RivetFrames.LEFT[RivetFrames.oct_of(rig)]
	var span: float = maxf(ph.z + rig.clips.strike_hold, dt)
	return STEPS[clampi(int(floorf((t - end) / span * n)), 0, n - 1)]


## True when `card` shows the weapon's equipped strip in a lunge's SETTLE stage (drawn octants).
static func settles(rig: CutRig, card: Sprite2D) -> bool:
	var weapon: StringName = RivetFrames.weapon_of(rig)
	if not (enabled and staged) or weapon == &"" or card == null:
		return false
	var on: String = str(card.get_meta(RivetFrames.ON, ""))
	if not on.ends_with("/rivet_eq_" + String(weapon) + ".png"):
		return false
	if not RivetStrips.has_file(on.trim_suffix(".png") + FILE):  # a lunge with no drawn thrust
		return false
	return RivetSwipe.blade_drawn(RivetFrames.oct_of(rig)) and stage(rig, weapon) == Stage.SETTLE


## Poses the equipped strip's REST cell (the blade raised, relaxed) on his ground point, upright.
static func settle(rig: CutRig, card: Sprite2D, s: float, h_px: float) -> void:
	card.flip_h = false
	RivetNoFlash.show(rig, card, RivetFrames.Eq.REST)
	card.global_rotation = 0.0
	card.global_scale = Vector2(s, s) / RivetWalk.res_of(card)
	var on: String = str(card.get_meta(RivetFrames.ON, ""))
	var key: String = on.get_base_dir().get_file() + "/" + on.get_file()
	var w: float = card.texture.get_width() / float(card.hframes) if card.texture != null else 0.0
	var x: float = REST_BOOTS_X.get(key, w * 0.5)
	card.global_position = rig.global_position + Vector2((w * 0.5 - x) * card.global_scale.x, 0.0)
	rig.set_meta(RigCastShadows.CAST_HIP, h_px / RigCastShadows.BODY_IN_HIPS)


## True from the lunge's first tick to the end of the contact (the active ticks).
static func thrusting(rig: CutRig, weapon: StringName) -> bool:
	var t: float = rig.clips.strike_t
	var ph: Vector3 = rig.clips.strike_ph
	var lunge: int = lunge_ticks(weapon, ph)
	if t < 0.0 or lunge <= 0:
		return false
	var half: float = SimClock.TICK_DT * 0.5
	return t >= ph.x - lunge * SimClock.TICK_DT - half and t < ph.x + ph.y - half


## True past a lunging hit's contact while its clip runs (the recovery and the strike hold).
static func recovering(rig: CutRig, weapon: StringName) -> bool:
	var ph: Vector3 = rig.clips.strike_ph
	var t: float = rig.clips.strike_t
	if not recover or t < 0.0 or lunge_ticks(weapon, ph) <= 0:
		return false
	return t >= ph.x + ph.y - SimClock.TICK_DT * 0.5


## The lunge_ticks of `weapon`'s hit whose wind-up and active seconds are `ph`'s, 0 when none.
static func lunge_ticks(weapon: StringName, ph: Vector3) -> int:
	if not _hits.has(weapon):
		_hits[weapon] = (
			MeleeTable.weapon(weapon).hits if MeleeTable.weapon_ids().has(weapon) else []
		)
	var half: float = SimClock.TICK_DT * 0.5
	for h: MeleeHit in _hits[weapon]:
		var w: float = h.windup * SimClock.TICK_DT
		var a: float = h.active * SimClock.TICK_DT
		if h.lunge_ticks > 0 and absf(w - ph.x) < half and absf(a - ph.y) < half:
			return h.lunge_ticks
	return 0


## True when `card` shows a thrust or thrust recovery strip.
static func shows(card: Sprite2D) -> bool:
	var on: String = str(card.get_meta(RivetFrames.ON, "")) if card != null else ""
	return on.ends_with(FILE) or on.ends_with(RECOVER_FILE)


## Poses the thrust cell for the facing (RivetStrike.placed): on his ground point, upright.
static func place(rig: CutRig, card: Sprite2D, s: float, h_px: float) -> void:
	var path: String = str(card.get_meta(RivetFrames.ON))
	var o: int = RivetFrames.oct_of(rig)
	var cell: int = CAM if o == 2 else (LEFT if RivetFrames.LEFT[o] == 1 else SIDE)
	card.hframes = CELLS
	card.vframes = 1
	card.frame = cell
	card.flip_h = false
	var size: Vector2 = card.texture.get_size() / Vector2(CELLS, 1)
	var art: String = path.get_base_dir().get_file()
	var cam: Dictionary[String, float] = (
		RECOVER_CAM_FEET if path.ends_with(RECOVER_FILE) else CAM_FEET
	)
	var foot: float = cam.get(art, 0.0) if cell == CAM else RivetStrips.foot_px(path)
	card.offset = Vector2(-size.x * 0.5, foot - size.y)
	card.global_rotation = 0.0
	card.global_scale = Vector2(s, s) / RivetRes.of(path)
	card.global_position = rig.global_position
	rig.set_meta(RigCastShadows.CAST_HIP, h_px / RigCastShadows.BODY_IN_HIPS)
