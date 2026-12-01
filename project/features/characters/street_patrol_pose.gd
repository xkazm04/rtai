class_name StreetPatrolPose
extends RefCounted
## Roll a held drawing about the painted sole. Airborne run passes translate as a whole.
const MAX_LEAN: float = 0.22
const MAX_STRETCH: float = 0.12
## Centre the planted half-stride on the contact disc and ease in after a turn.
const LAND_MID_STANCE: bool = true
const LANDING_EASE: float = 0.06
const SHIFT_ACROSS_TRAVEL: bool = true
const HOLD_TOE_OFF: bool = true
const TOE_OFF_PX: float = 13.0
const SIDE_COLUMN: int = 2
const GLIDE_NO_STEP: bool = true
const GLIDE_SHARE: float = 1.0
const STEP_COLUMNS: Array[int] = [0, 1, 3, 4]
const STEP_SHARE: float = 0.25

var centre_stance: bool
var previous_body: Vector2
var stance_shift: Vector2
var new_stance: bool
var landing: Vector2
var eased_landing: Vector2
var marks: Array[Vector4]
var flight: bool
var count: int
var half: int
var row: int
var face: int
var texel: Vector2
var stride: Vector2
var glide_no_step: bool = GLIDE_NO_STEP
var glide_share: float = GLIDE_SHARE
var reverse_contact: bool
var plant_diagonals: bool
var stepped: bool
var actor_position: Vector2


func configure(path: String, drawings: int, running: bool) -> float:
	count = drawings
	half = drawings >> 1
	stepped = false
	plant_diagonals = (
		path.get_file() in [StreetCopWalk.EIGHT, CastRiotAnchors.EIGHT, CastSwatAnchors.EIGHT]
		and LaunchArgs.value("--cop-step") != "off"
	)
	flight = running
	var low: bool = path.get_base_dir().get_file() == "p55"
	marks = CastCardKinds.foe_marks(path.get_file(), low)
	if not marks.is_empty():
		centre_stance = CastCardKinds.CENTRE_STANCE
		return CastCardKinds.foe_step(path.get_file())
	if path.get_file() == CastWardenAnchors.EIGHT:
		centre_stance = true
		marks = CastWardenAnchors.WALK55 if low else CastWardenAnchors.WALK70
		return CastWardenAnchors.STEP_M
	if path.get_file() == StreetMulroneyAnchors.EIGHT:
		centre_stance = true
		marks = StreetMulroneyAnchors.WALK55 if low else StreetMulroneyAnchors.WALK70
		return StreetMulroneyAnchors.STEP_M
	if running:
		marks = StreetPatrolAnchors.RUN55 if low else StreetPatrolAnchors.RUN70
		return StreetPatrolAnchors.RUN_M
	marks = StreetPatrolAnchors.WALK55 if low else StreetPatrolAnchors.WALK70
	stepped = not low
	return StreetPatrolAnchors.WALK_M


func touchdown(travel: Vector2, distance: float) -> void:
	new_stance = true
	stance_shift = Vector2.ZERO
	if not LAND_MID_STANCE and not centre_stance:
		return
	landing = travel * distance * 0.5
	if not LAND_MID_STANCE:
		landing.y = maxf(landing.y, -distance * 0.25)


func pose(
	at: Vector2, index: int, facing: Vector2i, scale_px: Vector2, fraction: float
) -> Transform2D:
	face = facing.x
	row = posmod(index, count)
	texel = Vector2(-scale_px.x if facing.y else scale_px.x, scale_px.y)
	at += Vector2.ZERO if LAND_MID_STANCE else landing
	var phase: int = posmod(row, half)
	var centre: Vector2 = _knot(phase)
	var offset: float = fraction - 0.5
	var neighbour: Vector2 = _knot(phase + (1 if offset > 0 else -1))
	var body: Vector2 = centre.lerp(neighbour, absf(offset))
	var ink: Vector4 = marks[face * count + row]
	var torso: Vector2 = Vector2(ink.z, ink.w)
	var basis_x: Vector2 = Vector2.RIGHT * scale_px.x
	var basis_y: Vector2 = Vector2.DOWN * scale_px.y
	if flight and phase == half - 1:
		return Transform2D(basis_x, basis_y, at + body - torso * texel)
	# Pivot the column through the body about the load-bearing sole. Horizontal ink
	# stays horizontal. Limit the lean and stretch, including on an abrupt reversal.
	var roll: Vector2 = (body - centre) / (ink.w - ink.y)
	var limit: Vector2 = Vector2(MAX_LEAN, MAX_STRETCH) * scale_px
	roll = roll.clamp(-limit, limit)
	return Transform2D(basis_x, basis_y + roll, at + centre - torso * texel - roll * ink.y)


func _knot(phase: int) -> Vector2:
	if flight and posmod(phase, half) == half - 1:
		return (_ground(phase - 1) + _ground(phase + 1)) * 0.5
	return _ground(phase)


func _ground(phase: int) -> Vector2:
	var start: int = row - posmod(row, half)
	var draw: int = posmod(start + phase, count)
	var base: int = face * count + draw - posmod(draw, half)
	var first: Vector4 = marks[base]
	var last: Vector4 = marks[base + half - 1]
	var ink: Vector4 = marks[face * count + draw]
	var contact: float = 0.0 if steps(face) else foot_y(first.y)
	var delta: Vector2 = Vector2(first.x - ink.x + ink.z, contact - foot_y(ink.y) + ink.w)
	if plants(face):
		# Centre each shoe on its own mid-stance mark beside the hips.
		var mid: Vector2 = CopDiagonalStep.centre(marks, base, half)
		delta = mid + Vector2(ink.z - ink.x, ink.w - ink.y)
	elif steps(face) and glides(face) and face in [1, 3]:
		delta.x -= first.x
		delta.y -= (first.y + last.y) * 0.5 * share(face)
	if centre_stance and not plants(face):
		var left: Vector4 = marks[face * count]
		var right: Vector4 = marks[face * count + half]
		delta -= Vector2(left.x + right.x, foot_y(left.y) + foot_y(right.y)) * 0.5
	return stride * floorf(float(phase) / half) + delta * texel


func foot_y(sole_y: float) -> float:
	if glides(face):
		return sole_y * (1.0 - share(face))
	var side: bool = HOLD_TOE_OFF and not flight and face == SIDE_COLUMN
	return 0.0 if side and sole_y < -TOE_OFF_PX else sole_y


func stand_at(origin: Vector2, at: Vector2, step: Vector2, column: int) -> Vector2:
	actor_position = at
	var blend: float = share(column) if glides(column) else 0.0
	stride = step * half * (1.0 - blend)
	return origin.lerp(at - eased_landing, blend)


func glides(column: int) -> bool:
	return glide_no_step and not flight and column != SIDE_COLUMN and not plants(column)


func share(column: int) -> float:
	if plants(column):
		return 0.0
	return STEP_SHARE if steps(column) and glides(column) else glide_share


## Only the redrawn diagonal walk cells hold the same boot for the entire half-stride.
func plants(column: int) -> bool:
	return plant_diagonals and not flight and column in [1, 3]


## The earlier p70 patrol drawing also registers its front and back contacts.
func steps(column: int) -> bool:
	return plants(column) or (stepped and not flight and column in STEP_COLUMNS)


## Ease the upper body over a held boot, including when a strafe changes the drawn lead.
func settle(placed: Transform2D, ppm: float, continuous: bool) -> Transform2D:
	var ink: Vector4 = marks[face * count + row]
	var local: Vector2 = Vector2(-ink.z if texel.x < 0.0 else ink.z, ink.w)
	if plants(face):
		return CopDiagonalStep.settle(self, placed, local, ppm, continuous)
	var target: Vector2 = placed * local + stance_shift
	var body: Vector2 = previous_body.move_toward(target, ppm * 0.30) if continuous else target
	previous_body = body
	if new_stance:
		# Shorten this footfall across the travel and keep that shift until lift.
		stance_shift = (body - target).limit_length(ppm * 0.45)
		if SHIFT_ACROSS_TRAVEL and LAND_MID_STANCE and not landing.is_zero_approx():
			var along: Vector2 = landing.normalized()
			stance_shift -= along * stance_shift.dot(along)
		new_stance = false
	placed.origin += stance_shift
	var roll: Vector2 = (body - placed * local) / (ink.w - ink.y)
	placed.y += roll
	placed.origin -= roll * ink.y
	var reach: float = ppm * LANDING_EASE if continuous else INF
	eased_landing = eased_landing.move_toward(landing, reach)
	placed.origin += eased_landing if LAND_MID_STANCE else Vector2.ZERO
	if steps(face) and glides(face) and face in [1, 3]:
		# The cap stays over the travelling rig while this drawing rolls about its support boot.
		var cap: Vector2 = actor_position + Vector2(ink.z, ink.w) * texel
		var tilt: Vector2 = (cap - placed * local) / (ink.w - ink.y)
		var limit: Vector2 = Vector2(MAX_LEAN, MAX_STRETCH) * texel.abs()
		tilt = tilt.clamp(-limit, limit)
		placed.y += tilt
		placed.origin -= tilt * ink.y
	return placed
