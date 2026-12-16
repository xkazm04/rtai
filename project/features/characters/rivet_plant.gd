class_name RivetPlant
extends RefCounted
## Only the printed figure changes. The world, stance clock, guard and collar overlay
## keep their ordinary transforms. A frame's boot cancels the mover during support,
## including the uneven displacement between consecutive drawings.

const FLAG: String = "--rivet-n41"
const META: StringName = &"rivet_plant"
const LIMIT_PX: float = 4.0
const LEAN: float = 0.075
const KEEP: float = 0.73
## Maximum ankle excursion, in the sheet's texels. Half a pose either side of
## a short run step. Stops a strafe or a changed speed stretching the shin.
const RUN_REACH: float = 28.5
const WALK_REACH: float = 13.0
## Signed sole midpoint from the centre of a cell, in texels toward the facing.
## Order is run 1, 2, 5, 6, then walk 2, 6. tools/film/foot_slide.py:sole_x on
## alpha >= 64, left-facing cells reversed, trailing on run 2 and 6, 0 for flight.
## Each Vector4 holds a single support. The diagonal
## walk changes which boot is lowest, so it only uses the short hold correction.
const P55: Array[Vector4] = [
	Vector4(15.5, -6.0, -54.5, 0.0),
	Vector4(13.0, -12.0, -54.5, 0.0),
	Vector4(20.5, -11.0, -65.0, 0.0),
	Vector4(27.0, -8.5, -58.0, 0.0),
	Vector4(23.5, -6.0, -52.5, 0.0),
	Vector4(17.5, -7.5, -54.5, 0.0),
	Vector4(28.5, -1.5, -53.5, 0.0),
	Vector4(23.0, -4.5, -47.0, 0.0),
	Vector4(18.0, 10.0, -4.5, -16.5),
	Vector4(17.5, 11.5, -5.0, -11.0),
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
	Vector4(19.5, -1.5, -2.5, -12.0),
	Vector4(21.5, 13.0, -6.5, -9.0),
	Vector4(17.5, 15.5, -3.0, -17.0),
	Vector4(18.5, 15.5, -2.5, -12.5),
]
const RUN_FROM: PackedInt32Array = [-1, 0, 2, -1, -1, 4, 6, -1]
const WALK_FROM: PackedInt32Array = [-1, -1, 8, -1, -1, -1, 10, -1]

var _last: float = -1.0
var _carry: float = 0.0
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
	if RUN_FROM[cell.y] < 0:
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
	var first: int = RUN_FROM[cell.y] if running else WALK_FROM[cell.y]
	if first < 0 or (running and cell.x % 4 == 3):
		return Vector3.ZERO
	var pair: int = first + (1 if cell.x >= 4 else 0)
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
	amount = amount.limit_length(RUN_REACH if running else WALK_REACH)
	return Vector3(amount.x, amount.y, sole)


## A short correction for a grid whose support foot is ambiguous.
static func offset(phase: float, running: bool, cycle: float, dir: Vector2) -> Vector2:
	var frame: float = phase * 8.0
	if running and floori(frame) % 4 == 3:
		return Vector2.ZERO
	return (dir * (0.5 - fposmod(frame, 1.0)) * cycle / 8.0).limit_length(LIMIT_PX)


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
	if not running and WALK_FROM[cell.y] < 0:
		shift = offset(ph, running, cycle, dir)
	if not shift.is_zero_approx():
		_legs.pose(card, shift, ink.z, running)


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
