class_name RiotAttackCard
extends RefCounted
## n35 coverage V1: the riot cop keeps his whole-figure card through a baton swing. Before, every
## cop strike released the card to the cut parts (StreetCopWalk.strip_of), so the wind-up read as
## the figure turning into a flat cut-out with no baton. Rows follow the cast attack sheets:
## 0 cocking, 1 cocked (the second half of the wind-up), 2 the blow, 3 the recovery.
## `--riot-tell=off` is the before.
## wk 05 GA-19: one strike-card table for every cop row. The patrol cop's pistol whip and SWAT's
## rifle butt (04 AI-02) draw their own sheets in the same 5 x 4 layout while `strikes` is on
## (`--strike-cards`, off = the cut parts take the strike) and the sheet is shipped.

const SHEET: String = "cop_riot_attack.png"
const ROW_KEY: String = "cop/head_helmet"
const ROWS: int = 4
const SHEETS: Dictionary[String, String] = {
	ROW_KEY: SHEET,
	"cop/head_cap": "cop_patrol_strike.png",
	"cop/head_swat": "swat_strike.png",
}
const CELL_RATIO: float = 256.0 / 192.0  # StreetCopWalk.CELL_RATIO (a const cycle otherwise)
## The cast cards' strike sheets (CastCards.Sheets.strike), drawn while `strikes` is on.
const CAST_SHEETS: PackedStringArray = ["contractor_strike.png"]
## Card fill per sheet: the riot rows' (moved from StreetCopWalk.FILL), the strikes' as their walks.
const FILLS: Dictionary[String, float] = {
	"p70/cop_riot_attack.png": 1.11 * CELL_RATIO,
	"p55/cop_riot_attack.png": 1.08 * CELL_RATIO,
	"p70/cop_patrol_strike.png": 1.12 * CELL_RATIO,
	"p55/cop_patrol_strike.png": 1.08 * CELL_RATIO,
	"p70/swat_strike.png": 1.14 * CELL_RATIO,
	"p55/swat_strike.png": 1.07 * CELL_RATIO,
	"p70/contractor_strike.png": CELL_RATIO,
	"p55/contractor_strike.png": CELL_RATIO,
}

## Half of 04 AI-02's 18-tick wind-up (alt_telegraph_ticks).
const FAR_HALF_TICKS: int = 9

## A wind-up longer than this is a held pose, not a blow: a route caller's fist and radio by his
## mouth (n43 RouteCallerKit). It draws the strike sheet with `strikes` off, too.
const HELD_S: float = 60.0

static var on: bool = not OS.get_cmdline_user_args().has("--riot-tell=off")
static var strikes: bool = false


## The strike sheet while this cop's rig swings ("" = no swing, its flag is off, or no sheet).
static func strip(rig: CutRig, art: String, row_key: String) -> String:
	if rig.strike_arm < 0 or not SHEETS.has(row_key):
		return ""
	if rig.throw_t >= 0.0 or rig.reload_k >= 0.0:
		return ""
	var path: String = StreetWalkerCards.DIR + art + "/" + SHEETS[row_key]
	if row_key == ROW_KEY:
		return path if on else ""
	return path if (strikes or held(rig)) and ResourceLoader.exists(path) else ""


static func held(rig: CutRig) -> bool:
	return rig.clips.strike_t >= 0.0 and rig.clips.strike_ph.x >= HELD_S


static func is_sheet(path: String) -> bool:
	return path.get_file() in SHEETS.values() or path.get_file() in CAST_SHEETS


## True while a cast card's rig swings and its strike sheet `path` may draw (CastCardPose).
static func cast_strike(rig: CutRig, path: String) -> bool:
	if not strikes or path.is_empty() or rig.strike_arm < 0:
		return false
	return rig.throw_t < 0.0 and rig.reload_k < 0.0 and ResourceLoader.exists(path)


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


## A far (rigless) cast card's strike row from the fighter's own wind-up countdown: the first
## half cocking (0), the second cocked (1); -1 outside a wind-up, off, or with no strike sheet. A
## newly pooled contractor draws far for the first ticks of a close strike (the tell studio).
static func far_row(path: String, h: Fighter) -> int:
	if not strikes or path.is_empty() or h.swing_left <= 0 or not ResourceLoader.exists(path):
		return -1
	return 0 if h.swing_left > FAR_HALF_TICKS else 1


static func far_path(pose: CastCardPose, h: Fighter) -> String:
	return pose.sheets.strike if far_row(pose.sheets.strike, h) >= 0 else pose.sheets.attack


static func far_attack_row(pose: CastCardPose, h: Fighter) -> int:
	var r: int = far_row(pose.sheets.strike, h)
	return r if r >= 0 else pose.attack
