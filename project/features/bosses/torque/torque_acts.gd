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
## Round 4, the reel (gtai-art/n39-bossart-r4-torque), keyed on the duel's state, not a length:
## - REEL_A / REEL_B: while a perfect answer still holds him open (BossHurt.opened_age), after
##   the recoil's first beat or the counter's fold, he staggers: back on one leg windmilling, then
##   sagging knock-kneed with his guns dangling, a beat each. A longer reel shows as long as it is;
## - STUMBLE: a plain timed parry knocks him a half step back with his guard thrown open.
## The hurt cells never stand over a tell or a live blow: those are the fight's information.
## No sheet, the thug's placeholder sheets, or the flag off: the n38 cells as before.

enum Act { NONE = -1, RECOIL, SPIN_KICK, DIVE_KICK, STRUCK, SPIN_WIND, REEL_A, REEL_B, STUMBLE }

const SHEET: String = "res://features/bosses/torque/art/p70/torque_acts.png"
const ROWS: int = 8
## The recoil's beat after a perfect parry, and the counter's fold, before the reel (ticks).
const RECOIL_TICKS: int = 12
const STRUCK_TICKS: int = 24
## Each beat of the reel (ticks): back on one leg, then sagging.
const REEL_BEAT: int = 9

static var _tex: Texture2D = null
static var _asked: bool = false


## The pose the fight shows now (NONE: the attack sheet's own cell).
static func act_of(f: BossFight, moves: TorqueMoves) -> Act:
	if f == null or not BossPoseFlag.on():
		return Act.NONE
	var hurt: Act = hurt_act(f)
	if hurt != Act.NONE:
		return hurt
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


## What the duel's answer does to him now: the counter's fold, the recoil, the reel while a
## perfect answer holds him open, the stumble of a plain parry; NONE through a tell or a blow.
static func hurt_act(f: BossFight) -> Act:
	if f.state == BossFight.State.WINDUP or f.state == BossFight.State.ACTIVE:
		return Act.NONE
	var struck: int = BossHurt.counter_age(f)
	if struck >= 0 and struck < STRUCK_TICKS:
		return Act.STRUCK
	var perfect: int = BossHurt.perfect_age(f)
	if perfect >= 0 and perfect < RECOIL_TICKS:
		return Act.RECOIL
	if f.state == BossFight.State.DOWN:
		return Act.STRUCK if struck >= 0 else (Act.RECOIL if perfect >= 0 else Act.NONE)
	var open: int = BossHurt.opened_age(f)
	if struck >= 0 or open >= 0 or perfect >= 0:
		var age: int = struck - STRUCK_TICKS if struck >= 0 else maxi(open, perfect) - RECOIL_TICKS
		return Act.REEL_A if (maxi(age, 0) / REEL_BEAT) % 2 == 0 else Act.REEL_B
	return Act.STUMBLE if BossHurt.turned_age(f) >= 0 else Act.NONE


## The attack sheet's row the duel puts him in, else `row`: the chest open (the low cell) for
## the 0.6 s after a turned blow and through the counter-strike (the act cells then take its
## place); the tuck when a hit has just glanced off his brace (his guard comes up).
static func hurt_row(f: BossFight, row: int) -> int:
	if f.state == BossFight.State.WINDUP or f.state == BossFight.State.ACTIVE:
		return row  # round 4: his tell is never hidden under a hurt cell
	if BossHurt.parried(f, null) or BossHurt.counter_age(f) >= 0 or BossHurt.opened_age(f) >= 0:
		return TorquePose.LOW
	return TorqueCard.TUCK if BossHurt.guarding(f) else row


## n45: every sheet he is drawn from at the pitches `arts`, for SheetsAhead. Beaten he topples in
## his own drawing, so the fall sheet is not among them.
static func sheets(arts: PackedStringArray) -> PackedStringArray:
	var out: Dictionary[String, bool] = {}
	for art: String in arts:
		var base: CastCards.Sheets = CastCards.shipped().lookup(TorqueCard.ID, art)
		if base != null:
			var own: CastCards.Sheets = TorqueWardrobe.dressed(base)
			for path: String in [own.attack, own.walk, own.hit]:
				out[path] = true
	if BossPoseFlag.on() and not out.is_empty():
		out[SHEET] = true
	if TorqueLowFists.on() and not out.is_empty():
		out[TorqueTells.SHEET] = true
	return PackedStringArray(out.keys())


static func sheet() -> Texture2D:
	if not _asked:
		_asked = true
		_tex = load(SHEET) as Texture2D if ResourceLoader.exists(SHEET) else null
	return _tex


## After the card has drawn its pose: when it shows a cell of `attack` (his own attack sheet's
## path) and the fight is in an act, the act's cell of the same facing takes its place. The
## card configures itself afresh for its next pose (CastFarCard.draw_pose).
static func dress(card: Sprite2D, attack: String, act: Act) -> void:
	if act != Act.NONE:
		lay(card, attack, sheet(), ROWS, int(act))


## Row `row` of `tex` (`rows` of them, the attack sheet's columns, taller cells) on that cell.
static func lay(card: Sprite2D, attack: String, tex: Texture2D, rows: int, row: int) -> void:
	if tex == null or card.texture == null:
		return
	if card.texture.resource_path != attack or card.texture.get_width() != tex.get_width():
		return
	var col: int = card.frame_coords.x
	var taller: float = (
		float(tex.get_height()) / rows - float(card.texture.get_height()) / card.vframes
	)
	card.texture = tex
	card.vframes = rows
	card.frame_coords = Vector2i(col, row)
	card.offset.y -= taller  # the headroom is over his head: the feet stay on the foot point
