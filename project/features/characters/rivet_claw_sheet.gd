class_name RivetClawSheet
extends RefCounted
## n43 claw: the drawn sheets of Rivet's claw work (tools/art/rivet_claw.py): five facings, front
## to back, mirrored for the left, by four poses. `rivet_grab.png` holds a finisher's victim
## (ClawHold), `rivet_blows.png` is the backhand and the slam (RivetBlow).

enum Grab { SEIZE, HOIST, OVERHEAD, HURL }

const GRAB: String = "rivet_grab.png"
const COLS: int = 5
const ROWS: int = 4
## The foot line above a cell's bottom (sheet px).
const FOOT: float = 24.0
## Where the claw's mouth closes: x, y per facing, a row per pose (cell px of rivet_grab.png).
const GRIP: PackedFloat32Array = [
	122.0,
	170.0,
	146.0,
	157.0,
	265.0,
	112.0,
	246.0,
	92.0,
	234.0,
	74.0,
	96.0,
	51.0,
	98.0,
	52.0,
	203.0,
	46.0,
	217.0,
	49.0,
	222.0,
	46.0,
	95.0,
	37.0,
	96.0,
	37.0,
	146.0,
	42.0,
	222.0,
	43.0,
	222.0,
	40.0,
	143.0,
	166.0,
	177.0,
	165.0,
	227.0,
	147.0,
	299.0,
	132.0,
	265.0,
	79.0,
]

## The middle of the closed claw per facing, a row per holding pose (cell px of rivet_grab.png):
## what lies over the body it grips (FinaleHold's fingers).
const FIST: PackedFloat32Array = [
	122.0,
	162.0,
	142.0,
	158.0,
	255.0,
	110.0,
	240.0,
	94.0,
	229.0,
	74.0,
	97.0,
	51.0,
	99.0,
	54.0,
	202.0,
	53.0,
	217.0,
	52.0,
	221.0,
	47.0,
	96.0,
	47.0,
	96.0,
	48.0,
	142.0,
	69.0,
	221.0,
	51.0,
	221.0,
	49.0,
]


## The sheet Rivet's held finisher draws under `art`, "" with none.
static func grab_path(rig: CutRig, art: String) -> String:
	var hold: ClawHold = ClawHold.of(rig)
	if hold == null or not hold.shown(rig):
		return ""
	var path: String = RivetStrips.DIR + art + "/" + GRAB
	return path if RivetStrips.has_file(path) else ""


static func shows(card: Sprite2D, file: String) -> bool:
	return card != null and str(card.get_meta(RivetFrames.ON, "")).ends_with("/" + file)


## Poses `card` on the grab sheet when it shows it; `s` = screen px per figure px.
static func placed(rig: CutRig, card: Sprite2D, s: float) -> bool:
	var hold: ClawHold = ClawHold.of(rig)
	if hold == null or not shows(card, GRAB):
		return false
	pose(rig, card, s, hold.row(), hold.octant())
	return true


static func pose(rig: CutRig, card: Sprite2D, s: float, row: int, oct: int) -> void:
	card.hframes = COLS
	card.vframes = RivetBlow.Row.size() if shows(card, RivetBlow.FILE) else ROWS
	card.frame_coords = Vector2i(RigHeadCard.OCT_FRAME[oct], row)
	card.flip_h = RigHeadCard.OCT_FLIP[oct] == 1
	var cell: Vector2 = card.texture.get_size() / Vector2(COLS, card.vframes)
	card.offset = Vector2(-cell.x * 0.5, FOOT - cell.y)
	card.global_rotation = 0.0
	card.global_scale = Vector2(s, s) / RivetWalk.RES
	card.global_position = rig.global_position


## The claw's mouth on the posed grab card, in the card's parent space of `global_position`.
static func grip(card: Sprite2D) -> Vector2:
	var p: Vector2 = grip_px(card.frame_coords)
	if card.flip_h:
		p.x = card.texture.get_width() / float(COLS) - p.x
	return card.global_transform * (card.offset + p)


static func grip_px(at: Vector2i) -> Vector2:
	return _point(GRIP, at)


static func fist_px(at: Vector2i) -> Vector2:
	return _point(FIST, at)


static func _point(table: PackedFloat32Array, at: Vector2i) -> Vector2:
	var i: int = 2 * (at.y * COLS + at.x)
	return Vector2(table[i], table[i + 1])
