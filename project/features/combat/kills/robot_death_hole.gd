class_name RobotDeathHole
extends RobotDeathFx
## n35 deaths D1 `robot_melted` (plasma): a glowing hole melted through the chest. The bolt's
## flash, a hole with a white-hot rim cooling through ember to dull brown (the plasma kill's own
## hue, KillHoleFx), molten blobs blown out the back along the shot and drips off the rim; the
## frame slumps around the hole, folding toward Rivet and sinking, and smokes from it.

const UP: float = 0.56
const HOLE_M: float = 0.22
const COOL_TICKS: int = 90
const SLUMP: Vector2i = Vector2i(6, 40)
const SINK: Vector2i = Vector2i(40, 72)


func hole_at() -> Vector2:
	return on_body(UP, -0.05)


func hole_r() -> float:
	return HOLE_M * (1.7 if war else 1.0) * ppm


func pose(a: int) -> void:
	var slump: float = ease_out(span(a, SLUMP.x, SLUMP.y))
	var sink: float = ease_in(span(a, SINK.x, SINK.y))
	lay(-0.28 * slump - 0.2 * sink, lerpf(1.0, 0.8, slump) * lerpf(1.0, 0.75, sink), -0.1 * slump)
	body.modulate = Color.WHITE.lerp(Color(0.7, 0.68, 0.66), sink)


func paint_marks(a: int) -> void:
	var at: Vector2 = hole_at()
	var k: float = span(a, 0, COOL_TICKS)
	var r: float = hole_r()
	marks.draw_circle(at, r * 1.35, Color(KillHoleFx.EMBER, 0.75 * (1.0 - k)))
	marks.draw_circle(at, r * 1.08, KillHoleFx.HOT.lerp(KillHoleFx.COOL, k))
	marks.draw_circle(at, r * 0.82, RobotDeathArt.INK)
	if a < 8:
		marks.draw_circle(at, r * (1.0 - a / 8.0), Color(KillHoleFx.HOT, 1.0 - a / 8.0))


func paint_over(a: int) -> void:
	var at: Vector2 = pivot.transform * hole_at()
	over_art.flash(at, a, 8, 0.45 * (1.5 if war else 1.0))
	var heat: float = 1.0 - span(a, 0, COOL_TICKS)
	var t: float = float(a) / 60.0
	for i: int in 6:
		var v: Vector2 = (
			dir.rotated((over_art.rnd(i) - 0.5) * 0.9) * (2.0 + 2.0 * over_art.rnd(i + 3))
		)
		var p: Vector3 = RobotDeathArt.ballistic(
			t, v, 1.0 + over_art.rnd(i + 6), 2.5, UP * height_px / ppm
		)
		var col: Color = KillHoleFx.EMBER.lerp(RobotDeathArt.INK, 1.0 - heat * heat)
		over.draw_circle(RobotDeathArt.at_px(Vector2(at.x, 0.0), p, ppm), 0.04 * ppm, col)
	if a < COOL_TICKS:
		for i: int in 2:
			var fall: float = fmod(float(a) * 0.05 + 0.5 * i, 1.0)
			var drop: Vector2 = at + Vector2((i - 0.5) * hole_r(), hole_r() + fall * -at.y)
			over.draw_circle(drop, 0.03 * ppm, Color(KillHoleFx.EMBER, heat))
	if a > 10 and a < 240:
		over_art.smoke(at, a - 10, 4, 0.1, 44)


func paint_under(a: int) -> void:
	var g: float = span(a, 4, 40)
	if g > 0.0:
		draw_set_transform(Vector2(0.4 * side * width_px, 0.0), 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, 0.3 * ppm * g, Color(RobotDeathArt.SOOT, 0.45))
		draw_set_transform(Vector2.ZERO)
