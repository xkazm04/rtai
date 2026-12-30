class_name TorqueTells
extends RefCounted
## n45 torque-walk (render only, `--torque-walk-n45`): the wind-ups that had no drawing of their
## own, on a sheet of theirs (art/p70/torque_tells.png: five facings, cells like TorqueActs'), laid
## over an attack cell on the same foot point:
## - JAB: one gun folded up beside his head, compact, where the cross is a long arm out behind him;
## - PUNCH: deep over both knees, both guns hauled back past his hip;
## - LUNGE: a sprinter in the blocks, one arm stretched back. Seen from behind that arm hides in
##   his outline: there the attack sheet's draw-back stands, pressed low.

enum Row { NONE = -1, JAB, PUNCH, LUNGE }

const SHEET: String = "res://features/bosses/torque/art/p70/torque_tells.png"
const ROWS: int = 3
const ROW_OF: Dictionary[StringName, Row] = {
	&"jab": Row.JAB, &"feint": Row.JAB, &"rivet_punch": Row.PUNCH, &"lunge": Row.LUNGE
}
## How far each tilts toward the blow (radians) and how tall it stands, over what is drawn.
const LOAD: Dictionary[StringName, Vector2] = {
	&"jab": Vector2(0.07, 1.05),
	&"rivet_punch": Vector2(-0.1, 0.92),
	&"lunge": Vector2(0.1, 0.94),
	&"wall_kick": Vector2(-0.24, 1.19),
}
const LUNGE_BEHIND: Vector2 = Vector2(0.32, 0.72)
## The sheets' column that looks away from the player.
const BEHIND: int = 4
## The mark of the arm that is drawn back (pose_marks.json), where the light catches it.
const MUZZLE: int = 4

static var _tex: Texture2D = null


## Tilt and height of a wind-up under the switch, or `was` when TorquePose's own stand.
static func load_of(f: BossFight, was: Vector2) -> Vector2:
	if f.attack.id == &"lunge" and _behind(f):
		return LUNGE_BEHIND
	return LOAD.get(f.attack.id, was)


static func row_of(f: BossFight) -> Row:
	if f.state != BossFight.State.WINDUP or (f.attack.id == &"lunge" and _behind(f)):
		return Row.NONE
	return ROW_OF.get(f.attack.id, Row.NONE)


static func _behind(f: BossFight) -> bool:
	return RigHeadCard.frame_of(f.body.facing.angle()).x == BEHIND


## The card shows the attack sheet's draw-back: his own drawing of this wind-up takes its place.
static func dress(card: Sprite2D, attack: String, f: BossFight) -> void:
	var row: Row = row_of(f)
	if row == Row.NONE or card.frame_coords.y != TorqueCard.REAR:
		return
	if _tex == null:
		_tex = load(SHEET) as Texture2D
	TorqueActs.lay(card, attack, _tex, ROWS, int(row))


## The drawn-back muzzle in the card's parent space, or INF when no cell of this sheet shows.
static func tip(card: Sprite2D) -> Vector2:
	if card == null or card.texture == null or card.texture.resource_path != SHEET:
		return Vector2.INF
	var p: Vector2 = PoseMarks.of(SHEET).points(card.frame_coords)[MUZZLE]
	if card.flip_h:
		p.x = card.get_rect().size.x - p.x
	return card.transform * (card.offset + p)
