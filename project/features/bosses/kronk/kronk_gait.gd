class_name KronkGait
extends RefCounted
## Kronk's feet (render only, stepped on sim ticks, never a frame delta). The placeholder sheet
## has 8 walk frames; in each the stance foot sits one STRIDE further back. The gait advances a
## frame per STRIDE of ground (so the drawn step matches the metres covered) and, inside a
## frame, gives the legs' shear: the feet are drawn `shear_m` away from the body so the stance
## foot stays where it was put down while the trunk travels on. Turning in place steps too (the
## feet walk an arc), a stop settles onto a two-footed frame, and every new stance foot is a
## footfall (the view's dust, mark, shake and sound). `planted = false` is the body before n37
## (one frame per 0.55 m, no shear): the same meter then measures the old slide.

const FRAMES: int = 8
## Frames from one footfall to the next.
const STEP: int = 4
## Ground the stance foot covers per frame (m), per sheet column (front .. back), measured on
## the sheet (15.5, 17.6, 19.3, 17.8, 15.5 px a frame) at the body's scale: px x 2.4 / 48.
const STRIDE_M: Array[float] = [0.775, 0.88, 0.965, 0.89, 0.775]
## The frame (mod STEP) a new foot comes down on, per sheet column.
const PLANT: Array[int] = [3, 3, 0, 1, 1]
## The frame whose legs are split widest, per sheet column (measured on the sheet: the feet's
## spread, px, front 73 deep, three-quarter 167, side 185, three-quarter back 165, back 73 deep).
const WIDE: Array[int] = [0, 4, 0, 0, 3]
## The body scale STRIDE_M was measured at; `scale_k` is the drawn scale over it.
const SHEET_SCALE: float = 2.4
## Before n37: metres per frame, whatever the column.
const OLD_STRIDE_M: float = 0.55
## Turning in place, the feet walk a circle of this radius (m).
const TURN_R_M: float = 1.3
## Slower than this (m a tick) is standing.
const STILL_M: float = 0.004
## Standing still, the walk runs on to the middle of the next footfall frame, this many frames
## a tick.
const SETTLE: float = 0.14
## A start before the stand has settled: the share of the mismatch kept each tick.
const SLACK_KEEP: float = 0.7
## Half the track width (m): a footfall lands this far to the side of the centre line.
const TRACK_M: float = 1.05

var planted: bool = true
## The drawn body's scale over SHEET_SCALE: the strides and the track scale with it.
var scale_k: float = 1.0
## Walk frames since the start (the sheet row is its floor mod FRAMES); he stands mid-frame.
var phase: float = 0.5
## Where the feet are drawn relative to the body (m): the stance foot stays put.
var shear_m: Vector2 = Vector2.ZERO
## The footfalls of the last step() (ground points, m), usually none.
var falls: Array[Vector2] = []
## Ground speed over the last step (m/s), its change since the step before, and the velocity:
## the view's lean.
var speed: float = 0.0
var accel: float = 0.0
var vel: Vector2 = Vector2.ZERO
## The meter: metres the body moved, and metres the stance foot moved over the ground meanwhile.
var walked_m: float = 0.0
var slid_m: float = 0.0
var steps: int = 0
var _last: Vector2 = Vector2.INF
var _facing: Vector2 = Vector2.RIGHT
var _dir: Vector2 = Vector2.RIGHT
var _foot: Vector2 = Vector2.INF
var _side: float = 1.0
var _stance: int = 0
var _slack: Vector2 = Vector2.ZERO
var _was_moving: bool = false


## The body is at `pos` (m) facing `facing`, drawn from sheet column `col`, `ticks` sim ticks
## after the step before (a view frame may span more than one).
func step(pos: Vector2, facing: Vector2, col: int, ticks: int = 1) -> void:
	falls.clear()
	if _last == Vector2.INF:
		_last = pos
		_facing = facing
	var d: Vector2 = pos - _last
	var arc: float = absf(_facing.angle_to(facing)) * TURN_R_M
	var moving: bool = d.length() > STILL_M
	var art: float = STRIDE_M[col] * scale_k
	var stride: float = art if planted else OLD_STRIDE_M
	var before: int = floori(phase)
	var frac: float = phase - floorf(phase)
	if moving:  # backing away from where he faces, the walk runs backwards (`_dir` = the art's way)
		var back: bool = planted and d.dot(facing) < 0.0
		_dir = -d.normalized() if back else d.normalized()
		phase += d.length() / stride * (-1.0 if back else 1.0)
	elif arc > STILL_M:
		phase += arc / stride
	elif planted:  # the stop: the walk runs on until a foot is down, then stands mid-frame
		var down: bool = posmod(before - PLANT[col], STEP) == 0
		var rest: float = float(before) + 0.5 if down else float(before + 1)
		phase = maxf(phase, minf(phase + SETTLE * float(ticks), rest))
	vel = d / (SimClock.TICK_DT * float(maxi(ticks, 1)))
	accel = vel.length() - speed
	speed = vel.length()
	_last = pos
	_facing = facing
	if moving and not _was_moving and planted:  # a start before the stand settled: no pop
		_slack = shear_m + _dir * (frac - 0.5) * stride
	_shear(moving, stride)
	_meter(pos, d.length(), art)
	var lo: int = mini(before, floori(phase))
	for f: int in range(lo + 1, maxi(before, floori(phase)) + 1):
		if posmod(f - PLANT[col], STEP) == 0:
			_fall(pos)


## He is off the ground at `pos` (the lurch's hop): no step is taken, the legs are split in a
## bound (column `col`'s WIDE frame).
func glide(pos: Vector2, facing: Vector2, col: int) -> void:
	falls.clear()
	phase = floorf(phase / float(FRAMES)) * float(FRAMES) + float(WIDE[col]) + 0.5
	vel = (pos - _last) / SimClock.TICK_DT if _last != Vector2.INF else Vector2.ZERO
	speed = vel.length()
	_last = pos
	_facing = facing
	_foot = Vector2.INF
	shear_m *= 0.7
	_was_moving = false


## The sheet row to draw.
func frame() -> int:
	return posmod(floori(phase), FRAMES)


## Stance-foot slide per metre walked (0 = planted).
func slide_per_m() -> float:
	return slid_m / walked_m if walked_m > 0.0 else 0.0


func _shear(moving: bool, stride: float) -> void:
	if not planted:
		shear_m = Vector2.ZERO
	elif moving:
		var want: Vector2 = -_dir * (phase - floorf(phase) - 0.5) * stride
		_slack *= SLACK_KEEP
		shear_m = want + _slack
	else:
		shear_m *= 0.8  # standing: the legs come back under him
	_was_moving = moving


## Where the art puts the stance foot on the ground this tick, against where it was (a new
## stance foot is a put-down, not a slide).
func _meter(pos: Vector2, moved: float, art_stride: float) -> void:
	var at: int = floori(phase)
	var foot: Vector2 = pos + shear_m - _dir * art_stride * (float(posmod(at, STEP)) - 1.5)
	var stance: int = floori(float(at) / float(STEP))
	if stance == _stance and _foot != Vector2.INF and moved > STILL_M:
		walked_m += moved
		slid_m += foot.distance_to(_foot)
	_stance = stance
	_foot = foot


func _fall(pos: Vector2) -> void:
	_side = -_side
	steps += 1
	falls.append(pos + (_dir.orthogonal() * _side * TRACK_M + _dir * 0.6) * scale_k)
