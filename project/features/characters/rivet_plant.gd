class_name RivetPlant
extends RefCounted
## Only the printed figure changes. The world, stance clock, guard and collar overlay
## keep their ordinary transforms. A frame's boot cancels the mover during support,
## including the uneven displacement between consecutive drawings.

const FLAG: String = "--rivet-n41"
const META: StringName = &"rivet_plant"
const LEAN: float = 0.075
const KEEP: float = 0.73
## Maximum ankle excursion, in sheet texels. A diagonal walking step
## covers a larger gap between successive drawings than a profile one.
const RUN_REACH: float = 28.5
const WALK_REACH: float = 13.0
const TURN_REACH: float = 34.5
## Signed sole midpoint from the centre of a cell, in texels toward the facing.
## Order is run 1, 2, 5, 6, then walk 1, 2, 5, 6. tools/film/foot_slide.py:sole_x on
## alpha >= 64, left-facing cells reversed, trailing on run 2 and 6, 0 for flight.
## Each Vector4 holds a single support.
const P55: Array[Vector4] = [
	Vector4(15.5, -6.0, -54.5, 0.0),
	Vector4(13.0, -12.0, -54.5, 0.0),
	Vector4(20.5, -11.0, -65.0, 0.0),
	Vector4(27.0, -8.5, -58.0, 0.0),
	Vector4(23.5, -6.0, -52.5, 0.0),
	Vector4(17.5, -7.5, -54.5, 0.0),
	Vector4(28.5, -1.5, -53.5, 0.0),
	Vector4(23.0, -4.5, -47.0, 0.0),
	Vector4(12.0, 4.5, -4.5, 9.5),
	Vector4(-33.0, 5.5, -4.0, -14.0),
	Vector4(18.0, 10.0, -4.5, -16.5),
	Vector4(17.5, 11.5, -5.0, -11.0),
	Vector4(23.5, 14.0, -0.5, -5.0),
	Vector4(26.0, 6.5, 2.0, -7.5),
	Vector4(25.5, 15.5, -1.5, -18.5),
	Vector4(29.5, 4.5, -0.5, -7.5),
]
const P70: Array[Vector4] = [
	Vector4(18.5, -9.5, -51.0, 0.0),
	Vector4(17.0, -17.5, -56.0, 0.0),
	Vector4(34.5, -10.0, -69.0, 0.0),
	Vector4(27.0, -17.5, -70.0, 0.0),
	Vector4(28.0, 0.0, -39.0, 0.0),
	Vector4(25.5, -2.5, -41.0, 0.0),
	Vector4(21.0, -26.5, -72.5, 0.0),
	Vector4(20.0, -24.0, -75.5, 0.0),
	Vector4(6.5, 14.0, -2.0, -17.0),
	Vector4(-36.5, -1.0, -2.0, -3.5),
	Vector4(19.5, -1.5, -2.5, -12.0),
	Vector4(21.5, 13.0, -6.5, -9.0),
	Vector4(-7.5, -7.0, -3.0, -17.0),
	Vector4(16.0, 12.5, -3.0, 13.5),
	Vector4(17.5, 15.5, -3.0, -17.0),
	Vector4(18.5, 15.5, -2.5, -12.5),
]
const PAIR_FROM: PackedInt32Array = [-1, 0, 2, -1, -1, 4, 6, -1]

var _last: float = -1.0
var _carry: float = 0.0
var _sheet: RID
var _support: int = -1
var _ground: Vector2
var _origin: Vector2
var _when: float = -1.0
var _legs: RivetSoleSheet = RivetSoleSheet.new()


static func apply(rig: CutRig, card: Sprite2D) -> void:
	var plant: RivetPlant = rig.get_meta(META) if rig.has_meta(META) else null
	if plant != null:
		plant._legs.release(card)
	if not RivetWalk.is_grid(card) or card.hframes != 8 or not LaunchArgs.on(FLAG):
		return
	if MotionPolicy.reduced() or rig.dead or rig.gun_out:
		return
	var path: String = card.get_meta(RivetFrames.ON, "")
	if path.get_file() not in [RivetWalk.STRIP, RivetWalk.RUN]:
		return
	if plant == null:
		plant = RivetPlant.new()
		rig.set_meta(META, plant)
	var angle: float = plant.lean(rig.t_alive, rig.vel_in.x)
	var cell: Vector2i = card.frame_coords
	if PAIR_FROM[cell.y] < 0:
		return
	card.global_rotation += angle
	var running: bool = RivetWalk.is_run(path)
	if running and cell.x % 4 == 3:
		return
	plant._place(rig, card, cell, running)


## Support position relative to the ordinary heel, in sheet texels.
## Z is the signed anchor the free ankle must stay clear of.
static func contact(
	cell: Vector2i, running: bool, ph: float, advance: Vector2, art: String
) -> Vector3:
	var first: int = PAIR_FROM[cell.y]
	if first < 0 or (running and cell.x % 4 == 3):
		return Vector3.ZERO
	var pair: int = first + (0 if running else 8) + (1 if cell.x >= 4 else 0)
	var ink: Vector4 = P55[pair] if art == "p55" else P70[pair]
	var side: float = -1.0 if cell.y > 4 else 1.0
	var sole: float = ink[cell.x % 4]
	var last: int = 2 if running else 3
	var mid: Vector2 = _centre(ink, last, advance, side)
	var through: float = fposmod(ph * 8.0, 4.0)
	var planted: Vector2 = mid - Vector2.RIGHT * sole * side - advance * through
	var facing: Vector2 = Vector2(side, 1.0 if cell.y % 4 == 1 else 0.0).normalized()
	var match_k: float = smoothstep(0.82, 0.99, advance.normalized().dot(facing))
	var hold: Vector2 = advance * (0.5 - fposmod(through, 1.0))
	var amount: Vector2 = hold.lerp(planted, match_k)
	if not running and cell.y % 4 == 1:
		# On a quarter turn the glove crosses the thigh. Retain the vertical
		# roll of the ankle and budget a full held stride before the switch.
		var room: float = maxf(TURN_REACH - 0.5 * advance.length(), 0.0)
		hold = hold.limit_length(TURN_REACH)
		amount = hold + (amount - hold).limit_length(room)
		amount.y = lerpf(hold.y, amount.y, 0.85)
	else:
		amount = amount.limit_length(RUN_REACH if running else WALK_REACH)
	return Vector3(amount.x, amount.y, sole)


## Velocity memory lets the claw carry on into the turn. Same-time reposes
## cannot wind it up. A new or recycled rig starts settled.
func lean(now: float, speed: float) -> float:
	var ticks: int = roundi((now - _last) / SimClock.TICK_DT)
	if _last < 0.0 or ticks < 0 or ticks > 6:
		_carry = speed
	elif ticks > 0:
		_carry = lerpf(speed, _carry, pow(KEEP, ticks))
	_last = now
	return clampf((_carry - speed) / (CharacterRigs.PX_PER_M * 8.0), -1.0, 1.0) * LEAN


func _place(rig: CutRig, card: Sprite2D, cell: Vector2i, running: bool) -> void:
	var ph: float = rig.get_meta(RivetWalk.META_PH, 0.0)
	var art: String = ViewMode.shared().art
	var pixel: float = card.global_scale.x
	if is_zero_approx(pixel):
		return
	var lengths: Vector2 = RivetWalk._bare_cycles(card, art, rig, pixel * RivetWalk.RES)
	var cycle: float = lengths.x if ph < 0.5 else lengths.y
	var sign_k: float = RivetStride.direction(rig, RivetFrames.oct_of(rig))
	var dir: Vector2 = rig.vel_in.normalized() * sign_k
	var step: Vector2 = dir * (cycle / (8.0 * pixel))
	var ink: Vector3 = contact(cell, running, ph, step, art)
	var shift: Vector2 = Vector2(ink.x, ink.y) * pixel
	var limit: float = RUN_REACH if running else (TURN_REACH if cell.y % 4 == 1 else WALK_REACH)
	shift = _follow(card, shift, pixel * limit, rig.t_alive, ink.z)
	if not shift.is_zero_approx():
		_legs.pose(card, shift, ink.z, running)


## A turn can run the phase backwards or swing the velocity away from
## its drawing mid-step. Keep this ankle on its first point until the next
## support. The normal reach limit still wins if the body moves past it.
## A new strip, discontinuous pose clock or teleport starts afresh.
func _follow(card: Sprite2D, offset: Vector2, reach: float, time: float, sole: float) -> Vector2:
	var chosen: Vector2 = offset
	var rid: RID = card.texture.get_rid()
	var side: float = -1.0 if card.frame_coords.y > 4 else 1.0
	var point: Vector2 = card.global_transform * Vector2(sole * side, 0.0)
	# Four consecutive drawings belong to the same leg in the same row.
	var leg: int = card.frame >> 2
	var ticks: int = roundi((time - _when) / SimClock.TICK_DT)
	if _sheet == rid and _support == leg and ticks >= 0 and ticks <= 1:
		var carry: Vector2 = _ground - point
		if carry.distance_to(offset) < reach * 1.4:
			chosen = carry.limit_length(reach)
		elif card.global_position.distance_to(_origin) < reach:
			# The body is still here, but the next drawing has already
			# crossed it. Meet the trailing toe without folding the shin.
			chosen = offset.move_toward(carry, reach * 0.5).limit_length(reach)
	_origin = card.global_position
	_sheet = rid
	_support = leg
	_when = time
	_ground = point + chosen
	return chosen


## The two farthest observed placements bound the support interval. Their
## midpoint keeps the largest correction as small as possible on each axis.
static func _centre(ink: Vector4, last: int, advance: Vector2, side: float) -> Vector2:
	var lo: Vector2 = Vector2.RIGHT * ink.x * side
	var hi: Vector2 = lo
	for i: int in range(1, last + 1):
		var here: Vector2 = Vector2.RIGHT * ink[i] * side + advance * i
		lo = lo.min(here)
		hi = hi.max(here)
	return (lo + hi + advance) * 0.5
