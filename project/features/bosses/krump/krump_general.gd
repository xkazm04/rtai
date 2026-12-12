class_name KrumpGeneral
extends RefCounted
## The general on foot as he is drawn (n37 art, generated: steam/ai-provenance/2026-12.jsonl;
## render only). Two sheets of 5 facings across (toward the camera .. away, the side view facing
## right): the WALK sheet (4 walk frames down, the sabre carried low) and the FENCE sheet (4
## poses down, cells twice as wide so a full lunge fits unshrunk). `row` says which pose the
## fight is in; KrumpBodyView draws it through KrumpGait and KrumpPose like the suit. n38: the
## TELLS sheet (same cells; the sabre raised for a cut, the point aimed for a lunge, the pistol
## aimed) is his body through each wind-up, so with the floor zones off the tell is the pose.

enum Row { GUARD, CUT, LUNGE, PARRY, WIND_CUT, WIND_LUNGE, AIM }

const WALK: String = "res://features/bosses/krump/art/krump_general_walk.png"
const FENCE: String = "res://features/bosses/krump/art/krump_general_fence.png"
const TELLS: String = "res://features/bosses/krump/art/krump_general_tells.png"
## The first Row drawn from the TELLS sheet.
const FIRST_TELL: int = Row.WIND_CUT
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

var _walk: Texture2D = null
var _fence: Texture2D = null
var _tells: Texture2D = null


func _init() -> void:
	_walk = load(WALK) as Texture2D
	_fence = load(FENCE) as Texture2D
	if ResourceLoader.exists(TELLS):
		_tells = load(TELLS) as Texture2D


## The fence pose of fight `f` now, or NO_ROW = he walks (or stands at ease). `near`: Rivet's
## distance (m); `moving`: his feet are stepping.
static func row(f: BossFight, fence: KrumpFence, near: float, moving: bool) -> int:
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


## One cell standing on `at` (m) facing `facing`: `cell` = (fence pose or NO_ROW, walk frame).
func draw(ci: CanvasItem, at: Vector2, facing: Vector2, cell_of: Vector2i, tint: Color) -> void:
	var pose: int = cell_of.x
	if pose >= FIRST_TELL and _tells == null:
		pose = Row.GUARD  # no tells sheet: en garde, as before n38
	var sheet: Texture2D = _walk if pose == NO_ROW else (_fence if pose < FIRST_TELL else _tells)
	if sheet == null:
		return
	var rows: int = ROWS if pose < FIRST_TELL else Row.size() - FIRST_TELL
	var cell: Vector2 = Vector2(sheet.get_width() / float(COLS), sheet.get_height() / float(rows))
	var h: float = CELL_M * KrumpDraw.PX
	var w: float = h * cell.x / cell.y
	var line: int = cell_of.y if pose == NO_ROW else pose
	if pose >= FIRST_TELL:
		line = pose - FIRST_TELL
	var src: Rect2 = Rect2(Vector2(KrumpBodyView.column(facing), line) * cell, cell)
	ci.draw_set_transform(KrumpDraw.px(at), 0.0, Vector2(-1.0 if facing.x < 0.0 else 1.0, 1.0))
	ci.draw_texture_rect_region(
		sheet, Rect2(Vector2(-w * 0.5, -h * FEET_K), Vector2(w, h)), src, tint
	)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
