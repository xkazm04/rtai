class_name TorqueActs
extends RefCounted
## n39 bossart round 2 (render only, --boss-poses): four poses Torque's attack sheet never had,
## on a sheet of its own (art/p70/torque_acts.png, generated from his own attack cells:
## gtai-art/n39-bossart-torque): the attack sheet's five facing columns, a row per pose, cells as
## wide as its own and HEADROOM taller (the dive and the recoil are tall), the feet where an
## attack cell has them. So a cell of it is drawn in place of an attack cell on the same foot
## point:
## - RECOIL: a perfect parry throws him back on his heels, both gun arms flung up and wide;
## - SPIN_KICK: the spin's live frames, one long straight shin out (the n38 x-tells brief: his
##   kicks were drawn with the forearms only);
## - DIVE_KICK: the wall-kick coming down, both arms over his head, one hoof pointed at the floor;
## - STRUCK: the counter-strike folds him double, the pack the highest point;
## - SPIN_WIND: the spin before the plant (the brief's third row): a crane stance on one loaded
##   leg, the other knee lifted high and out, both elbows tucked over the pack. The n38 code
##   still turns him to show the pack; this is the body it turns.
## No sheet, the thug's placeholder sheets, or the flag off: the n38 cells as before.

enum Act { NONE = -1, RECOIL, SPIN_KICK, DIVE_KICK, STRUCK, SPIN_WIND }

const SHEET: String = "res://features/bosses/torque/art/p70/torque_acts.png"
const ROWS: int = 5

static var _tex: Texture2D = null
static var _asked: bool = false


## The pose the fight shows now (NONE: the attack sheet's own cell).
static func act_of(f: BossFight, moves: TorqueMoves) -> Act:
	if f == null or not BossPoseFlag.on():
		return Act.NONE
	if BossHurt.counter_age(f) >= 0:
		return Act.STRUCK
	if BossHurt.perfect_age(f) >= 0:
		return Act.RECOIL
	if f.attack == null or moves == null:
		return Act.NONE
	if f.attack.id == TorqueMoves.SPIN and f.state == BossFight.State.ACTIVE:
		return Act.SPIN_KICK
	if f.attack.id == TorqueMoves.SPIN and f.state == BossFight.State.WINDUP:
		return Act.SPIN_WIND
	if f.attack.id == TorqueMoves.WALL_KICK:
		var falling: bool = f.state == BossFight.State.WINDUP and moves.kick_leaping(f)
		return Act.DIVE_KICK if falling or f.state == BossFight.State.ACTIVE else Act.NONE
	return Act.NONE


## The attack sheet's row the duel puts him in, else `row`: the chest open (the low cell) for
## the 0.6 s after a turned blow and through the counter-strike (the act cells then take its
## place); the tuck when a hit has just glanced off his brace (his guard comes up).
static func hurt_row(f: BossFight, row: int) -> int:
	if BossHurt.parried(f, null) or BossHurt.counter_age(f) >= 0:
		return TorquePose.LOW
	return TorqueCard.TUCK if BossHurt.guarding(f) else row


static func sheet() -> Texture2D:
	if not _asked:
		_asked = true
		_tex = load(SHEET) as Texture2D if ResourceLoader.exists(SHEET) else null
	return _tex


## After the card has drawn its pose: when it shows a cell of `attack` (his own attack sheet's
## path) and the fight is in an act, the act's cell of the same facing takes its place. The
## card configures itself afresh for its next pose (CastFarCard.draw_pose).
static func dress(card: Sprite2D, attack: String, act: Act) -> void:
	var tex: Texture2D = sheet()
	if act == Act.NONE or tex == null or card.texture == null:
		return
	if card.texture.resource_path != attack or card.texture.get_width() != tex.get_width():
		return
	var col: int = card.frame_coords.x
	var taller: float = (
		float(tex.get_height()) / ROWS - float(card.texture.get_height()) / card.vframes
	)
	card.texture = tex
	card.vframes = ROWS
	card.frame_coords = Vector2i(col, int(act))
	card.offset.y -= taller  # the headroom is over his head: the feet stay on the foot point
