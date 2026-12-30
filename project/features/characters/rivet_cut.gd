class_name RivetCut
extends RefCounted
## n45 blade-swing (`--blade-swing-n45`): the katana's cut drawn as one motion in all eight facings
## (tools/art/rivet_cut.py): five facings front to back, mirrored for the left, by six stations of
## the blade. Each tick shows the station whose blade lies nearest to where the sim's sweep is
## (MeleeSwing.angle as MeleeSweep.drawn takes it), so what a player sees touch is what is hit. A
## swing from his left (MeleeSweep.side) runs the other way through the same drawings.
## A chain whose third hit lunges keeps RivetThrust's strip for it. Render only: no tick, reach or
## damage is read back.

enum Station { COILED, UNWIND, CONTACT, THROUGH, WIDE, GUARD }

const FLAG: String = "--blade-swing-n45"
const FILE: String = "rivet_cut_%s.png"
const DRAWN: Array[StringName] = [&"katana"]
const TABLE: String = "res://data/tables/rivet_cut.json"
const SCHEMA: String = "gtai.rivet-cut/1"
const COLS: int = 6
const ROWS: int = 5
## The stations a cut passes, right to left; GUARD is none of them.
const SWUNG: int = 5
## The rig's clip runs this many ticks ahead of the hit it shows (RivetStrike); it tells the time
## when the hit has ended before its clip.
const LEAD: float = 2.0
## Half the katana's cut (rad): acos of its rows' cone_dot, 0.30 and 0.32 (RivetHeldView).
const ARC: float = 1.25
const THRUST: int = 3  ## The boss chain's hit that goes straight in.
## A shorter wind-up is no swing: the claws' shock (ArenaRigs).
const SHOCK_TICKS: float = 2.5
const SIDE: StringName = &"rivet_cut_side"
const COMBO: StringName = &"rivet_cut_combo"

static var _sheets: Dictionary[String, Sheet] = {}


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## The cut's sheet for `weapon` under view art `art`; "" where none is drawn or the lane is off.
static func sheet(art: String, weapon: StringName) -> String:
	if not on() or not DRAWN.has(weapon):
		return ""
	var path: String = RivetStrips.DIR + art + "/" + FILE % weapon
	return path if RivetStrips.has_file(path) else ""


## The sheet while `rig` swings the blade, else "".
static func path_of(rig: CutRig, art: String, weapon: StringName) -> String:
	var ph: Vector3 = rig.clips.strike_ph
	if rig.clips.strike_t < 0.0 or rig.clips.rolling() or ph.x < SHOCK_TICKS * SimClock.TICK_DT:
		return ""
	var path: String = sheet(art, weapon)
	var lunges: bool = path != "" and RivetHalves.hit_index(rig) == THRUST
	return "" if lunges and RivetThrust.lunge_ticks(weapon, ph) > 0 else path


static func shows(card: Sprite2D) -> bool:
	return card != null and str(card.get_meta(RivetFrames.ON, "")).contains("/rivet_cut_")


## The boss chain's third hit: the blade goes straight in and paints no arc.
static func thrusts(rig: CutRig) -> bool:
	return shows(rig.head_card) and RivetHalves.hit_index(rig) == THRUST


## True when the arc follows the sim's own sector (RivetSwipeView): the bare claw and a drawn cut.
static func swept(rig: CutRig, table: StringName) -> bool:
	return table == MeleeTable.CLAW or shows(rig.head_card)


## The arc's way against the sim's sweep: only a claw's blow is ever drawn the other way round.
static func way(rig: CutRig) -> float:
	return 1.0 if shows(rig.head_card) else RivetBlow.swoosh(rig)


## The station drawn now, for his facing octant `o`.
static func station(rig: CutRig, o: int) -> Station:
	var ph: Vector3 = rig.clips.strike_ph
	var t: float = at(rig)
	var half: float = SimClock.TICK_DT * 0.5
	var from: float = MeleeSwing.cut_start(ph) - half
	var last: float = (ph.x + ph.y + ph.z * 0.12) + half
	var after: float = last + RivetWindup.FOLLOW_KEEP * SimClock.TICK_DT
	if RivetHalves.hit_index(rig) == THRUST:
		return Station.CONTACT if t >= from and t < after else Station.GUARD
	if t >= after:
		return Station.GUARD
	return nearest(rig.face_to + sweep(maxf(t, from), ph, side(rig)), o)


## The rig feed names the hit whose clip it starts and the side the sim sweeps it from (ArenaRigs).
static func tell(rig: CutRig, combo: MeleeCombo) -> void:
	RivetHalves.tell_hit(rig, combo.hit_index)
	if rig != null:
		rig.set_meta(SIDE, MeleeSweep.side(combo))
		rig.set_meta(COMBO, combo)


## Seconds into the hit he is drawn in: the sim's own tick, so a hit-stop holds the blade in place.
static func at(rig: CutRig) -> float:
	var combo: MeleeCombo = rig.get_meta(COMBO) if rig.has_meta(COMBO) else null
	if combo != null and combo.hit_index > 0 and combo.hit_index == RivetHalves.hit_index(rig):
		return combo.tick_in * SimClock.TICK_DT
	return maxf(rig.clips.strike_t - LEAD * SimClock.TICK_DT, 0.0)


## +1 for a cut from his right to his left, -1 for one from his left.
static func side(rig: CutRig) -> float:
	return rig.get_meta(SIDE, 1.0)


## The sim's blade off the aim (rad) at `t` seconds of a hit with phases `ph`.
static func sweep(t: float, ph: Vector3, turn: float) -> float:
	return MeleeSwing.angle(t, ph, turn, ARC)


## The station whose drawn blade is nearest to the screen angle `want` in octant `o`.
static func nearest(want: float, o: int) -> Station:
	var best: int = Station.CONTACT
	for i: int in SWUNG:
		if absf(angle_difference(want, lies(i, o))) < absf(angle_difference(want, lies(best, o))):
			best = i
	return best as Station


## The screen angle (rad) of the blade drawn at station `i` in octant `o`, about the arc's centre.
static func lies(i: int, o: int) -> float:
	var turns: PackedFloat32Array = _sheet(ViewMode.shared().art).turns
	var turn: float = deg_to_rad(turns[RigHeadCard.OCT_FRAME[o] * SWUNG + i])
	return o * PI * 0.25 + (-turn if RigHeadCard.OCT_FLIP[o] == 1 else turn)


## Poses `card` when it shows the cut; `s` = screen px per figure px.
static func placed(rig: CutRig, card: Sprite2D, s: float, h_px: float) -> bool:
	if not shows(card):
		return false
	var o: int = RivetFrames.oct_of(rig)
	card.hframes = COLS
	card.vframes = ROWS
	card.frame_coords = Vector2i(station(rig, o), RigHeadCard.OCT_FRAME[o])
	card.flip_h = RigHeadCard.OCT_FLIP[o] == 1
	var cell: Vector2 = card.texture.get_size() / Vector2(COLS, ROWS)
	card.offset = Vector2(-cell.x * 0.5, _sheet(_art(card)).foot[card.frame_coords.y] - cell.y)
	card.global_rotation = 0.0
	card.global_scale = Vector2(s, s) / RivetWalk.RES
	card.global_position = rig.global_position
	rig.set_meta(RigCastShadows.CAST_HIP, h_px / RigCastShadows.BODY_IN_HIPS)
	return true


## The drawn blade's tip (global px); the card's origin is his ground point.
static func tip(card: Sprite2D) -> Vector2:
	var cell: Vector2i = card.frame_coords
	var p: Vector2 = _sheet(_art(card)).tips[cell.y * COLS + cell.x]
	return card.to_global(Vector2(-p.x if card.flip_h else p.x, p.y))


static func _art(card: Sprite2D) -> String:
	return str(card.get_meta(RivetFrames.ON, "")).get_base_dir().get_file()


static func _sheet(art: String) -> Sheet:
	if _sheets.is_empty():
		_load()
	return _sheets[art]


static func _load() -> void:
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	var rows: Dictionary = t.object(t.raw, "sheets")
	for art: String in rows:
		var row: Dictionary = t.object(rows, art)
		var out: Sheet = Sheet.new()
		for up: float in t.array(row, "foot"):
			@warning_ignore("return_value_discarded")
			out.foot.append(up)
		for line: Array in t.array(row, "tips"):
			for i: int in COLS:
				@warning_ignore("return_value_discarded")
				out.tips.append(Vector2(float(str(line[2 * i])), float(str(line[2 * i + 1]))))
		for line: Array in t.array(row, "turns"):
			for turn: float in line:
				@warning_ignore("return_value_discarded")
				out.turns.append(turn)
		_sheets[art] = out


class Sheet:
	extends RefCounted
	var foot: PackedFloat32Array = []
	var tips: PackedVector2Array = []
	var turns: PackedFloat32Array = []
