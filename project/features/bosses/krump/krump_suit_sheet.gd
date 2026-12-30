class_name KrumpSuitSheet
extends RefCounted
## The command suit as it is drawn (n38 art, generated: steam/ai-provenance/2026-12.jsonl, round
## gtai-art/krump-n38; render only). Three sheets, 5 facings across (toward the camera .. away,
## the side view facing right; the left views mirrored): WALK (4 walk frames down, 288 px cells),
## MOVES (stomp, punch, sweep, bellow; cells twice as wide so a full blow fits) and HURT (stagger,
## coil, wreck). The general sits in the dome and the megaphone is on it: no drawn cockpit. `cell`
## says which pose the fight is in: with the floor zones off, this pose IS the tell (n38 gap 1).

enum Sheet { WALK, MOVES, HURT, TELLS, ACTS, REELS }
enum Move { STOMP, PUNCH, SWEEP, BELLOW }
enum Hurt { STAGGER, COIL, WRECK }
## n39 (--boss-poses; generated: gtai-art/n39-bossart-krump): the charge's own brace (crouched
## low behind a dropped shoulder), the cross's hammer (a fist straight up), and SPENT: bent
## double with the fist stuck in the floor, the rest of a blow's recovery (the opening).
enum Tell { BRACE, HAMMER, SPENT }
## n39, a second sheet: POINT (an arm stretched out, calling the airstrike in: not the
## megaphone's bellow), STOMP_DOWN (the foot driven into the floor, crouched over it) and CHARGE
## (sprinting shoulder first): the stomp and the charge had no strike cell, he walked through them.
enum Act { POINT, STOMP_DOWN, CHARGE }
## n39 round 2, a third sheet: what Rivet's defence does to the suit. RECOIL (a perfect parry:
## thrown back on its heels, both arms flung up and wide), STRUCK (the counter-strike: folded
## double over the belly, a knee buckling) and GUARD (covered up behind crossed forearms: a hit
## has just glanced off his brace).
enum Reel { RECOIL, STRUCK, GUARD }

const WALK: String = "res://features/bosses/krump/art/krump_suit_walk.png"
const MOVES: String = "res://features/bosses/krump/art/krump_suit_moves.png"
const HURT: String = "res://features/bosses/krump/art/krump_suit_hurt.png"
const TELLS: String = "res://features/bosses/krump/art/krump_suit_tells.png"
const ACTS: String = "res://features/bosses/krump/art/krump_suit_acts.png"
const REELS: String = "res://features/bosses/krump/art/krump_suit_reels.png"
const COLS: int = 5
## A walk cell's drawn height (m, about three Rivets), and where the soles sit (row 259 of 288).
const CELL_M: float = 8.0
const FEET_K: float = 259.0 / 288.0
## Ticks of a blow's recovery the suit holds the blow's pose (the arm still out: the opening).
const HOLD_TICKS: int = 10
const FISTS: Array[StringName] = [&"fist_jab", &"fist_cross"]
const CROSS: StringName = &"fist_cross"
const NO_CELL: Vector2i = Vector2i(-1, -1)
## The blows whose arm ends up in the floor (SPENT after the held pose).
const SPENDS: Array[StringName] = [&"fist_jab", &"fist_cross", &"backhand"]

## n39 r2: the next draw's shear about the feet (BossRecoilPose.bend: thrown by a parry, folded
## by the counter-strike); the body view sets it each frame.
var bend: Transform2D = Transform2D.IDENTITY
## n43 weight: the live suit's limbs from one cell to the next (null: the wreck, or flag off).
var weight: KrumpWeight = null
## The medal on his left fist, laid under or over the drawing (the live suit's only).
var medal: KrumpMedalArm = null
var _sheets: Array[Texture2D] = []


func _init() -> void:
	for path: String in [WALK, MOVES, HURT, TELLS, ACTS, REELS]:
		_sheets.append(load(path) as Texture2D if ResourceLoader.exists(path) else null)


## The (sheet, row) the suit of fight `f` is drawn in now; `frame` = the gait's walk frame.
## `parried` (n39): Rivet has just turned a blow of his (BossHurt): he staggers. `going` (n45): he
## has set off out of his recovery (KrumpLook).
static func cell(f: BossFight, frame: int, parried: bool = false, going: bool = false) -> Vector2i:
	var walk: Vector2i = Vector2i(Sheet.WALK, frame)
	var reel: Vector2i = _reel(f) if BossPoseFlag.on() else NO_CELL
	if reel != NO_CELL:
		return reel
	if f.state == BossFight.State.DOWN or parried:
		return Vector2i(Sheet.HURT, Hurt.STAGGER)
	var a: BossAttack = f.attack
	if a == null or going:
		return walk
	var own: Vector2i = _own(f, a) if BossPoseFlag.on() else NO_CELL
	if own != NO_CELL:
		return own
	var held: bool = f.state == BossFight.State.RECOVER and f.t <= HOLD_TICKS
	if a.id == &"megaphone" and f.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE]:
		return Vector2i(Sheet.MOVES, Move.BELLOW)
	if f.state == BossFight.State.WINDUP:
		if a.id == KrumpMoves.AIRSTRIKE:
			return Vector2i(Sheet.MOVES, Move.BELLOW)  # he shouts the strike in; the shell falls
		if KrumpPose.stomps(a):
			return Vector2i(Sheet.MOVES, Move.STOMP)  # the raised foot: the stomp's tell
		if a.id in FISTS or KrumpPose.charges(a):
			return Vector2i(Sheet.HURT, Hurt.COIL)  # the cocked fist; braced for the charge
		if a.id == &"backhand":
			return Vector2i(Sheet.MOVES, Move.SWEEP)  # the shield arm flung out wide
		return walk
	if f.state == BossFight.State.ACTIVE or held:
		if a.id in FISTS:
			return Vector2i(Sheet.MOVES, Move.PUNCH)
		if a.id == &"backhand":
			return Vector2i(Sheet.MOVES, Move.SWEEP)
	return walk


## n39 r2: the reels sheet's cell for what Rivet's defence has just done to him, or NO_CELL.
static func _reel(f: BossFight) -> Vector2i:
	if BossHurt.counter_age(f) >= 0:
		return Vector2i(Sheet.REELS, Reel.STRUCK)
	if BossHurt.perfect_age(f) >= 0:
		return Vector2i(Sheet.REELS, Reel.RECOIL)
	return Vector2i(Sheet.REELS, Reel.GUARD) if BossHurt.guarding(f) else NO_CELL


## n39: the cell of the tells or acts sheet this beat of blow `a` has, or NO_CELL.
static func _own(f: BossFight, a: BossAttack) -> Vector2i:
	var held: bool = f.state == BossFight.State.RECOVER and f.t <= HOLD_TICKS
	var striking: bool = f.state == BossFight.State.ACTIVE or held
	if a.id == KrumpMoves.AIRSTRIKE and (f.state == BossFight.State.WINDUP or striking):
		return Vector2i(Sheet.ACTS, Act.POINT)
	if f.state == BossFight.State.WINDUP:
		if KrumpPose.charges(a):
			return Vector2i(Sheet.TELLS, Tell.BRACE)
		if a.id == CROSS:
			return Vector2i(Sheet.TELLS, Tell.HAMMER)
	if striking and KrumpPose.stomps(a):
		return Vector2i(Sheet.ACTS, Act.STOMP_DOWN)
	if striking and KrumpPose.charges(a):
		return Vector2i(Sheet.ACTS, Act.CHARGE)
	var spends: bool = a.id in SPENDS or KrumpPose.charges(a)
	if f.state == BossFight.State.RECOVER and not held and spends:
		return Vector2i(Sheet.TELLS, Tell.SPENT)
	return NO_CELL


## n43 weight: the cell this tell strikes in, or NO_CELL (it has none of its own).
static func strike_cell(f: BossFight) -> Vector2i:
	if f.state != BossFight.State.WINDUP or f.attack == null or not BossPoseFlag.on():
		return NO_CELL
	if f.attack.id in FISTS:
		return Vector2i(Sheet.MOVES, Move.PUNCH)
	if KrumpPose.stomps(f.attack):
		return Vector2i(Sheet.ACTS, Act.STOMP_DOWN)
	return Vector2i(Sheet.ACTS, Act.CHARGE) if KrumpPose.charges(f.attack) else NO_CELL


## n43 weight: his beat, and the cell he is about to strike in.
func weigh(f: BossFight, parried: bool) -> void:
	if weight == null:
		return
	var goal: Vector2i = strike_cell(f)
	var tex: Texture2D = _sheets[goal.x] if goal.x >= 0 else null
	weight.read(f, parried or BossHurt.counter_age(f) >= 0, tex, goal.y)


## The cell's rect about his feet, not mirrored, and the rect of the sheet it shows.
func _rects(facing: Vector2, of: Vector2i) -> Array[Rect2]:
	var sheet: Texture2D = _sheets[of.x]
	var rows: int = 4 if of.x in [Sheet.WALK, Sheet.MOVES] else 3
	var cell_px: Vector2 = Vector2(
		sheet.get_width() / float(COLS), sheet.get_height() / float(rows)
	)
	var h: float = CELL_M * KrumpDraw.PX
	var w: float = h * cell_px.x / cell_px.y
	var src: Rect2 = Rect2(Vector2(KrumpBodyView.column(facing), of.y) * cell_px, cell_px)
	return [Rect2(Vector2(-w * 0.5, -h * FEET_K), Vector2(w, h)), src]


## Where limb `mark` of cell `of` is drawn (px, `at` in m), or `at` itself: the sheet has no marks.
func mark(at: Vector2, facing: Vector2, of: Vector2i, limb: int) -> Vector2:
	var marks: PoseMarks = PoseMarks.of(_sheets[of.x].resource_path) if _sheets[of.x] else null
	var cell_of: Vector2i = Vector2i(KrumpBodyView.column(facing), of.y)
	if marks == null or not marks.has(cell_of):
		return KrumpDraw.px(at)
	var dest: Rect2 = _rects(facing, of)[0]
	var p: Vector2 = dest.position + marks.points(cell_of)[limb] * dest.size / marks.cell
	return _stand(at, facing) * p


func _stand(at: Vector2, facing: Vector2) -> Transform2D:
	var flip: float = -1.0 if facing.x < 0.0 else 1.0
	var mirror: Transform2D = Transform2D(Vector2(flip, 0.0), Vector2.DOWN, Vector2.ZERO)
	return Transform2D(0.0, KrumpDraw.px(at)) * bend * mirror


## One cell standing on `at` (m) facing `facing`.
func draw(ci: CanvasItem, at: Vector2, facing: Vector2, of: Vector2i, tint: Color) -> void:
	if _sheets[of.x] == null and of.x == Sheet.REELS:  # no reels sheet: the n38 stagger
		of = Vector2i(Sheet.HURT, Hurt.STAGGER)
	var sheet: Texture2D = _sheets[of.x]
	if sheet == null:
		return
	var rects: Array[Rect2] = _rects(facing, of)
	var stand: Transform2D = _stand(at, facing)
	var live: bool = medal != null and of != Vector2i(Sheet.HURT, Hurt.WRECK)
	var fist: Vector2 = KrumpMedalArm.strap(self, at, facing, of) if live else Vector2.ZERO
	var bent: bool = weight != null and weight.hosts(ci)
	if bent:
		weight.follow(sheet, rects[1], stand * KrumpWeight.fit(rects[0], rects[1]))
		fist += weight.off(KrumpMedalArm.FIST)
	if live:
		medal.lay(ci, fist, false)
	if not (bent and weight.paint(ci, tint)):
		ci.draw_set_transform_matrix(stand)
		ci.draw_texture_rect_region(sheet, rects[0], rects[1], tint)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if live:
		medal.lay(ci, fist, true)
