class_name LooseLie
extends RefCounted
## n45 no-boards (--no-boards-n45, render only): nobody lies like a board. Two of the drawn falls
## end in a man stretched stiff, legs together, half as long again as he stood: the pistol's (arms
## at his sides) and the ordinary one (arms ahead). No drawing is new here: the first ends in the
## same man's curled lying from the machine pistol's death (bareheaded as he is, laid on the same
## spot, his head at the same end: LooseLieTable), the second stays in its own chest-down picture,
## one leg bent, drawn at the length he stood. Who dies, when and how far he is thrown is not asked.
## Two did not fall at all: a shocked man's standing card was pulled long, and so was, with the
## hole in it, that of a man the plasma kills outside a street finale. Both fall now (shocked).

const FLAG: String = "--no-boards-n45"
## The stiff lying row's sheet -> the same man's sheet whose last row lies loose.
const CURLED: Dictionary[String, String] = {
	"cop_patrol_pistol_snap.png": "cop_patrol_smg_stitch.png",
	"cop_riot_pistol_snap.png": "cop_riot_smg_stitch.png",
	"swat_pistol_snap.png": "swat_smg_stitch.png",
	"ped_suit_pistol_snap.png": "ped_suit_smg_stitch.png",
}
const CURLED_ROWS: int = 5
## A contractor the claw kills fell in an older man's sheet (orange vest, stiff) -> his own.
const OTHER_MAN: String = "/contractor_fall.png"
const HIS_OWN: String = "/contractor_cast_fall.png"
## The ordinary fall's chest-down row, and its size there: feet to head he is as long as he stood.
const CHEST_DOWN: int = 3
const LENGTH_K: float = 0.86
const FALL: String = "_between_fall.png"
## The middle of his back in that row, by column (cell px from the feet), and the ring's size there.
const MARK: PackedVector2Array = [
	Vector2(33, 102), Vector2(108, 75), Vector2(140, 7), Vector2(124, -45), Vector2(110, -72)
]
const MARK_K: float = 0.7
const BASE: StringName = &"loose_lie_base"
const DONE: StringName = &"loose_lie_done"
const SHOCKED: StringName = &"loose_lie_shocked"

## -1 = not read yet; tests set 0 or 1 (set_on).
static var _on: int = -1


static func on() -> bool:
	if _on < 0:
		_on = 1 if LaunchArgs.on(FLAG) else 0
	return _on == 1


static func set_on(value: int) -> void:
	_on = value


## The row an ordinary fall draws for `row` (its stiff last one never shows).
static func row(at: int, rows: int) -> int:
	return CHEST_DOWN if on() and rows == StreetFallBetween.FRAMES and at > CHEST_DOWN else at


## The size of an ordinary fall's `at` row, `k` with the switch off.
static func size(file: String, at: int, k: float) -> float:
	return LENGTH_K if on() and at >= CHEST_DOWN and file.ends_with(FALL) else k


## The sheet a kill's `path` ("<art>/<file>") is drawn from: the man's own.
static func own_fall(path: String) -> String:
	return path.replace(OTHER_MAN, HIS_OWN) if on() else path


## True once `cells` lies in a drawing of another death: its own steps are over.
static func done(cells: Sprite2D) -> bool:
	return cells.has_meta(DONE)


## Gives `cells` their own sheet back (a finale steps and places them anew each tick).
static func undo(cells: Sprite2D) -> void:
	if not done(cells):
		return
	var own: Texture2D = cells.get_meta(DONE)
	var at: Vector3 = cells.get_meta(BASE)
	cells.remove_meta(DONE)
	cells.remove_meta(BASE)
	cells.frame = 0
	cells.texture = own
	cells.vframes = int(at.z)
	cells.offset = Vector2(at.x, at.y)


## A kill's own `cells` on the row they show now: the stiff last row becomes the loose one.
static func lay(cells: Sprite2D) -> void:
	if not on() or done(cells) or cells.texture == null:
		return
	var file: String = cells.texture.resource_path.get_file()
	if file.ends_with(FALL):
		_fall(cells)
	elif cells.frame_coords.y == cells.vframes - 1 and CURLED.has(file):
		_curl(cells, CURLED[file])


## An ordinary fall stepped as a kill's own cells (KillDeathCells): row and size.
static func _fall(cells: Sprite2D) -> void:
	if not cells.has_meta(BASE):
		cells.set_meta(BASE, cells.scale)
	var base: Vector2 = cells.get_meta(BASE)
	var at: int = cells.frame_coords.y
	cells.frame_coords.y = row(at, cells.vframes)
	cells.scale = base * (LENGTH_K if at >= CHEST_DOWN else 1.0)


static func _curl(cells: Sprite2D, file: String) -> void:
	var stiff: String = cells.texture.resource_path
	var at: Vector4i = LooseLieTable.entry(stiff, cells.frame_coords.x)
	var tex: Texture2D = StreetStrips.get_tex(stiff.get_base_dir().path_join(file))
	if tex == null or at.x < 0:
		return
	cells.set_meta(DONE, cells.texture)
	cells.set_meta(BASE, Vector3(cells.offset.x, cells.offset.y, cells.vframes))
	cells.frame = 0
	cells.texture = tex
	cells.vframes = CURLED_ROWS
	cells.offset += Vector2(-at.z if cells.flip_h else at.z, at.w)
	cells.flip_h = cells.flip_h != (at.y == 1)
	cells.frame_coords = Vector2i(at.x, CURLED_ROWS - 1)


## A shocked card man's own fall, for the stiff drop (KillShockFx): under a card view the parts'
## plank is his standing card again, only pulled long. Null: the switch is off, or no fall drawn.
static func shocked(rig: CutRig, body: Node2D, dir: Vector2) -> Node2D:
	if not on() or body == null:
		return null
	var cells: Sprite2D = KillFallCells.attach(rig, body, dir)
	if cells == null:
		return null
	body.remove_child(cells)
	cells.position += body.position
	cells.material = null  # the white outline is for the living
	cells.visible = true
	var out: Node2D = Node2D.new()
	out.add_child(cells)
	out.set_meta(SHOCKED, cells)
	return out


## Steps a shocked man's fall under the drop's node `bend`, `k` 0 to 1 the drop. False: not ours.
static func drops(body: Node2D, bend: Node2D, k: float) -> bool:
	if bend.get_child_count() < 2 or not bend.get_child(1).has_meta(SHOCKED):
		return false
	body.rotation -= KillShockFx.DROP_TURN * sqrt(k)  # the stiff body's turn: his fall has its own
	(bend.get_child(0) as Node2D).visible = k <= 0.0
	var fall: Node2D = bend.get_child(1)
	fall.visible = k > 0.0
	var cells: Sprite2D = fall.get_meta(SHOCKED)
	KillFallCells.step(cells, k * StreetWalkerFall.FALL_AT[-1])
	return true


## The plasma kill outside a street finale (KillHoleFx.punch's `root`, the body stood at `was`):
## his own fall waits beside the holed standing card, which was tipped and pulled long before.
static func hang(root: Node2D, fall: Node2D, was: Vector2) -> Node2D:
	if fall != null:
		fall.position = -was
		fall.visible = false
		root.get_child(0).add_child(fall)
	return root


## Steps that fall under the topple's node `bend`, `k` 0 to 1, slid by `slide`; the burnt ring
## goes along on his back. False: not ours, or he still stands with the hole in him.
static func topples(body: Node2D, bend: Node2D, k: float, slide: Vector2) -> bool:
	if k <= 0.0 or bend.get_child_count() < 3 or not bend.get_child(2).has_meta(SHOCKED):
		return false
	var fall: Node2D = bend.get_child(2)
	var cells: Sprite2D = fall.get_meta(SHOCKED)
	var ring: Node2D = bend.get_child(1)
	(bend.get_child(0) as Node2D).visible = false
	fall.visible = true
	KillFallCells.step(cells, k * StreetWalkerFall.FALL_AT[-1])
	bend.transform = Transform2D(-body.rotation, slide)
	var mark: Vector2 = MARK[cells.frame_coords.x] * k
	mark.x *= -1.0 if cells.flip_h else 1.0
	ring.position = fall.position + cells.position + mark * cells.scale
	ring.scale = Vector2.ONE * MARK_K
	ring.visible = cells.texture.resource_path.ends_with(FALL)
	return true


## The width of the pale line round a fluid's drops: oil lies black without it.
static func rim(width: float) -> float:
	return 0.0 if on() else width
