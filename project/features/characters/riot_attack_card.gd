class_name RiotAttackCard
extends RefCounted
## n35 coverage V1: the riot cop keeps his whole-figure card through a baton swing. Before, every
## cop strike released the card to the cut parts (StreetCopWalk.strip_of), so the wind-up read as
## the figure turning into a flat cut-out with no baton. Rows follow the cast attack sheets:
## 0 cocking, 1 cocked (the second half of the wind-up), 2 the blow, 3 the recovery.
## `--riot-tell=off` is the before.

const SHEET: String = "cop_riot_attack.png"
const ROW_KEY: String = "cop/head_helmet"
const ROWS: int = 4

static var on: bool = not OS.get_cmdline_user_args().has("--riot-tell=off")


## The attack sheet while this riot cop's rig swings ("" = not a riot swing, or the flag is off).
static func strip(rig: CutRig, art: String, row_key: String) -> String:
	if not on or row_key != ROW_KEY or rig.strike_arm < 0:
		return ""
	if rig.throw_t >= 0.0 or rig.reload_k >= 0.0:
		return ""
	return StreetWalkerCards.DIR + art + "/" + SHEET


static func is_sheet(path: String) -> bool:
	return path.get_file() == SHEET


## The drawing for a strike clip at `t` seconds of phases (windup, active, recovery).
static func row_at(t: float, phases: Vector3) -> int:
	if t < phases.x * 0.5:
		return 0
	if t < phases.x:
		return 1
	if t < phases.x + phases.y:
		return 2
	return 3


## The card row this rig draws now (CastCardPose.row); `fallback` for any other sheet.
static func row(rig: CutRig, card: Sprite2D, fallback: int) -> int:
	if card == null or card.texture == null or rig.clips.strike_t < 0.0:
		return fallback
	if not is_sheet(card.texture.resource_path):
		return fallback
	return row_at(rig.clips.strike_t, rig.clips.strike_ph)
