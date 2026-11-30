class_name KerfSightLine
extends Node2D
## n31 ghost 21: through Kerf's drop wind-up, the ghost's own thin teal beam (ink under-stroke)
## from Kerf to the locked target, growing over the wind-up (KerfDropBeats.sight_k) and
## following the target, plus KerfView's white lock brackets on it from the arrival's end.
## n32 ghost 02: when the lock breaks, the brackets travel to the pick the cut will make
## (KerfLockJump) and the beam swings with them; it also stays >= MIN_LINE_M at short range.
## n32 ghost 10: a relock also draws KerfRedirectMark's streak from the lost body, the beam and
## brackets (corner L ticks now) hold past the cut until cut + HOLD_TICKS, fading; z band fx
## (z_band) keeps all of it above bodies, Rivet and the Kerf ghost sprite.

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
## The streak's start (the lost body, m) and its opacity (0 = no redirect); the whole drawing's
## opacity (the post-cut fade).
var _lost: Vector2 = Vector2.ZERO
var _redirect: float = 0.0
var _alpha: float = 1.0
var _jump: KerfLockJump = KerfLockJump.new()
## Rivet's spot and body radius (m) this tick: the claw-range frame (KerfRedirectMark.frame_half_m).
var _rivet: Vector2 = Vector2(1.0e6, 1.0e6)
var _rivet_r: float = 0.0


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
	_redirect = 0.0
	_alpha = 1.0
	if stage != null:
		_rivet = stage.arena.rivet.pos
		_rivet_r = stage.arena.rivet.radius_m
	if ghost.form == KerfStage.GHOST and row != null and row.drops() and foe != null:
		if ghost.dump.pending():
			_wind_up(ghost, age, row, foe, stage)
		elif stage != null:
			_after_cut(ghost, age, row.charge_ticks, stage)
	else:
		_jump.clear()
	visible = _k > 0.0 or (_locked and _mark > 0.0) or _redirect > 0.0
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
	var pick: Fighter = _preview(stage, ghost, row)
	_step(stage.tick, pick)
	_lost = _jump.lost_spot()
	_redirect = 1.0 if pick != null else 0.0
	_to = _jump.center
	_radius = _jump.radius
	_k *= _jump.scale


## The relock found on the cut tick: the same travel, from the lost body; the beam keeps
## swinging from Kerf's wind-up spot and everything holds until cut + HOLD_TICKS, fading.
func _after_cut(ghost: GhostDeploy, age: int, charge: int, stage: CollectCallStage) -> void:
	var lock: KerfDrop = ghost.dump.kerf
	var struck: int = age - charge
	if struck < 0 or not KerfRedirectMark.live(struck):
		_jump.clear()
		return
	if not lock.relocked or lock.lost == null or lock.target == null:
		return
	_jump.begin(stage.tick - struck, lock.lost.pos, lock.lost.radius_m)
	_step(stage.tick, lock.target)
	_from = KerfDropBeats.at(ghost, age, -1)
	_to = _jump.center
	_radius = _jump.radius
	_locked = true
	_lost = _jump.lost_spot()
	_alpha = KerfRedirectMark.fade(struck)
	_redirect = _alpha
	_k = after_cut_k(struck)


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


## The beam's grown share `struck` ticks after a relock's cut: full (it swings, never vanishes
## at the cut) while the redirect lives.
static func after_cut_k(struck: int) -> float:
	return 1.0 if struck >= 0 and KerfRedirectMark.live(struck) else 0.0


## The z band the line, brackets and redirect draw on: fx, above every body and the ghost.
static func z_band() -> int:
	return RenderLayers.z(&"fx")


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
			draw_line(a_px, b_px, Color(KerfView.INK, 0.5 * _alpha), 4.0, true)
			draw_line(a_px, b_px, Color(KerfView.TEAL, LINE_ALPHA * _alpha), 2.0, true)
	KerfRedirectMark.draw_streak(self, _lost, _to, _redirect)
	if not _locked or _mark <= 0.0:
		return
	var half: float = KerfRedirectMark.frame_half_m(_radius, _to, _rivet, _rivet_r) * ppm * _mark
	KerfRedirectMark.draw_brackets(self, _to * ppm, half, dir.angle(), _alpha)
