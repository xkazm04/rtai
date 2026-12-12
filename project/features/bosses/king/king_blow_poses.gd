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
## The jab keeps the n38 coil (one plate draws back beside the shoulder: it is that pose). A blow
## with no row here, or a pitch with no sheet, shows the n38 pose as before.

const DIR: String = "res://features/bosses/king/art/p%d/king_bust_blows.png"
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
}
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
]
## The slam's strike (bent double, the plates in the floor) is held this share of its recovery:
## stuck in the ground IS the opening. Other blows follow through KingPoseCard.FOLLOW_TICKS.
const SLAM_STUCK_K: float = 0.6


## The row of the blows sheet the fight shows now, or -1: the n38 pose (or no pose at all).
static func row_of(f: BossFight, riding: bool) -> int:
	if f == null or riding or f.attack == null or not BossPoseFlag.on():
		return -1
	var km: KingMoves = f.moves as KingMoves
	if f.state == BossFight.State.DOWN or km != null and km.wits.stagger.reeling():
		return -1  # the reel wins
	var style: StringName = STYLE.get(f.attack.id, &"")
	if style == &"":
		return -1
	match f.state:
		BossFight.State.WINDUP:
			return ROWS.find("%s/windup" % style)
		BossFight.State.ACTIVE:
			return ROWS.find("%s/strike" % style)
		BossFight.State.RECOVER:
			if f.t <= _follow(f, style):
				return ROWS.find("%s/strike" % style)
	return -1


static func _follow(f: BossFight, style: StringName) -> int:
	if style == &"slam":
		return roundi(float(f.attack.recovery) * SLAM_STUCK_K)
	return KingPoseCard.FOLLOW_TICKS


static func sheet(pitch: int) -> Texture2D:
	return KingPoseCard.sheet(pitch, DIR)
