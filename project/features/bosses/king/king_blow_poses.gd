class_name KingBlowPoses
extends RefCounted
## n39 bossart (render only, `--boss-poses`): each of the King's blows on foot has its OWN body.
## n38 gave him one wind-up, one strike and one recovery for every blow, so with the floor zones
## off a slam, a sweep, a crush and a charge all began with the same coil (the pose meter: their
## wind-ups shared 99 % of their outline). The blows sheet (art/p55/king_bust_blows.png,
## generated: gtai-art/n39-bossart, provenance 2026-12.jsonl) is the same five facings, one row
## per pose:
##   the slam: both arms straight up, a tall goalpost; then bent double, the arms in the floor;
##   the sweep: twisted, both arms out to one side; then a spinning top, the cape a disc;
##   the charge: head down like a bull, the arms tucked back;
##   the crush: both arms spread wide, a T;
##   the decree: the megaphone swung to his face, the chest blown up; then pitched into the bellow;
##   the coin toss: one arm wound up high.
##   the jab (round 2): a boxer's cocked elbow on the side that throws, jab_a the megaphone's
##   side (press_jab_b, his right plate), jab_b the other (press_jab), so the two hands differ;
##   hurt (round 2): thrown back off a perfect parry, the crown jumped off his head (recoil), and
##   folded double round the counter-strike, the crown flying (struck). KingPoseCard shears them.
##   And guard: covered up behind crossed arms when a hit glances off his brace between blows.
##   Strikes (round 2): the crush claps both arms together ahead of him (a narrow wedge after
##   the T), the charge is a comet (the crown leading, the cape a long tail), the coin toss is
##   the javelin's release (the diagonal tipped the other way).
## A blow with no row here, or a pitch with no sheet, shows the n38 pose as before.

const DIR: String = "res://features/bosses/king/art/p%d/king_bust_blows.png"
## Round 2's rows are a second sheet (one of 13 rows is over the 4096 px texture cap, AST-05):
## the rows of ROWS from SHEET_ROWS on, same cells and anchor.
const DIR_B: String = "res://features/bosses/king/art/p%d/king_bust_blows_b.png"
const SHEET_ROWS: int = 9
const COLS: int = 5
## The hem's bottom centre in a cell (px; the art round's anchor), and the rows' scale over the
## n38 pose rows (cut to the same crown width: 1.0).
const ANCHOR: Vector2 = Vector2(180.0, 400.0)
const K: float = 1.0
## Which family a blow belongs to.
const STYLE: Dictionary[StringName, StringName] = {
	&"duel_slam": &"slam",
	&"press_slam": &"slam",
	&"frenzy_slam": &"slam",
	&"turn_sweep": &"sweep",
	&"royal_charge": &"ram",
	&"charge": &"ram",
	&"press_crush": &"crush",
	&"decree_blast": &"decree",
	&"decree": &"decree",
	&"coin_toss": &"toss",
	&"coin_fan": &"toss",
	&"press_jab": &"jab_b",
	&"press_jab_b": &"jab_a",
}
## On the throne the car's rows show on him too: he throws an arm up for the cannon (a volley or
## a shot), ducks behind his crown before the ram, braces wide for the shunt, coils with the spin
## and bellows his gang into their blow (off the running boards, or the leap).
const RIDE_STYLE: Dictionary[StringName, StringName] = {
	&"coin_volley": &"toss",
	&"coin_shot": &"toss",
	&"coin_shot_b": &"toss",
	&"hunt_ram": &"ram",
	&"bumper_shunt": &"crush",
	&"car_spin": &"sweep",
	&"board_swat": &"decree",
	&"gang_leap": &"decree",
}
## Round 2: the wide volley is not a single shot. Its tell is his biggest gesture, both arms
## straight up (the slam's row), where a shot raises one; its family (the car's lean) stays.
## Round 4: the gang's leap shared King's bellow with the swat and most of its outline with a
## single shot (0.20); he now hurls himself at Rivet over the bonnet as he sends them, the
## charge's comet (the crown leading, the cape streaming back).
const RIDE_ROW: Dictionary[StringName, String] = {
	&"coin_volley": "slam/windup",
	&"gang_leap": "ram/strike",
}
## On the throne he RISES into his gesture: the row is drawn this much bigger from the hem up
## (the car is most of his outline there, so the gesture has to be seen over it).
const RIDE_GROW: float = 1.18
## A blow that strikes in another family's row: the shrug (his break-out shove after a stream of
## hits) coils as in n38 and then throws both arms wide, the crush's T.
const STRIKES_AS: Dictionary[StringName, String] = {&"royal_shrug": "crush/windup"}
## The sheet's rows, top to bottom: (family, pose).
const ROWS: Array[String] = [
	"slam/windup",
	"slam/strike",
	"sweep/windup",
	"sweep/strike",
	"ram/windup",
	"crush/windup",
	"decree/windup",
	"decree/strike",
	"toss/windup",
	"hurt/recoil",
	"hurt/struck",
	"jab_a/windup",
	"jab_b/windup",
	"hurt/guard",
	"crush/strike",
	"ram/strike",
	"toss/strike",
]
## The slam's strike (bent double, the plates in the floor) is held this share of its recovery:
## stuck in the ground IS the opening. Other blows follow through KingPoseCard.FOLLOW_TICKS.
const SLAM_STUCK_K: float = 0.6
const NO_HURT: int = -2


## The row of the blows sheet the fight shows now, or -1: the n38 pose (or no pose at all).
static func row_of(f: BossFight, riding: bool) -> int:
	if f == null or not BossPoseFlag.on():
		return -1
	var hurt: int = _hurt(f)
	if hurt != NO_HURT or f.attack == null:
		return maxi(hurt, -1)
	var km: KingMoves = f.moves as KingMoves
	var reeling: bool = km != null and km.wits != null and km.wits.stagger.reeling()
	if f.state == BossFight.State.DOWN or reeling or BossHurt.parried(f, null):
		return -1  # the reel wins
	var striking: bool = f.state == BossFight.State.ACTIVE
	if not riding and STRIKES_AS.has(f.attack.id):
		striking = striking or f.state == BossFight.State.RECOVER and f.t <= _follow(f, &"")
		return ROWS.find(STRIKES_AS[f.attack.id]) if striking else -1
	var style: StringName = (RIDE_STYLE if riding else STYLE).get(f.attack.id, &"")
	if style == &"" or riding and not KingFooting.armed(f):
		return -1
	if f.state == BossFight.State.WINDUP:
		return ROWS.find(
			RIDE_ROW.get(f.attack.id, "%s/windup" % style) if riding else "%s/windup" % style
		)
	if not riding and f.state == BossFight.State.RECOVER:
		striking = f.t <= _follow(f, style)
	return ROWS.find("%s/strike" % style) if striking else -1


## n43 weight: the row this tell will strike in, or -1 (none of these sheets).
static func strike_row(f: BossFight, riding: bool) -> int:
	if f.attack == null or not BossPoseFlag.on():
		return -1
	var style: StringName = (RIDE_STYLE if riding else STYLE).get(f.attack.id, &"")
	return ROWS.find("%s/strike" % style) if style != &"" else -1


## n39 r2: the counter-strike folds him (hurt/struck) and a perfect parry throws him back
## (hurt/recoil); NO_HURT: neither shows, or the sheet has no such row yet (-1: the n38 reel).
static func _hurt(f: BossFight) -> int:
	if BossHurt.counter_age(f) >= 0:
		return ROWS.find("hurt/struck")
	if BossHurt.perfect_age(f) >= 0:
		return ROWS.find("hurt/recoil")
	return ROWS.find("hurt/guard") if BossHurt.guarding(f) else NO_HURT


## The scale of row `row` over the n38 poses': he rises on the throne, stands as drawn on foot.
static func grow_of(row: int, riding: bool) -> float:
	return K * (RIDE_GROW if riding and row >= 0 else 1.0)


static func _follow(f: BossFight, style: StringName) -> int:
	if style == &"slam":
		return roundi(float(f.attack.recovery) * SLAM_STUCK_K)
	return KingPoseCard.FOLLOW_TICKS


## The sheet that holds row `row` for a pitch (null: none), and the row's line in it.
static func sheet(pitch: int, row: int = 0) -> Texture2D:
	return KingPoseCard.sheet(pitch, DIR if row < SHEET_ROWS else DIR_B)


static func line_of(row: int) -> int:
	return row if row < SHEET_ROWS else row - SHEET_ROWS


## How many rows the sheet that holds `row` has.
static func lines_of(row: int) -> int:
	return SHEET_ROWS if row < SHEET_ROWS else ROWS.size() - SHEET_ROWS
