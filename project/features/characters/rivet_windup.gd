class_name RivetWindup
extends RefCounted
## n13 weapon art (item 4): a blade's wind-up cell. The drawn equipped strips have no wind-up, so
## the strike cell (the swing already through, its arc drawn) showed from the first wind-up tick.
## Where a weapon has a wind-up strip (rivet_eq_<weapon>_windup.png: 0 = the side wind-up, 1 = the
## camera wind-up, drawn facing right; the asset lane's drawn cells laid by
## tools/art/rivet_windup_cells.py), RivetFrames draws it while the view's strike clip is inside its
## wind-up (RigClips.strike_t < strike_ph.x); the active and recovery ticks keep the strike cell.
## n14: a one-handed weapon turned left draws its drawn left strip (never mirrored), so its wind-up
## is a second slot: rivet_eq_<weapon>_left_windup.png, one cell (the left side wind-up), swapped
## for the left strip the same way. View only: the sim's timings are untouched.
## `--rivet-windup=off` (CastFlags) = the strike cell through the wind-up (the before).
## n15: past the wind-up (the strike and its recovery, as the equipped strip's strike cell) a left
## strip swaps to the drawn left strike, rivet_eq_<weapon>_left_strike.png, one cell
## (the baton's: it334, laid by rivet_windup_cells.py). `--rivet-left-strike=off` = the left facing
## and the game smear through the swing (the before).

const FILE: String = "_windup.png"
const LEFT_FILE: String = "_left_windup.png"
const LEFT_FIRE_FILE: String = "_left_fire.png"
const LEFT_STRIKE_FILE: String = "_left_strike.png"
const CELLS: int = 2
const LEFT_CELLS: int = 1
const LEFT_LONG_GUNS: Array[StringName] = [
	&"plasma_rifle", &"gatling", &"flamethrower", &"rocket_launcher", &"mini_nuke"
]
const SIDE: int = 0
const CAM: int = 1
## n15: two-handed blades with a drawn left set (it338 strips, it346 wind-ups, it342 strikes):
## turned left they take it as a one-handed hold does (the mirror put the hose arm far). Their
## left strike shows only where the blade's strike is drawn (RivetSwipe.blade_drawn: straight
## left); on the left diagonals the left facing stands under the game's arc.
## --rivet-blade-left=off (CastFlags) = the mirrored right strip (the before).
const BLADE_LEFT: Array[StringName] = [&"katana", &"plasma_sword", &"chainsaw"]
## n16 (owner n15 verdict "hold the strike's recovery through short gaps"): a BLADE_LEFT blade's
## strike cell holds HOLD_TICKS past the recovery, so a next swing within that gap follows on from
## the strike, not from one upright facing frame (the boss blade film's t308). View only.
## --rivet-strike-hold=off (CastFlags) = the clip ends with its recovery (the before).
const HOLD_TICKS: int = 6
const CLAW_HOLD_TICKS: int = 3
## n33 fight 04h (the drawing follows the sim): a blade's drawn strike cell eases to the facing's
## guard this many clip ticks past the last cut tick, whatever the clip's own hold does.
const FOLLOW_KEEP: int = 6
static var enabled: bool = true
static var left_strike: bool = true
static var blade_left: bool = true
static var hold: bool = true
static var follow: bool = true


## True when `weapon` turned left draws its drawn left strip (never mirrored): a one-handed hold
## (RivetStrips.ONE_HAND) or, under blade_left, a BLADE_LEFT blade.
static func left_drawn(weapon: StringName) -> bool:
	return (
		LEFT_LONG_GUNS.has(weapon)
		or RivetStrips.ONE_HAND.has(weapon)
		or (blade_left and BLADE_LEFT.has(weapon))
	)


## The wind-up strip while `rig`'s strike winds up on the weapon's equipped strip or its drawn
## left strip (`path`; a walk grid, a reload or a knock keeps its own) and the weapon has one, else
## `path`.
static func path_or(rig: CutRig, art: String, weapon: StringName, path: String) -> String:
	var cut: String = RivetCut.path_of(rig, art, weapon)  # n45: the katana's drawn cut
	if cut != "":
		return cut
	if LEFT_LONG_GUNS.has(weapon) and not RivetReload.on(rig) and RivetFrames.oct_of(rig) == 4:
		if (
			path.ends_with("_left.png")
			and RivetStrips.draws_fire(rig, weapon, 4, RivetStrips.fire_latched(rig))
		):
			return path.trim_suffix("_left.png") + LEFT_FIRE_FILE
	var thrust: String = RivetThrust.path_or(rig, art, weapon, path)  # n17: a lunge's drawn thrust
	if not enabled or weapon == &"" or thrust != path:
		return thrust
	var eq: String = RivetStrips.DIR + art + "/rivet_eq_" + String(weapon)
	var w: String = _plasma_grid(rig, weapon, path, eq)  # n32 02e
	if w != "":
		return w if RivetStrips.has_file(w) else path
	if not winding(rig):
		var on: bool = struck(rig) and not past_follow(rig)  # 04h: back in guard by last cut + 7
		if left_strike and path == eq + "_left.png" and on and _strikes_left(rig, weapon):
			w = eq + LEFT_STRIKE_FILE
	elif path == eq + ".png":
		w = eq + FILE
	elif path == eq + "_left.png":
		w = eq + LEFT_FILE
	return w if w != "" and RivetStrips.has_file(w) else path


## n32 melee 02e (--plasma-wide): the bladeless claw strike grid (RivetStrike.STRIP) for the
## plasma sword's equipped strips from its cut on (RivetSwipe.plasma_held), else "".
static func _plasma_grid(rig: CutRig, weapon: StringName, path: String, eq: String) -> String:
	if not RivetSwipe.plasma_held(rig, weapon) or not path in [eq + ".png", eq + "_left.png"]:
		return ""
	return eq.get_base_dir() + "/" + RivetStrike.STRIP


## n15: a blade's drawn left strike only where its strike is drawn (BLADE_LEFT).
static func _strikes_left(rig: CutRig, weapon: StringName) -> bool:
	return not BLADE_LEFT.has(weapon) or RivetSwipe.blade_drawn(RivetFrames.oct_of(rig))


## Seconds `rig`'s strike holds past its recovery: HOLD_TICKS for a blade out, else 0.
## n39 (--rivet-feel): the bare claw holds CLAW_HOLD_TICKS too. Its chain's next swing reaches the
## rig a tick after the last one's clip ends, and for that frame he stood in his walk cell.
## The answer's hang (RivetBeats IMPACT) runs under the clip: its ticks are held on top, or the
## clip ends with the hang and he stands one frame in his walk cell before the chain goes on.
static func hold_s(rig: CutRig) -> float:
	var feel: RivetBeats = RivetBeatsDraw.of(rig)
	var hang: int = RivetBeats.IMPACT_HOLD if feel != null and feel.open_left > 0 else 0
	var blade: bool = BLADE_LEFT.has(RivetFrames.weapon_of(rig))
	if feel != null and not blade:  # the claw, bare or with a gun in the other hand
		return float(CLAW_HOLD_TICKS + hang) * SimClock.TICK_DT
	if not hold or not blade:
		return 0.0
	return float(HOLD_TICKS + hang) * SimClock.TICK_DT


## True while the view's strike clip is inside its wind-up phase.
static func winding(rig: CutRig) -> bool:
	var t: float = rig.clips.strike_t
	return t >= 0.0 and t < rig.clips.strike_ph.x


## True while the view's strike clip is past its wind-up (the strike and its recovery).
static func struck(rig: CutRig) -> bool:
	var t: float = rig.clips.strike_t
	return t >= 0.0 and t >= rig.clips.strike_ph.x


## n33 04h: the clip tick of the strike's last cut (MeleeSweep.window's last, rebuilt from the
## clip's phases: ceil(w + a + 0.12 r) + 1 in ticks, the view clip leading the sim by two).
static func last_cut_tick(rig: CutRig) -> int:
	var ph: Vector3 = rig.clips.strike_ph
	var dt: float = SimClock.TICK_DT
	return int(ceilf((ph.x + ph.y + 0.12 * ph.z) / dt - 0.001)) + 1


## n33 04h: true from the tick after last cut + FOLLOW_KEEP ticks: the drawn weapon is back in guard
## (view only; `struck` and the clip's hold stay for the next swing and the reach).
static func past_follow(rig: CutRig) -> bool:
	var t: float = rig.clips.strike_t
	if not follow or t < 0.0:
		return false
	var from: int = last_cut_tick(rig) + FOLLOW_KEEP + 1
	return t >= (float(from) - 0.5) * SimClock.TICK_DT


## n33 04h: a strike clip is running and its drawn weapon is still in follow-through.
static func striking(rig: CutRig) -> bool:
	return rig.clips.strike_t >= 0.0 and not past_follow(rig)


## True for a strip this slot owns (a wind-up strip or the drawn left strike).
static func owns(path: String) -> bool:
	return (
		path.ends_with(FILE) or path.ends_with(LEFT_STRIKE_FILE) or path.ends_with(LEFT_FIRE_FILE)
	)


## The cell count of a wind-up or left strike strip at `path` (RivetStrips.cells_of).
static func cells_of(path: String) -> int:
	return CELLS if path.ends_with(FILE) and not path.ends_with(LEFT_FILE) else LEFT_CELLS


## A short strip's cell and mirror for octant `o`: the wind-up strip's camera cell facing the
## camera (where a melee strike draws its camera cell), else its side cell (mirrored on the left);
## the left wind-up's one cell unmirrored; any other short strip RivetStrips.small_cell unmirrored.
static func small_of(o: int, cells: int) -> Vector2i:
	if cells == LEFT_CELLS:
		return Vector2i(SIDE, 0)
	if cells != CELLS:
		return Vector2i(RivetStrips.small_cell(o, cells), 0)
	if o == 2:
		return Vector2i(CAM, 0)
	return Vector2i(SIDE, RivetFrames.LEFT[o])
