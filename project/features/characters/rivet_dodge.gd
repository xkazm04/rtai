class_name RivetDodge
extends RefCounted
## n44 roll: a drawn dodge, one strip of poses a facing, on the dodge's own clock. RigInput calls
## begin() on the roll clip's first tick; from then on the first move of rivet_dodge.json whose
## flag is on and whose strip exists for the view's art is drawn, pose by pose (hold_ticks), its
## ground contact on his simulated spot. The last poses may play over the roll's recovery; anything
## he does there (a strike, a shot, the guard, a hit that kills) ends them. Without a move the old
## roll cell draws.
## Render only. To add a move: a row in the table and its strips, nothing here.

const TABLE: String = "res://data/tables/rivet_dodge.json"
const SCHEMA: String = "gtai.rivet-dodge/1"
const META: StringName = &"rivet_dodge"

static var _moves: Array[RivetDodgeMove] = []

var move: RivetDodgeMove
## The way he goes (ground, unit) and the octant of the drawing (RivetStride's: 0 screen right).
var along: Vector2
var octant: int
var _from_s: float


## His dodge begins, along ground direction `dir`: `rig` draws it from its next pose on.
static func begin(rig: CutRig, dir: Vector2) -> void:
	rig.remove_meta(META)
	var m: RivetDodgeMove = drawn(ViewMode.shared().art)
	if m == null:
		return
	var d: RivetDodge = RivetDodge.new()
	d.move = m
	d.along = dir.normalized()
	d.octant = posmod(roundi(d.along.angle() / (PI * 0.25)), 8)
	d._from_s = rig.t_alive
	rig.set_meta(META, d)


## The dodge the launch flags ask for under `art`, null = the old roll cell.
static func drawn(art: String) -> RivetDodgeMove:
	for m: RivetDodgeMove in moves():
		if LaunchArgs.on(m.flag) and RivetStrips.has_file(m.path(art)):
			return m
	return null


## The dodge `rig` draws now, null outside one.
static func of(rig: CutRig) -> RivetDodge:
	if not rig.has_meta(META):
		return null
	var d: RivetDodge = rig.get_meta(META)
	return d


## Ticks since the press (0 on its first drawn pose), -1 outside a drawn dodge.
static func age(rig: CutRig) -> int:
	var d: RivetDodge = of(rig)
	return d.tick(rig) if d != null else -1


func tick(rig: CutRig) -> int:
	return maxi(roundi((rig.t_alive - _from_s) / SimClock.TICK_DT) - 1, 0)


## The dodge's strip under `art` while it plays, else `path`.
static func path_or(rig: CutRig, art: String, path: String) -> String:
	var d: RivetDodge = of(rig)
	if d == null or path.is_empty():
		return path
	if d._over(rig):
		rig.remove_meta(META)
		return path
	var strip: String = d.move.path(art)
	return strip if RivetStrips.has_file(strip) else path


## The move ran out, or he does something else: the roll itself yields only to death and a vault.
func _over(rig: CutRig) -> bool:
	var dying: bool = rig.react != null and rig.react.dying
	if rig.dead or dying or rig.has_meta(MoveCells.ACTIVE) or tick(rig) >= move.ticks:
		return true
	if rig.clips.rolling():
		return false
	var pose: Sprite2D = rig.head_card.get_node_or_null(RivetHalves.POSE) as Sprite2D
	var shot: bool = rig.get_meta(RivetFrames.FIRE, false) == true
	var swing: bool = rig.clips.strike_t >= 0.0 or rig.clips.active() == RigClips.Clip.PUNCH
	return shot or swing or (pose != null and pose.visible)


## True when `card` shows the running dodge's strip.
static func shows(rig: CutRig) -> bool:
	var d: RivetDodge = of(rig)
	var card: Sprite2D = rig.head_card
	return d != null and card != null and d.move.owns(str(card.get_meta(RivetFrames.ON, "")))


## Poses `card` on the dodge's strip when it shows it; `s` = screen px per figure px, `h_px` his
## standing height.
static func placed(rig: CutRig, card: Sprite2D, s: float, h_px: float) -> bool:
	if not shows(rig):
		return false
	var d: RivetDodge = of(rig)
	var art: String = ViewMode.shared().art
	var at: float = d.tick(rig)
	d.move.pose(card, d.octant, d.move.col(d.tick(rig)), s * d.move.size_of(art))
	var up: Vector2 = ViewMode.shared().lift_px(d.move.lift_m(at))
	card.global_position = rig.global_position + up
	card.global_position += d.along * d.move.along_m(at) * SimConst.PX_PER_M
	rig.set_meta(RigCastShadows.CAST_LIFT, -up.y)
	rig.set_meta(RigCastShadows.CAST_HIP, h_px * d.move.shadow_k(at) / RigCastShadows.BODY_IN_HIPS)
	@warning_ignore("return_value_discarded")
	RivetWalk.phase_of(rig, art, s)  # his stride goes on from here, not from the press
	RivetSlideSettle.apply(rig, d, card)  # n44 slide: a held pose lives
	return true


static func moves() -> Array[RivetDodgeMove]:
	if _moves.is_empty():
		var t: DataTable = DataTable.open(TABLE, SCHEMA)
		for row: Dictionary in t.array(t.raw, "moves"):
			_moves.append(RivetDodgeMove.read(t, row))
	return _moves
