class_name FoeSupport
extends RefCounted
## A distance-clocked footfall. Solve a world-space support once at touchdown, then
## roll the drawing about its registered shoe while the shoulders follow the motor.
const PPM: float = SimConst.PX_PER_M
const HEEL_PX: float = 1.7
const HEAVY_HEEL_PX: float = 0.04 * PPM

var book: FoeSupportProfile
var row: int
var shoe: Vector2
var placed: Transform2D
var last: Vector2 = Vector2.INF
var face: Vector2i
var travel: Vector2
var _stance: FoeLanding
var _pace: float
var _lock: Vector2
var _shift: Vector2
var _load: float
var _shoulders: Vector2 = Vector2.INF
var _former_shoe: Vector2 = Vector2.INF
var _former_upper: Vector2 = Vector2.INF


func _init(registration: FoeSupportProfile) -> void:
	book = registration
	_stance = FoeLanding.new(book)


## A gait change starts a new clock, but the outgoing boot can still be grounded.
## Copy only the two marks, never retain a chain of retired cards or support state.
func change_gait(prior: FoeSupport) -> void:
	if prior.book.running == book.running or not prior.book.grounded(prior.face.x, prior.row):
		return
	if not prior.last.is_finite() or prior.book.strip.get_base_dir() != book.strip.get_base_dir():
		return
	_former_shoe = prior.shoe
	_former_upper = prior._shoulders


func _bridge(at: Vector2) -> void:
	var previous: Vector2 = _former_shoe - at
	_former_shoe = Vector2.INF
	if previous.length() > PPM or previous.distance_to(_stance.sole) <= FoeLanding.REPLANT:
		return
	_shoulders = _former_upper
	_stance.turn(_stance.face, _stance.texel, _stance.along, previous)


## A planted warning uses the first drawing. Fit that exact silhouette so
## the final card selection cannot swap boots downstream of the solver.
func brace(still: bool) -> void:
	_stance.braced = still and CopAimGlint.uses_brace(book.strip)


## If the camera moved but the actor did not, the stored transform still applies.
## A fresh moving rig (pool entry, hit recovery) never inherits another actor's stance.
func draw(at: Vector2, facing: Vector2i, texel: Vector2, hint: Vector2) -> Transform2D:
	at.y += book.ground_offset_y * texel.y
	var delta: Vector2 = at - last
	var fresh: bool = (
		not delta.is_finite() or delta.length() > PPM or not texel.is_equal_approx(_stance.texel)
	)
	var turn: bool = not fresh and (face != facing or (_stance.braced and row != 0))
	if not fresh and not turn and delta.is_zero_approx():
		if _load > 0.0 and MotionPolicy.reduced():
			_load = 0.0
			placed = _pose()
		return placed
	if fresh:
		travel = Vector2.ZERO
		_shoulders = Vector2.INF
		# Pool handovers and teleports can arrive with an arbitrarily large speed hint.
		delta = hint if hint.length() <= PPM else Vector2.ZERO
	_shift = book.boot_line(facing.x, texel.y)
	var speed: float = delta.length()
	var direction: Vector2 = Vector2.ZERO if _stance.braced else delta.normalized()
	var reverse: bool = travel.dot(direction) < 0.0
	_weight(speed, fresh, reverse)
	var curve: bool = book.half > 2 and speed > 0.0 and _stance.along.dot(direction) < 0.35
	if fresh or turn or reverse or curve or travel.is_zero_approx():
		var lift: bool = fresh or (book.first == 1 and row == 0 and not turn)
		_stance.turn(facing, texel, direction, Vector2.INF if lift else shoe - at - _shift)
		if _former_shoe.is_finite():
			_bridge(at)
		_touchdown(at, fresh, turn)
		# A quick reversal on the same pair drawing can keep the old support.
		if reverse and book.first == 1 and not turn and row == _stance.row():
			_lock = shoe
	elif speed > 0.0 and _stance.carry(direction, speed):
		_lock = at + _stance.sole + _shift
	last = at
	face = facing
	row = _stance.row()
	travel = direction
	placed = _pose()
	return placed


## A tall held silhouette can start well outside the root after a reaction.
## Centre it on the first beat and keep the compact walkers near their old boot.
func _touchdown(at: Vector2, fresh: bool, turn: bool) -> void:
	_lock = at + _stance.sole + _shift
	if fresh and book.first == 1 and _stance.row() == 0:
		var opening: Vector4 = book.ink(_stance.face, 0)
		var upper: float = opening.z * _stance.texel.x
		if absf(upper) > FoeLanding.ORIGIN:
			_lock.x += clampf(-upper * 0.8, -0.5 * PPM, 0.5 * PPM)
	if turn and is_finite(book.corner_px):
		_lock = shoe.move_toward(_lock, book.corner_px)


func _weight(speed: float, fresh: bool, reverse: bool) -> void:
	if not book.heavy:
		return
	if MotionPolicy.reduced():
		_load = 0.0
		_pace = speed
		return
	if fresh:
		_load = 0.0
		_pace = speed
	var braking: float = clampf((_pace - speed) * 2.0, 0.0, 1.0)
	_load = maxf(_load - 0.18, 1.0 if reverse else braking)
	_pace = lerpf(_pace, speed, 0.25)


func _pose() -> Transform2D:
	var scale_px: Vector2 = _stance.texel
	var ink: Vector4 = book.ink(face, row)
	var sole := Vector2(ink.x, ink.y)
	var neutral: Vector2 = last + sole * scale_px + _shift
	var axis_x: Vector2 = Vector2.RIGHT * scale_px.x
	var axis_y: Vector2 = Vector2.DOWN * scale_px.y
	var upper := Vector2(ink.z, ink.w)
	var rest: Vector2 = upper * scale_px
	var target: Vector2 = rest + _stance.shoulders(ink) + _shift * 0.5
	if _shoulders.is_finite():
		target = _shoulders.move_toward(target, 1.25 if book.first == 1 else 2.0)
	var move: Vector2 = target - rest
	if not book.grounded(face.x, row):
		shoe = neutral + move.limit_length(9.0)
		_shoulders = rest + shoe - neutral
		return Transform2D(axis_x, axis_y, last + shoe - neutral)
	# On a side-on strafe the shoes sweep across the direction of travel.
	var side: float = 0.0
	if face.x == 2 and book.half > 2:
		side = smoothstep(0.85, 1.0, absf(_stance.along.y))
	var radius: float = FoeSupportProfile.RADIUS + 0.125 * PPM * side
	shoe = neutral + (_lock - neutral).limit_length(radius)
	var settle: Vector2 = Vector2.DOWN * (0.06 * PPM * _load)
	var limit: Vector2 = FoeLanding.LIMIT * scale_px
	limit.x += 0.05 * scale_px.x * side
	var goal: Vector2 = neutral + settle + move - _shift
	var reach: Vector2 = limit * absf(ink.w - ink.y)
	var residual: Vector2 = goal - shoe
	# Past mid-stance, release just the excess tension to avoid jerking the shoulders.
	var heel: float = smoothstep(0.60, 0.95, _stance.distance / (_stance.step * book.half))
	var limit_px: float = HEAVY_HEEL_PX if book.heavy and book.half > 2 else HEEL_PX
	shoe += (residual - residual.clamp(-reach, reach)).limit_length(limit_px) * heel
	var lean: Vector2 = (goal - shoe) / (ink.w - ink.y)
	axis_y += lean.clamp(-limit, limit)
	var xf := Transform2D(axis_x, axis_y, shoe - axis_x * sole.x - axis_y * sole.y)
	_shoulders = xf * upper - last - settle
	return xf
