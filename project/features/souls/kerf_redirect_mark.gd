class_name KerfRedirectMark
extends RefCounted
## n32 ghost 10 (view only): a broken drop lock that relocks draws a teal streak (ink outline)
## from the lost body to where the brackets are going, a chevron at the new end, from the break
## until the cut + HOLD_TICKS (the last FADE_TICKS fade out), so the swap outlives the cut and
## the ghost's landing. The lock brackets are four corner L ticks (a square frame), not open
## arcs, so they never read as a claw swing on the same cop. Widths are metres (scale with ppm).

const HOLD_TICKS: int = 18
const FADE_TICKS: int = 8
## The streak's teal core and its ink outline (m): 3.2 px and 6.4 px at 32 px/m.
const STREAK_M: float = 0.1
const STREAK_INK_M: float = 0.2
const STREAK_ALPHA: float = 0.95
const INK_ALPHA: float = 0.7
## The chevron at the new end: leg length (m) and half-angle off the streak.
const CHEVRON_M: float = 0.35
const CHEVRON_DEG: float = 32.0
## The corner brackets: each L leg is LEG_K of the frame's half size; core and outline (m).
const LEG_K: float = 0.45
const BRACKET_M: float = 0.1
const BRACKET_INK_M: float = 0.2
const BRACKET_COLOR: Color = KerfView.WHITE
const STREAK_COLOR: Color = KerfView.TEAL
## The streak starts this far off the lost body's centre toward the new one (m).
const START_M: float = 0.15
## n34 chores C1: when Rivet stands in the lock frame (claw range) the frame is drawn one ring
## (RING_M, 0.3 m: 10 px at 32 px/m) wider than Rivet's drawn body, so it reads around both.
## `--kerf-ring=off` is the before.
const RING_M: float = 0.3
## A close relock still draws at least this long a streak, tip on the new target (m, 25.6 px at 32).
const MIN_STREAK_M: float = 0.8

static var ring_on: bool = not OS.get_cmdline_user_args().has("--kerf-ring=off")


## True while the mark is still drawn, `struck` ticks after the cut (< 0 = before the cut).
static func live(struck: int) -> bool:
	return struck < HOLD_TICKS


## 1 before the cut and through the hold, then down to 0 over the last FADE_TICKS.
static func fade(struck: int) -> float:
	var left: int = HOLD_TICKS - struck
	if left <= 0:
		return 0.0
	return clampf(float(left) / float(FADE_TICKS), 0.0, 1.0)


## Half size (m) of the lock frame on a target of `radius` at `to`: SIGHT_LOCK_M clear of the
## target, but when Rivet's body (`rivet`, `rivet_r`) reaches the frame, wide enough to hold it
## plus RING_M.
static func frame_half_m(radius: float, to: Vector2, rivet: Vector2, rivet_r: float) -> float:
	var base: float = radius + KerfView.SIGHT_LOCK_M
	var gap: float = to.distance_to(rivet)
	if not ring_on or gap >= base + rivet_r:
		return base
	return maxf(base, gap + rivet_r + RING_M)


## A width in metres as px at `ppm`.
static func px(metres: float, ppm: float) -> float:
	return metres * ppm


## True when the streak is drawn: visible (alpha above 0) and the two points differ.
static func draws(from: Vector2, to: Vector2, alpha: float) -> bool:
	return alpha > 0.0 and not from.is_equal_approx(to)


## The streak from `from` (the lost body, m) to `to` (the brackets' centre, m) with its chevron.
static func draw_streak(canvas: CanvasItem, from: Vector2, to: Vector2, alpha: float) -> void:
	if not draws(from, to, alpha):
		return
	var ppm: float = SimConst.PX_PER_M
	var dir: Vector2 = from.direction_to(to)
	var a: Vector2 = streak_start(from, to) * ppm
	var b: Vector2 = to * ppm
	var legs: PackedVector2Array = chevron(b, dir, px(CHEVRON_M, ppm))
	for pass_i: int in 2:
		var w: float = px(STREAK_INK_M if pass_i == 0 else STREAK_M, ppm)
		var col: Color = Color(KerfView.INK, INK_ALPHA * alpha)
		if pass_i == 1:
			col = Color(STREAK_COLOR, STREAK_ALPHA * alpha)
		canvas.draw_line(a, b, col, w, true)
		canvas.draw_polyline(legs, col, w, true)


## Where the streak starts (m): START_M off `from` toward `to`, or, when that leaves less than
## MIN_STREAK_M, MIN_STREAK_M behind `to` along the same direction (the tip stays on `to`).
static func streak_start(from: Vector2, to: Vector2) -> Vector2:
	var dir: Vector2 = from.direction_to(to)
	if from.distance_to(to) - START_M < MIN_STREAK_M:
		return to - dir * MIN_STREAK_M
	return from + dir * START_M


## The chevron's three points: one leg back on each side of the tip at `tip`.
static func chevron(tip: Vector2, dir: Vector2, leg: float) -> PackedVector2Array:
	var back: Vector2 = -dir * leg
	var half: float = deg_to_rad(CHEVRON_DEG)
	return PackedVector2Array([tip + back.rotated(half), tip, tip + back.rotated(-half)])


## Four corner L ticks (3 points each) of a square of half size `half` (px) at `c`, turned
## by `angle`: index 3k..3k+2 is corner k's leg, corner, leg.
static func corners(c: Vector2, half: float, angle: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var leg: float = half * LEG_K
	for k: int in 4:
		var sx: float = 1.0 if k == 0 or k == 3 else -1.0
		var sy: float = 1.0 if k < 2 else -1.0
		var corner: Vector2 = Vector2(sx * half, sy * half)
		var a: Vector2 = c + (corner - Vector2(sx * leg, 0.0)).rotated(angle)
		var b: Vector2 = c + (corner - Vector2(0.0, sy * leg)).rotated(angle)
		out.append_array(PackedVector2Array([a, c + corner.rotated(angle), b]))
	return out


## The lock brackets at `c` (px), frame half size `half` (px), ink under white.
static func draw_brackets(
	canvas: CanvasItem, c: Vector2, half: float, angle: float, alpha: float
) -> void:
	if alpha <= 0.0 or half <= 0.0:
		return
	var ppm: float = SimConst.PX_PER_M
	var pts: PackedVector2Array = corners(c, half, angle)
	for pass_i: int in 2:
		var w: float = px(BRACKET_INK_M if pass_i == 0 else BRACKET_M, ppm)
		var col: Color = Color(KerfView.INK, INK_ALPHA * alpha)
		if pass_i == 1:
			col = Color(BRACKET_COLOR, alpha)
		for k: int in 4:
			canvas.draw_polyline(pts.slice(k * 3, k * 3 + 3), col, w, true)
