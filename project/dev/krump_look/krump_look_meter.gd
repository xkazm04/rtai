class_name KrumpLookMeter
extends RefCounted
## n45 boss-krump (dev): what a player would call broken in Krump's drawing, counted each sim tick
## from what his body view is about to draw. Reads only.

const REACH_M: float = 5.0
const STILL_MPS: float = 0.5
const JUMP_M: float = 0.4  # the drawn feet against the sim's body, in one tick
const BACK_TICKS: int = 15  # a facing that is left and taken again this soon is flicker
const FLASH_TICKS: int = 3  # a drawing shown this briefly, between two of the same
const OFF_ARM_M: float = 0.6  # the medal's middle this far from both arms: nobody holds it
const IN_BOX_M: float = 0.3

var view: KrumpBodyView
var stage: ArenaStage
var counts: Dictionary[String, float] = {}
var _tick: int = 0
var _pos: Vector2 = Vector2.INF
var _shift: Vector2 = Vector2.ZERO
var _disc: float = 0.0
var _face: Array[int] = []  # [this column and side, since, the one before]
var _look: Array[int] = []
var _idle: int = 0
var _notes: Array[String] = []


func _init(p_view: KrumpBodyView, p_stage: ArenaStage) -> void:
	view = p_view
	stage = p_stage


func telemetry() -> Dictionary:
	return {"counts": counts, "notes": _notes.slice(0, 60)}


func see() -> void:
	_tick += 1
	var f: BossFight = view.fight
	var m: KrumpMoves = view.moves()
	if f.state in [BossFight.State.TRANSITION, BossFight.State.DEFEATED]:
		_pos = Vector2.INF
		return
	var part: String = "man" if m.ejected else "suit"
	_add(part + "_ticks")
	var step: float = f.body.pos.distance_to(_pos) if _pos != Vector2.INF else 0.0
	_pos = f.body.pos
	_place(part)
	_facing(part)
	_drawing(part, step)
	_waits(part, step)
	_boxes(part)
	if not m.ejected:
		_medal(m)


func _place(part: String) -> void:
	var feet: Vector2 = KrumpDraw.px(view.fight.body.pos)
	var shift: Vector2 = (view._body.transform * feet - feet) / KrumpDraw.PX
	if shift.distance_to(_shift) > JUMP_M:
		_add(part + "_jumps")
		_note("%s jump %.2f" % [part, shift.distance_to(_shift)])
	_shift = shift


func _facing(part: String) -> void:
	var to: Vector2 = view._look.facing
	var now: int = KrumpBodyView.column(to) * 2 + int(to.x < 0.0)
	if _flips(_face, now, BACK_TICKS):
		_add(part + "_facing_flickers")
	_add(part + "_facing_changes", float(_face[1] == _tick))


## `was` = [now, since, before]: takes `now`; true when it returns to `before` within `soon`.
func _flips(was: Array[int], now: int, soon: int) -> bool:
	if was.is_empty():
		was.append_array([now, _tick, -1])
		return false
	if was[0] == now:
		return false
	var back: bool = was[2] == now and _tick - was[1] <= soon
	was.assign([now, _tick, was[0]])
	return back


func _drawing(part: String, step: float) -> void:
	var f: BossFight = view.fight
	var m: KrumpMoves = view.moves()
	var walks: bool = false
	var look: int = 0
	if m.ejected:
		var moving: bool = m.gait.pose != KrumpGait.Pose.STAND
		var row: int = KrumpGeneral.row(f, m.fence, f.brain.seen.dist, moving)
		if view._look.going and row == KrumpGeneral.Row.GUARD:
			row = KrumpGeneral.NO_ROW
		row = KrumpGeneral.hurt_row(f, view.stance, row)
		walks = row == KrumpGeneral.NO_ROW
		look = 100 + row
	else:
		var cell: Vector2i = KrumpSuitSheet.cell(
			f, m.gait.frame(), BossHurt.parried(f, view.stance), view._look.going
		)
		walks = cell.x == KrumpSuitSheet.Sheet.WALK
		look = 0 if walks else cell.x * 10 + cell.y
	if _flips(_look, look, FLASH_TICKS):
		_add(part + "_flashes")
		_note("%s flash %d" % [part, _look[2]])
	var grounded: bool = m.gait.pose == KrumpGait.Pose.STEP
	if grounded and not walks and step > 0.01 and f.state != BossFight.State.ACTIVE:
		_add(part + "_slide_ticks")
		_add(part + "_slide_m", step)
		_add("%s_slide_m %s %d" % [part, BossFight.State.keys()[f.state], look], step)


func _waits(part: String, step: float) -> void:
	var f: BossFight = view.fight
	var near: bool = f.brain.seen.dist < REACH_M and stage.arena.rivet.alive()
	var still: bool = step < STILL_MPS * SimClock.TICK_DT
	_idle = _idle + 1 if f.state == BossFight.State.IDLE and near and still else 0
	_add(part + "_near", float(near))
	_add(part + "_idle", float(_idle > 0))
	if _idle == 60:
		_add(part + "_idle_1s")


func _boxes(part: String) -> void:
	var b: Fighter = view.fight.body
	for box: Rect2 in stage.walls.boxes if stage.walls != null else []:
		if view.moves().solids().has(box):
			continue
		var gap: float = b.pos.distance_to(b.pos.clamp(box.position, box.end))
		if b.radius_m - gap > IN_BOX_M:
			_add(part + "_in_box")
			return


func _medal(_m: KrumpMoves) -> void:
	var f: BossFight = view.fight
	var cell: Vector2i = KrumpSuitSheet.cell(
		f, _m.gait.frame(), BossHurt.parried(f, view.stance), view._look.going
	)
	var b: Fighter = f.body
	var to: Vector2 = view._look.facing
	var up: bool = KrumpShield.up(f, false)
	view._arm.hold(b, to, f.now(), up, false)
	var strap: Vector2 = KrumpMedalArm.strap(view._suit, b.pos, to, cell)
	var disc: Vector3 = view._arm.disc(b, up, strap)
	var at: Vector2 = Vector2(disc.x, disc.y)
	var off: float = INF
	for side: int in 2:  # the nearer arm, from the shoulder to the fist
		var top: Vector2 = view._suit.mark(b.pos, to, cell, KrumpMedalArm.SHOULDER - side)
		var end: Vector2 = view._suit.mark(b.pos, to, cell, KrumpMedalArm.FIST - side)
		off = minf(off, at.distance_to(Geometry2D.get_closest_point_to_segment(at, top, end)))
	off /= KrumpDraw.PX
	_add("medal_off_m", off)
	_add("medal_off_arm", float(off > OFF_ARM_M))
	if absf(disc.z - _disc) > 0.15 * maxf(disc.z, _disc) and _disc > 0.0:
		_add("medal_pops")
	_disc = disc.z


func _add(key: String, n: float = 1.0) -> void:
	if n != 0.0:
		var was: float = counts.get(key, 0.0)
		counts[key] = snappedf(was + n, 0.001)


func _note(text: String) -> void:
	var f: BossFight = view.fight
	var id: String = String(f.attack.id) if f.attack != null else "-"
	var at: String = BossFight.State.keys()[f.state]
	_notes.append_array(["%d %s: %s %s t%d" % [_tick, text, at, id, f.t]])
