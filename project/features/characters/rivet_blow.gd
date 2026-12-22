class_name RivetBlow
extends RefCounted
## n43 claw (`--claw-n43`): which drawing a bare-claw swing plays. The jab keeps the strike grid.
## The backhand coils the claw across his chest, connects side-on with the back of the shut claw
## (the picture hit-stop holds) and ends flung wide; the slam goes up over the dome and down into
## the ground. The chain's hit names it (bosses). The street's one rake alternates jab and
## backhand, picture only: reach, ticks and the cut are the sim's. A swing inside an opening he
## earned with a parry is the slam.

enum Kind { JAB, BACKHAND, SLAM }
enum Row { COIL, WIDE, RAISE, DOWN, HIT }

const FILE: String = "rivet_blows.png"
const META: StringName = &"rivet_blow"
const HIT_TICKS: float = 3.5  # as long as the jab's own contact cell

static var _on: int = -1

var kind: Kind = Kind.JAB
var _last_t: float = INF
var _turn: bool = false


static func on() -> bool:
	if _on < 0:
		_on = 1 if LaunchArgs.on("--claw-n43") else 0
	return _on == 1


## Which blow plays on `rig` now (JAB with the lane off or between swings).
static func of(rig: CutRig) -> Kind:
	if not on() or not rig.has_meta(META):
		return Kind.JAB
	var b: RivetBlow = rig.get_meta(META)
	return b.kind


## Once per pose while a claw strike plays: a swing that starts over chooses its drawing.
static func watch(rig: CutRig) -> void:
	if not on():
		return
	if not rig.has_meta(META):
		rig.set_meta(META, RivetBlow.new())
	var b: RivetBlow = rig.get_meta(META)
	var t: float = rig.clips.strike_t
	if t < b._last_t:
		b._choose(rig)
	b._last_t = t


func _choose(rig: CutRig) -> void:
	var feel: RivetBeats = RivetBeatsDraw.of(rig)
	if rig.strike_arm == 2 and rig.clips.strike_ph.x < SimClock.TICK_DT * 2.5:
		kind = Kind.JAB  # the shock's thrust: both claws, not a slam
	elif rig.strike_arm > 0:
		kind = Kind.SLAM if rig.strike_arm == 2 else Kind.BACKHAND
		_turn = false
	elif feel != null and feel.open_left > 0:
		kind = Kind.SLAM
	else:  # the street's rake takes turns; a chain (MeleeHit.duel) always opens on the jab
		kind = Kind.BACKHAND if _turn and not MeleeHit.duel else Kind.JAB
		_turn = kind == Kind.JAB


## The blows sheet when this swing's tick needs it, else `grid` (the strike grid).
static func path_or(rig: CutRig, art: String, grid: String) -> String:
	if row(rig) < 0:
		return grid
	var path: String = RivetStrips.DIR + art + "/" + FILE
	return path if RivetStrips.has_file(path) else grid


## The blows sheet's row for the swing's progress; -1 = the strike grid's own cell.
static func row(rig: CutRig) -> int:
	if of(rig) == Kind.JAB or rig.clips.strike_t < 0.0:
		return -1
	var ph: Vector3 = rig.clips.strike_ph
	var t: float = rig.clips.strike_t
	var up: bool = t < ph.x
	if of(rig) == Kind.SLAM:
		return Row.RAISE if up else Row.DOWN
	if up:
		return Row.COIL
	return Row.HIT if t < ph.x + SimClock.TICK_DT * HIT_TICKS else Row.WIDE


static func placed(rig: CutRig, card: Sprite2D, s: float) -> bool:
	if not RivetClawSheet.shows(card, FILE):
		return false
	RivetClawSheet.pose(rig, card, s, maxi(row(rig), 0), RivetFrames.oct_of(rig))
	return true


static func falls(rig: CutRig) -> bool:
	return RivetClawSheet.shows(rig.head_card, FILE) and of(rig) == Kind.SLAM


## -1 when the drawn arm crosses the other way than the sim's one-way rake (the swoosh follows).
static func swoosh(rig: CutRig) -> float:
	return -1.0 if of(rig) == Kind.BACKHAND and rig.strike_arm == 0 else 1.0
