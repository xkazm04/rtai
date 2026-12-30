class_name RivetPlant
extends RefCounted
## Only the printed figure changes. The world, stance clock, guard and collar overlay
## keep their ordinary transforms. A frame's boot cancels the mover during support,
## including the uneven displacement between consecutive drawings. A walk with a gun out has
## four drawings (contact, passing, then the other boot), every other grid eight.

const FLAG: String = "--rivet-n41"
const META: StringName = &"rivet_plant"
const LEAN: float = 0.075
const KEEP: float = 0.73
## Maximum ankle excursion, in sheet texels. A diagonal walking step
## covers a larger gap between successive drawings than a profile one.
const RUN_REACH: float = 28.5
const WALK_REACH: float = 13.0
const TURN_REACH: float = 34.5
## n43: an armed boot running down a diagonal. Under a gun there is less leg to bend: further, the
## planted leg is squashed.
const ARMED_TURN_REACH: float = 13.0
## The four-drawing gun walk steps twice as far between drawings as an eight-drawing one.
const ARMED_WALK_REACH: float = 14.0
const NO_GUN: PackedVector4Array = []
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
	if not RivetWalk.is_grid(card) or not LaunchArgs.on(FLAG):
		return
	if MotionPolicy.reduced() or rig.dead:
		return
	var path: String = card.get_meta(RivetFrames.ON, "")
	var gun: bool = rig.gun_out and card == rig.head_card  # n43: an action's own legs carry none
	var armed: PackedVector4Array = _soles_of(card, path) if gun and RivetHalves.on() else NO_GUN
	if armed.is_empty() and (gun or path.get_file() not in [RivetWalk.STRIP, RivetWalk.RUN]):
		return
	# A four-drawing walk is planted sideways only: on a diagonal its legs were crushed (n45).
	if card.hframes != 8 and (armed.is_empty() or card.frame_coords.y % 4 != 2):
		return
	if plant == null:
		plant = RivetPlant.new()
		rig.set_meta(META, plant)
	var angle: float = plant.lean(rig.t_alive, rig.vel_in.x)
	var cell: Vector2i = card.frame_coords
	if PAIR_FROM[cell.y] < 0:
		return
	if armed.is_empty() and card == rig.head_card:  # n43: a drawn gun stays on its aim
		card.global_rotation += angle
	var running: bool = RivetWalk.is_run(path)
	if running and cell.x % 4 == 3:
		return
	plant._place(rig, card, cell, armed)


## The boots of the sheet that is drawn; a repaint nobody measured keeps its strip's.
static func _soles_of(card: Sprite2D, path: String) -> PackedVector4Array:
	var drawn: PackedVector4Array = RivetSoles.of(RivetPaint.sheet_of(card))
	return drawn if not drawn.is_empty() else RivetSoles.of(path)


## The bend holding this rig's boot now, null when none is posed (RivetHalves draws it cut).
static func bend(rig: CutRig) -> RivetSoleSheet:
	var plant: RivetPlant = rig.get_meta(META) if rig.has_meta(META) else null
	return plant._legs if plant != null and plant._legs.posed() else null


## Support position relative to the ordinary heel, in sheet texels.
## Z is the signed anchor the free ankle must stay clear of.
static func contact(
	cell: Vector2i,
	running: bool,
	ph: float,
	advance: Vector2,
	art: String,
	armed: PackedVector4Array = NO_GUN,
	cols: int = 8
) -> Vector3:
	var first: int = PAIR_FROM[cell.y]
	if first < 0 or (running and cell.x % 4 == 3):
		return Vector3.ZERO
	@warning_ignore("integer_division")
	var per: int = cols / 2
	var pair: int = first + (1 if cell.x >= per else 0)
	var ink: Vector4
	if not armed.is_empty():
		ink = armed[pair]
	else:
		pair += 0 if running else 8
		ink = RivetSoles.P55[pair] if art == "p55" else RivetSoles.P70[pair]
	var side: float = -1.0 if cell.y > 4 else 1.0
	var sole: float = ink[cell.x % per]
	var last: int = 2 if running else per - 1
	var mid: Vector2 = _centre(ink, last, advance, side)
	var through: float = fposmod(ph * cols, per)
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
		var walk: float = WALK_REACH if cols == 8 else ARMED_WALK_REACH
		amount = amount.limit_length(RUN_REACH if running else walk)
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


func _place(rig: CutRig, card: Sprite2D, cell: Vector2i, armed: PackedVector4Array) -> void:
	var running: bool = RivetWalk.is_run(str(card.get_meta(RivetFrames.ON, "")))
	var ph: float = rig.get_meta(RivetWalk.META_PH, 0.0)
	var art: String = ViewMode.shared().art
	var pixel: float = card.global_scale.x
	if is_zero_approx(pixel):
		return
	var lengths: Vector2 = RivetWalk._bare_cycles(card, art, rig, pixel * RivetWalk.RES)
	if not armed.is_empty():
		var scale: float = pixel * RivetWalk.RES
		var own: float = (
			RivetWalk.armed_run_cycle(card, art, rig, scale)
			if running
			else _walk_cycle(card, art, rig, scale)
		)
		lengths = Vector2.ONE * own
	var cycle: float = lengths.x if ph < 0.5 else lengths.y
	var sign_k: float = RivetStride.direction(rig, RivetFrames.oct_of(rig))
	var dir: Vector2 = rig.vel_in.normalized() * sign_k
	var step: Vector2 = dir * (cycle / (card.hframes * pixel))
	var ink: Vector3 = contact(cell, running, ph, step, art, armed, card.hframes)
	var shift: Vector2 = Vector2(ink.x, ink.y) * pixel
	var walk: float = WALK_REACH if card.hframes == 8 else ARMED_WALK_REACH
	var limit: float = RUN_REACH if running else (TURN_REACH if cell.y % 4 == 1 else walk)
	if not armed.is_empty() and cell.y % 4 == 1:
		limit = ARMED_TURN_REACH
		shift = shift.limit_length(pixel * limit)
	shift = _follow(card, shift, pixel * limit, rig.t_alive, ink.z)
	if not shift.is_zero_approx():
		_legs.pose(card, shift, ink.z, running, not armed.is_empty())


## A turn can run the phase backwards or swing the velocity away from
## its drawing mid-step. Keep this ankle on its first point until the next
## support. The normal reach limit still wins if the body moves past it.
## A new strip, discontinuous pose clock or teleport starts afresh.
func _follow(card: Sprite2D, offset: Vector2, reach: float, time: float, sole: float) -> Vector2:
	var chosen: Vector2 = offset
	var rid: RID = card.texture.get_rid()
	var side: float = -1.0 if card.frame_coords.y > 4 else 1.0
	var point: Vector2 = card.global_transform * Vector2(sole * side, 0.0)
	# Half a row of consecutive drawings belongs to the same leg.
	@warning_ignore("integer_division")
	var leg: int = card.frame / (card.hframes / 2)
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


## The ground a gun walk's stride covers now, as RivetWalk.phase_of steps it (by the boot shown).
static func _walk_cycle(card: Sprite2D, art: String, rig: CutRig, scale: float) -> float:
	var cycle: float = RivetWalk.cycle_cell(card, art, false) * scale
	cycle = RivetStride.profile_cycle(card, scale / RivetWalk.RES, cycle)
	return maxf(cycle, rig.speed_now / RivetWalk.MAX_CYCLES_S)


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
