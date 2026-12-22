class_name KrumpGeneral
extends RefCounted
## The general on foot as he is drawn (n37 art, generated: steam/ai-provenance/2026-12.jsonl;
## render only). Two sheets of 5 facings across (toward the camera .. away, the side view facing
## right): the WALK sheet (4 walk frames down, the sabre carried low) and the FENCE sheet (4
## poses down, cells twice as wide so a full lunge fits unshrunk). `row` says which pose the
## fight is in; KrumpBodyView draws it through KrumpGait and KrumpPose like the suit. n38: the
## TELLS sheet (same cells; the sabre raised for a cut, the point aimed for a lunge, the pistol
## aimed) is his body through each wind-up, so with the floor zones off the tell is the pose.

enum Row {
	GUARD,
	CUT,
	LUNGE,
	PARRY,
	WIND_CUT,
	WIND_LUNGE,
	AIM,
	WIND_BACK,
	CUT_BACK,
	REEL,
	STRUCK,
	KNEEL,
	COVER
}

const WALK: String = "res://features/bosses/krump/art/krump_general_walk.png"
const FENCE: String = "res://features/bosses/krump/art/krump_general_fence.png"
const TELLS: String = "res://features/bosses/krump/art/krump_general_tells.png"
## n39 (--boss-poses; generated: gtai-art/n39-bossart-general): the backhand cut's own wind-up
## (the blade wrapped back over his left shoulder: the n38 sheet raised it over the right for
## both cuts) and its swing out wide, and the REEL of a turned blow or a broken stance. Its cells
## are 420 px wide (the fence and tells sheets' are 308): the wide cut stays on his feet.
const ACTS: String = "res://features/bosses/krump/art/krump_general_acts.png"
## n39 round 2 (generated, the acts sheet's cells): what the duel does to him. STRUCK (the
## counter-strike: folded over his belly, the sabre's point dropped), KNEEL (his stance broken:
## on one knee, leaning on the planted sabre) and COVER (a hit has glanced off his brace: the
## blade held flat over his ducked head).
const REELS: String = "res://features/bosses/krump/art/krump_general_reels.png"
const BACK: StringName = &"sabre_back"
## The first Row drawn from the TELLS sheet, from the ACTS sheet and from the REELS sheet.
const FIRST_TELL: int = Row.WIND_CUT
const FIRST_ACT: int = Row.WIND_BACK
const FIRST_REEL: int = Row.STRUCK
## A broken stance knocks him back (REEL) this long, then he is down on his knee.
const KNOCK_TICKS: int = 20
const COLS: int = 5
const ROWS: int = 4
## A cell's drawn height (m), and where the soles sit in it (share of its height, as packed).
const CELL_M: float = 3.6
const FEET_K: float = 0.984
## He stands en garde, not at ease, with Rivet this near (m).
const GUARD_M: float = 6.0
## Ticks of a blow's recovery he holds its last pose (a lunge's: its full extension).
const HOLD_TICKS: int = 14
const NO_ROW: int = -1
## Round 4 (render only): what the duel does to him is drawn inside a brush-ink rim this thick
## (canvas px at Ink's 48 px/m), so the man of Rivet's size reads over the contact's white flare,
## sparks and rings at game zoom; and the cells it rims.
const RIM_PX: float = 4.0
const RIM_ROWS: Array[int] = [Row.REEL, Row.STRUCK, Row.KNEEL, Row.COVER]
## n43 weight: the tell's pose -> the pose it strikes in, on a sheet of the same cells.
const STRIKES: Dictionary[int, int] = {
	Row.WIND_CUT: Row.CUT, Row.WIND_LUNGE: Row.LUNGE, Row.WIND_BACK: Row.CUT_BACK
}

## n39 r2: the next draw's shear about the feet (BossRecoilPose.bend: thrown by a parry, folded
## by the counter-strike); the body view sets it each frame.
var bend: Transform2D = Transform2D.IDENTITY
## n43 weight: his limbs from one cell to the next (null: flag off).
var weight: KrumpWeight = null
var _walk: Texture2D = null
var _fence: Texture2D = null
var _tells: Texture2D = null
var _acts: Texture2D = null
var _reels: Texture2D = null


func _init() -> void:
	_walk = load(WALK) as Texture2D
	_fence = load(FENCE) as Texture2D
	if ResourceLoader.exists(TELLS):
		_tells = load(TELLS) as Texture2D
	if ResourceLoader.exists(ACTS):
		_acts = load(ACTS) as Texture2D
	if ResourceLoader.exists(REELS):
		_reels = load(REELS) as Texture2D


## The fence pose of fight `f` now, or NO_ROW = he walks (or stands at ease). `near`: Rivet's
## distance (m); `moving`: his feet are stepping.
static func row(f: BossFight, fence: KrumpFence, near: float, moving: bool) -> int:
	var own: int = _own(f) if BossPoseFlag.on() else NO_ROW
	if own != NO_ROW:
		return own
	if fence.covered():
		return Row.PARRY
	var a: BossAttack = f.attack
	var lunges: bool = a != null and a.shape == BossAttack.Shape.CHARGE
	var shoots: bool = a != null and a.shape == BossAttack.Shape.LINE
	if a != null and f.state == BossFight.State.ACTIVE:
		return Row.LUNGE if lunges else (Row.GUARD if shoots else Row.CUT)
	if a != null and f.state == BossFight.State.RECOVER and f.t <= HOLD_TICKS and not shoots:
		return Row.LUNGE if lunges else Row.CUT
	if f.state == BossFight.State.WINDUP and a != null:
		return Row.AIM if shoots else (Row.WIND_LUNGE if lunges else Row.WIND_CUT)
	if f.state == BossFight.State.RECOVER:
		return Row.GUARD
	if f.state == BossFight.State.IDLE and not moving and near <= GUARD_M:
		return Row.GUARD
	return NO_ROW


## n39: the acts sheet's row for this beat (a broken stance reels; the backhand cut winds up
## and swings in its own cells), or NO_ROW.
static func _own(f: BossFight) -> int:
	if BossHurt.counter_age(f) >= 0:
		return Row.STRUCK
	if f.state == BossFight.State.DOWN:
		return Row.REEL if f.t < KNOCK_TICKS else Row.KNEEL
	if BossHurt.guarding(f):
		return Row.COVER
	if f.attack == null or f.attack.id != BACK:
		return NO_ROW
	if f.state == BossFight.State.WINDUP:
		return Row.WIND_BACK
	var held: bool = f.state == BossFight.State.RECOVER and f.t <= HOLD_TICKS
	return Row.CUT_BACK if f.state == BossFight.State.ACTIVE or held else NO_ROW


## Round 4: the duel's answer over `pose`: the counter-strike's fold and a broken stance win;
## else a turned blow, or a perfect answer that still holds him open (BossHurt.opened_age: as
## long as the duel's reel lasts), knocks him back on his heels (REEL).
static func hurt_row(f: BossFight, stance: BossStance, pose: int) -> int:
	if pose == Row.STRUCK or f.state == BossFight.State.DOWN or not BossPoseFlag.on():
		return pose
	var open: bool = BossHurt.opened_age(f) >= 0 and f.state != BossFight.State.WINDUP
	return Row.REEL if BossHurt.parried(f, stance) or open else pose


## n43 weight: his beat, and the sheet and line `pose` is about to strike in.
func weigh(f: BossFight, pose: int) -> void:
	var goal: Array = _sheet_of(STRIKES[pose] if STRIKES.has(pose) else pose)
	var tex: Texture2D = goal[0]
	var line: int = goal[1]
	if weight != null:
		weight.read(f, pose in RIM_ROWS, tex if STRIKES.has(pose) else null, line)


## The sheet and its line for fence pose `pose` (a missing later sheet falls back a sheet).
func _sheet_of(pose: int) -> Array:
	if pose >= FIRST_REEL and _reels != null:
		return [_reels, pose - FIRST_REEL, Row.size() - FIRST_REEL]
	if pose >= FIRST_REEL:  # no reels sheet: he reels, or parries
		pose = Row.PARRY if pose == Row.COVER else Row.REEL
	if pose >= FIRST_ACT and _acts != null:
		return [_acts, pose - FIRST_ACT, FIRST_REEL - FIRST_ACT]
	if pose >= FIRST_ACT:  # no acts sheet: the n38 cells
		pose = [Row.WIND_CUT, Row.CUT, Row.GUARD][pose - FIRST_ACT]
	if pose >= FIRST_TELL and _tells != null:
		return [_tells, pose - FIRST_TELL, FIRST_ACT - FIRST_TELL]
	return [_fence, Row.GUARD if pose >= FIRST_TELL else pose, ROWS]


## One cell standing on `at` (m) facing `facing`: `cell` = (fence pose or NO_ROW, walk frame).
func draw(ci: CanvasItem, at: Vector2, facing: Vector2, cell_of: Vector2i, tint: Color) -> void:
	var pose: int = cell_of.x
	var of: Array = [_walk, cell_of.y, ROWS] if pose == NO_ROW else _sheet_of(pose)
	var sheet: Texture2D = of[0]
	if sheet == null:
		return
	var line: int = of[1]
	var rows: int = of[2]
	var cell: Vector2 = Vector2(sheet.get_width() / float(COLS), sheet.get_height() / float(rows))
	var h: float = CELL_M * KrumpDraw.PX
	var w: float = h * cell.x / cell.y
	var src: Rect2 = Rect2(Vector2(KrumpBodyView.column(facing), line) * cell, cell)
	var flip: float = -1.0 if facing.x < 0.0 else 1.0
	var stand: Transform2D = (
		Transform2D(0.0, KrumpDraw.px(at))
		* bend
		* Transform2D(Vector2(flip, 0.0), Vector2.DOWN, Vector2.ZERO)
	)
	var dst: Rect2 = Rect2(Vector2(-w * 0.5, -h * FEET_K), Vector2(w, h))
	if weight != null and weight.draw(ci, sheet, src, stand * KrumpWeight.fit(dst, src), tint):
		return
	ci.draw_set_transform_matrix(stand)
	if pose in RIM_ROWS and BossPoseFlag.on():
		_rim(ci, sheet, dst, src, tint.a)
	ci.draw_texture_rect_region(sheet, dst, src, tint)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The cell's silhouette in ink, RIM_PX out on eight sides, under the cell itself.
static func _rim(ci: CanvasItem, sheet: Texture2D, dst: Rect2, src: Rect2, alpha: float) -> void:
	var ink: Color = BossView.INK_INK
	ink.a = alpha
	for i: int in 8:
		var off: Vector2 = Vector2.from_angle(TAU * float(i) / 8.0) * RIM_PX
		ci.draw_texture_rect_region(sheet, Rect2(dst.position + off, dst.size), src, ink)
