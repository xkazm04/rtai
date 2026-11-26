class_name KerfSightLine
extends Node2D
## n31 ghost 21: through Kerf's drop wind-up, the ghost's own thin teal beam (ink under-stroke)
## from Kerf to the locked target, growing over the wind-up (KerfDropBeats.sight_k) and
## following the target, plus KerfView's white lock brackets on it from the arrival's end.
## n32 ghost 02: when the lock breaks, the brackets travel to the pick the cut will make
## (KerfLockJump) and the beam swings with them; it also stays >= MIN_LINE_M at short range.

const LINE_ALPHA: float = 0.6
const START_M: float = 0.3
const GAP_M: float = 0.15
const MIN_LINE_M: float = 0.6
const SHORT_M: float = 1.5

var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _radius: float = 0.0
var _k: float = 0.0
var _locked: bool = false
var _mark: float = 1.0
var _jump: KerfLockJump = KerfLockJump.new()


## Read the deploy this tick; nothing shows outside a Kerf drop's wind-up (or the relock's
## travel just after the cut) with a lock.
func show_for(ghost: GhostDeploy, age: int) -> void:
	var foe: Fighter = ghost.dump.kerf.target
	var row: GhostAttacks.DeployRow = ghost.strike.attacks.deploy.get(ghost.form)
	var view: GhostDeployView = get_parent() as GhostDeployView
	var stage: CollectCallStage = view.stage if view != null else null
	_k = 0.0
	_mark = 1.0
	_locked = false
	if ghost.form == KerfStage.GHOST and row != null and row.drops() and foe != null:
		if ghost.dump.pending():
			_wind_up(ghost, age, row, foe, stage)
		elif stage != null:
			_after_cut(ghost, age - row.charge_ticks, stage)
	else:
		_jump.clear()
	visible = _k > 0.0 or (_locked and _mark > 0.0)
	queue_redraw()


func _wind_up(
	ghost: GhostDeploy, age: int, row: GhostAttacks.DeployRow, foe: Fighter, stage: CollectCallStage
) -> void:
	_k = KerfDropBeats.sight_k(age, row.charge_ticks)
	_from = KerfDropBeats.at(ghost, age, -1)
	_to = foe.pos
	_radius = foe.radius_m
	_locked = age >= KerfDropBeats.ARRIVE_TICKS
	if stage == null:
		return
	if not _broken(stage, foe, row):
		_jump.clear()
		return
	_jump.begin(stage.tick, foe.pos, foe.radius_m)
	_step(stage.tick, _preview(stage, ghost, row))
	_to = _jump.center
	_radius = _jump.radius
	_k *= _jump.scale


## The relock found on the cut tick: the same travel, from the lost body.
func _after_cut(ghost: GhostDeploy, struck: int, stage: CollectCallStage) -> void:
	var lock: KerfDrop = ghost.dump.kerf
	if struck < 0 or struck > KerfLockJump.TRAVEL_TICKS + KerfLockJump.FLASH_TICKS:
		_jump.clear()
		return
	if not lock.relocked or lock.lost == null or lock.target == null:
		return
	_jump.begin(stage.tick - struck, lock.lost.pos, lock.lost.radius_m)
	_step(stage.tick, lock.target)
	_from = ghost.spot
	_to = _jump.center
	_radius = _jump.radius
	_locked = true


func _step(tick: int, pick: Fighter) -> void:
	if pick == null:
		_jump.step(tick, _jump.center, 0.0, false)
	else:
		_jump.step(tick, pick.pos, pick.radius_m, true)
	_mark = _jump.scale


## The pick the cut tick will make: the same picker and arguments as KerfDrop.cut_target
## (read-only, no RNG).
func _preview(stage: CollectCallStage, ghost: GhostDeploy, row: GhostAttacks.DeployRow) -> Fighter:
	if row.relock != &"nearest":
		return null
	var lock: KerfDrop = ghost.dump.kerf
	return GhostDeploySpot.kerf_target(stage, lock.aim_spot, lock.aim, ghost.strike.attacks)


## Mirror of KerfDrop._broken (the cut tick's own test; private there).
func _broken(stage: CollectCallStage, foe: Fighter, row: GhostAttacks.DeployRow) -> bool:
	if not foe.alive():
		return true
	var from: Vector2 = stage.arena.rivet.pos
	if from.distance_to(foe.pos) > row.range_m + KerfDrop.SLACK_M:
		return true
	return not GhostDeploySpot.clear(stage, from, foe.pos)


## Where the beam starts and ends along the line (m from Kerf): clear of the target's body,
## but at short range at least MIN_LINE_M long (start pulled in, then the end runs onto the body).
static func span(dist: float, radius: float) -> Vector2:
	var end: float = dist - radius - GAP_M
	var start: float = START_M
	if dist <= SHORT_M:
		start = clampf(minf(START_M, end - MIN_LINE_M), 0.0, START_M)
		end = maxf(end, minf(dist, start + MIN_LINE_M))
	return Vector2(start, end)


func _draw() -> void:
	var ppm: float = SimConst.PX_PER_M
	var dir: Vector2 = _from.direction_to(_to)
	if _k > 0.0:
		var s: Vector2 = span(_from.distance_to(_to), _radius)
		if s.y > s.x:
			var a_px: Vector2 = (_from + dir * s.x) * ppm
			var b_px: Vector2 = (_from + dir * lerpf(s.x, s.y, _k)) * ppm
			draw_line(a_px, b_px, Color(KerfView.INK, 0.5), 4.0, true)
			draw_line(a_px, b_px, Color(KerfView.TEAL, LINE_ALPHA), 2.0, true)
	if not _locked or _mark <= 0.0:
		return
	var c: Vector2 = _to * ppm
	var r: float = (_radius + KerfView.SIGHT_LOCK_M) * ppm * _mark
	var at: float = dir.rotated(deg_to_rad(KerfView.CUT_DEG)).angle()
	for side: float in [at, at + PI]:  # the lock: two brackets at the cut line's ends
		var arc: Vector2 = Vector2(side - KerfView.SIGHT_ARC, side + KerfView.SIGHT_ARC)
		draw_arc(c, r, arc.x, arc.y, 8, Color(KerfView.INK, 0.6), 4.0, true)
		draw_arc(c, r, arc.x, arc.y, 8, Color(KerfView.WHITE, 1.0), 1.8, true)
