class_name BatonArc
extends RefCounted
## n34 reach: the electro baton's crack reaches as far as it hits. The baton is drawn about a
## metre long, its hit reaches 2.2 m (+ the body), and in the facings whose strike cell cannot
## show the arm stretched (45, 90, 315) the swipe crescent floated 1 m clear of anything he drew
## (drawn reach 1.7-1.9 m against 2.65). A pale arc now jumps from his front to the crescent's
## lead and rides it through the cut, so the swing is one drawn piece that ends where the hit
## does. It replaces the baton's old grey smear fan (MeleeSmearView). Render only.
## `--baton-arc=off` is the before.

const WEAPON: StringName = &"electro_baton"
## Where the arc leaves him (m from the swing's centre along the lead), segments, the zigzag
## (world px).
const FROM_M: float = 0.55
const SEGMENTS: int = 8
const JITTER_PX: float = 3.2
## The arc ends this share of the crescent's thickness inside its outer edge (it meets the band).
const END_IN: float = 0.5
const INK_PX: float = 3.4
const EDGE_PX: float = 2.0
const CORE_PX: float = 0.9
## The baton's spark (MeleeSmearView.SPARK), brighter, and its white core.
const EDGE: Color = Color(0.78, 0.88, 1.0, 0.95)
const CORE: Color = Color(1.0, 1.0, 1.0, 1.0)

static var enabled: bool = not OS.get_cmdline_user_args().has("--baton-arc=off")


## True when the baton's swing draws the arc.
static func applies(weapon: StringName) -> bool:
	return enabled and weapon == WEAPON


## The arc's polyline about `root` along `angle`, from `from_px` out to `to_px`: SEGMENTS + 1
## points, the ends on the line, the inner ones thrown sideways by a zigzag that flickers with
## `phase`.
static func bolt(
	root: Vector2, angle: float, from_px: float, to_px: float, phase: int
) -> PackedVector2Array:
	var dir: Vector2 = Vector2.from_angle(angle)
	var side: Vector2 = dir.rotated(PI * 0.5)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in SEGMENTS + 1:
		var along: float = lerpf(from_px, to_px, float(i) / SEGMENTS)
		@warning_ignore("return_value_discarded")
		pts.append(root + dir * along + side * offset_of(i, phase))
	return pts


## The sideways throw (world px) of point `i`: none at either end, else -2..2 steps of
## JITTER_PX / 2, a fixed function of (i, phase).
static func offset_of(i: int, phase: int) -> float:
	if i <= 0 or i >= SEGMENTS:
		return 0.0
	return float(posmod(i * 7 + phase * 3, 5) - 2) * JITTER_PX * 0.5


## The arc's outer end (px) for a crescent whose outer edge is `r_out` and thickness `thick`.
static func end_px(r_out: float, thick: float) -> float:
	return r_out - thick * END_IN


## The arc's start (px) for a swing of `r_out`: FROM_M, never past half the end.
static func start_px(r_out: float, thick: float) -> float:
	return minf(FROM_M * SimConst.PX_PER_M, end_px(r_out, thick) * 0.5)


## The arc for a swing of outer radius `r_out` (px) leading at `angle`: its polyline about `root`.
static func points(root: Vector2, angle: float, r_out: float, phase: int) -> PackedVector2Array:
	var thick: float = r_out * RivetSwipeTip.THIN
	return bolt(root, angle, start_px(r_out, thick), end_px(r_out, thick), phase)


## Draws the arc on `canvas` (from its _draw) when `on`: ink under a pale edge under a white
## core, to the crescent's lead at `angle`.
static func draw(
	canvas: CanvasItem, on: bool, root: Vector2, angle: float, r_out: float, fade: float
) -> void:
	if not on:
		return
	var pts: PackedVector2Array = points(root, angle, r_out, Engine.get_process_frames() >> 1)
	canvas.draw_polyline(pts, Color(Ink.INK, fade), INK_PX, true)
	canvas.draw_polyline(pts, Color(EDGE, EDGE.a * fade), EDGE_PX, true)
	canvas.draw_polyline(pts, Color(CORE, fade), CORE_PX, true)
