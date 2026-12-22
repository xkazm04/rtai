class_name RivetStrike
extends RefCounted
## n11 (the owner's "melee attack follows always only one direction"): a bare-claw strike plays the
## library's drawn strike grid (`rivet_strike.png`, tools/art/rivet_strike.py: 8 rows in the walk
## grid's facing order, columns wind-up, strike, follow-through), so the arm itself goes where he
## aims in all eight octants. Without the grid (or under --rivet-swipe=off) the old cells stand.

const STRIP: String = "rivet_strike.png"
const COLS: int = 3
const ROWS: int = 8
## The foot line above the cell's bottom (the tool prints it: a claw struck below his feet).
const FOOT_PX: Dictionary[String, float] = {"p70": 26.0, "p55": 14.0}
## A punch clip has no phases of its own: the share of it spent on wind-up, and the strike's end.
const PUNCH_WINDUP: float = 0.25
const PUNCH_CUT: float = 0.6
## Reel in through the wind-up cell for two ticks, then resume the ordinary facing or gait.
const REEL_TICKS: int = 2
static var _last_cut: Dictionary[Vector3, int] = {}


## The strike grid under `art` while a bare claw strikes, else `path`.
static func path_or(rig: CutRig, art: String, weapon: StringName, path: String) -> String:
	var grab: String = RivetClawSheet.grab_path(rig, art)
	if grab != "":  # n43 claw: a finisher that took hold
		return grab
	if not RivetSwipe.enabled or path.is_empty() or weapon != &"" or not _striking(rig):
		return path
	var grid: String = RivetStrips.DIR + art + "/" + STRIP
	if not RivetStrips.has_file(grid):
		return path
	RivetBlow.watch(rig)
	return RivetBlow.path_or(rig, art, grid)  # n43 claw: the backhand and the slam


static func _striking(rig: CutRig) -> bool:
	if rig.dead or (rig.react != null and rig.react.dying) or rig.clips.rolling():
		return false
	return rig.clips.strike_t >= 0.0 or rig.clips.active() == RigClips.Clip.PUNCH


## True when `card` shows the strike grid, or n43 claw's sheet of blows.
static func shows(card: Sprite2D) -> bool:
	return RivetClawSheet.shows(card, STRIP) or RivetClawSheet.shows(card, RivetBlow.FILE)


## The grid's column (0 wind-up, 1 strike, 2 follow-through) for the clip's progress.
static func col_of(clips: RigClips, bare: bool = false) -> int:
	if clips.strike_t >= 0.0:
		var ph: Vector3 = clips.strike_ph
		if bare and MeleeSweep.on and _past_cut(clips) > 0:
			return 0
		return 0 if clips.strike_t < ph.x else (1 if clips.strike_t < ph.x + ph.y else 2)
	var k: float = 1.0 - clips.punch_t / maxf(clips.punch_len, 0.001)
	return 0 if k < PUNCH_WINDUP else (1 if k < PUNCH_CUT else 2)


## The packed clip carries the hit's three phase lengths. RigInput.pack_hit starts a synced
## clip one tick ahead and RigClips.sample advances it once before the card is posed.
static func _past_cut(clips: RigClips) -> int:
	var ph: Vector3 = clips.strike_ph
	var dt: float = SimClock.TICK_DT
	if not _last_cut.has(ph):
		var h: MeleeHit = MeleeHit.new()
		h.windup = roundi(ph.x / dt)
		h.active = roundi(ph.y / dt)
		h.recovery = roundi(ph.z / dt)
		_last_cut[ph] = MeleeSweep.window(h).y
	var tick: int = roundi(clips.strike_t / dt) - 2
	return tick - _last_cut[ph]


static func reeled_in(rig: CutRig) -> bool:
	return (
		MeleeSweep.on
		and shows(rig.head_card)
		and RivetFrames.weapon_of(rig) == &""
		and _past_cut(rig.clips) > REEL_TICKS + roundi(rig.clips.strike_hold / SimClock.TICK_DT)
	)  # n39: the claw's own hold (RivetWindup.hold_s; 0 with --rivet-feel off) outlasts the reel


## Poses a drawn whole-figure strip (a knock, a strike); false: the caller poses a facing strip.
static func placed(rig: CutRig, card: Sprite2D, s: float, h_px: float) -> bool:
	if RivetClawSheet.placed(rig, card, s) or RivetBlow.placed(rig, card, s):
		rig.set_meta(RigCastShadows.CAST_HIP, h_px / RigCastShadows.BODY_IN_HIPS)
		return true
	if RivetKnock.shows(card):
		RivetKnock.place(rig, card, s, h_px)
		return true
	if RivetThrust.shows(card):  # n17: the lunge's drawn thrust
		RivetThrust.place(rig, card, s, h_px)
		return true
	if RivetThrust.settles(rig, card):  # n33 04b: the lunge's guard, from 2/3 in
		RivetThrust.settle(rig, card, s, h_px)
		return true
	if not shows(card):
		return false
	card.hframes = COLS
	card.vframes = ROWS
	var col: int = col_of(rig.clips, RivetFrames.weapon_of(rig) == &"")
	card.frame = RivetFrames.BASE_OCT[RivetFrames.oct_of(rig)] * COLS + col
	card.flip_h = false
	var cell: Vector2 = card.texture.get_size() / Vector2(COLS, ROWS)
	var foot: float = FOOT_PX.get(ViewMode.shared().art, RivetFrames.PAD_PX)
	card.offset = Vector2(-cell.x * 0.5, foot * RivetWalk.RES - cell.y)
	card.global_rotation = 0.0
	card.global_scale = Vector2(s, s) / RivetWalk.RES
	card.global_position = rig.global_position
	rig.set_meta(RigCastShadows.CAST_HIP, h_px / RigCastShadows.BODY_IN_HIPS)
	return true
