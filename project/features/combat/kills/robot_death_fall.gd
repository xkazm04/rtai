class_name RobotDeathFall
extends RobotDeathFx
## n35 deaths D1: the robot deaths that keep the body whole and lay it down. `robot_riddled`
## (pierce): rounds land one after another from Rivet's side, each a spark burst, a hole and a
## jerk, then it topples away from him. `robot_crumpled` (blunt): the blow dents the chest, the
## frame squashes and buckles, two plates pop, it falls. `robot_burnt` (fire): it stands burning
## and blackening in amber flames and soot, then collapses and smoulders.

## Pierce: the ticks the rounds land, the topple's span, how far it lies over.
const HITS: PackedInt32Array = [0, 4, 8, 13]
const TOPPLE: Vector2i = Vector2i(18, 42)
const LIE_RAD: float = 1.3
## Blunt: buckle and fall spans.
const BUCKLE: Vector2i = Vector2i(5, 24)
const FALL: Vector2i = Vector2i(24, 40)
## Fire: ticks it stands burning, then its collapse.
const BURN: Vector2i = Vector2i(0, 66)
const SLUMP: Vector2i = Vector2i(66, 100)
const CHAR: Color = Color("#3a3330")

## The hidden card view still configures its kind's fall geometry, facing and accessories.
var source: Sprite2D
var landed: Node2D
var cell: Sprite2D


func pose(a: int) -> void:
	match kind:
		&"robot_riddled":
			_riddled(a)
			_fall_cells(a, TOPPLE)
		&"robot_crumpled":
			_crumpled(a)
			_fall_cells(a, FALL)
		_:
			_burnt(a)


func _fall_cells(a: int, timing: Vector2i) -> void:
	if a >= timing.x and is_instance_valid(source):
		if cell == null or cell.texture != source.texture:
			_capture_fall()
	if cell == null:
		return
	landed.visible = a >= timing.x
	pivot.visible = not landed.visible
	var k: float = span(a, timing.x, timing.y)
	cell.frame_coords.y = StreetWalkerFall.fall_frame(k * StreetWalkerFall.FALL_AT[-1])
	# The turret's plate stays bolted to the floor. A walking chassis gives with the blow.
	if archetype != &"sentry_turret":
		landed.position = pivot.position


func _capture_fall() -> void:
	var sheets: CastCards.Sheets = CastCards.current(archetype)
	if sheets == null or source.texture == null or source.texture.resource_path != sheets.fall:
		return
	if landed != null:
		landed.free()
	landed = RobotDeaths.copy_card(source, source.position)
	cell = landed.get_child(0) as Sprite2D
	add_child(landed)


func _riddled(a: int) -> void:
	var jerk: float = 0.0
	for t: int in HITS:
		if a >= t:
			jerk += exp(-float(a - t) / 3.0)
	var k: float = ease_in(span(a, TOPPLE.x, TOPPLE.y))
	lay(LIE_RAD * k + 0.06 * jerk, lerpf(1.0, 0.62, k), 0.05 * jerk + 0.25 * k)
	body.modulate = Color.WHITE.lerp(Color(0.62, 0.6, 0.6), k)


## Blunt: crushed where it stands, not toppled (pierce topples): the blow spreads it, the frame
## buckles into a squat heap leaning a little off the blow.
func _crumpled(a: int) -> void:
	var hit: float = exp(-float(a) / 4.0) if not still else 0.0
	var buckle: float = ease_out(span(a, BUCKLE.x, BUCKLE.y))
	var fall: float = ease_in(span(a, FALL.x, FALL.y))
	lay(
		0.18 * buckle + 0.32 * fall, lerpf(1.0, 0.66, buckle) * lerpf(1.0, 0.72, fall), 0.2 * buckle
	)
	pivot.scale.x *= 1.0 + 0.16 * hit + 0.12 * buckle + 0.08 * fall
	pivot.scale.y *= 1.0 - 0.16 * hit
	body.modulate = Color.WHITE.lerp(Color(0.66, 0.64, 0.64), fall)


func _burnt(a: int) -> void:
	var char_k: float = span(a, 4, BURN.y)
	var slump: float = ease_in(span(a, SLUMP.x, SLUMP.y))
	var shudder: float = sin(float(a) * 1.7) * 0.012 * (1.0 - slump) if not still else 0.0
	lay(shudder + 0.55 * slump, lerpf(1.0, 0.5, slump), 0.0)
	body.modulate = Color.WHITE.lerp(CHAR, char_k)


func paint_under(a: int) -> void:
	if kind == &"robot_burnt":
		var g: float = span(a, 0, 60)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, (0.35 + 0.45 * g) * ppm, Color(RobotDeathArt.SOOT, 0.55 * g))
		draw_set_transform(Vector2.ZERO)


func paint_marks(a: int) -> void:
	if kind == &"robot_riddled":
		for i: int in HITS.size():
			if a >= HITS[i]:
				var p: Vector2 = _hole(i)
				marks.draw_circle(p, 0.1 * ppm, RobotDeathArt.CREAM)
				marks.draw_circle(p, 0.07 * ppm, RobotDeathArt.INK)
	elif kind == &"robot_crumpled":
		var c: Vector2 = on_body(0.6, -0.35)
		marks.draw_circle(c, 0.17 * ppm, Color(RobotDeathArt.INK, 0.45))
		marks.draw_arc(c, 0.2 * ppm, -1.1, 1.1, 12, RobotDeathArt.INK, maxf(2.0, 0.08 * ppm), true)
		marks.draw_arc(
			c + Vector2(-0.04, 0.0) * ppm,
			0.12 * ppm,
			-0.7,
			0.7,
			8,
			RobotDeathArt.EDGE,
			maxf(1.0, 0.03 * ppm),
			true
		)


func paint_over(a: int) -> void:
	match kind:
		&"robot_riddled":
			_over_riddled(a)
		&"robot_crumpled":
			_over_crumpled(a)
		_:
			_over_burnt(a)


## A round's hole on the standing body (pivot space): Rivet's side, chest to hip, scattered.
func _hole(i: int) -> Vector2:
	return on_body(0.42 + 0.3 * mark_art.rnd(i), -0.55 + 0.6 * mark_art.rnd(i + 20))


func _over_riddled(a: int) -> void:
	for i: int in HITS.size():
		var at: Vector2 = pivot.transform * _hole(i)
		over_art.sparks(at, (-dir).rotated(0.3 * (over_art.rnd(i) - 0.5)), a - HITS[i], 10, 1.5)
	if a >= TOPPLE.y:
		var floor_at: Vector2 = landed.position if landed != null else on_body(0.0, 1.6)
		over_art.dust(floor_at, a - TOPPLE.y, 0.7)
		if a < 160:
			var vent: Vector2 = floor_at if landed != null else pivot.transform * _hole(0)
			over_art.smoke(vent, a - TOPPLE.y, 3, 0.07, 40)


func _over_crumpled(a: int) -> void:
	var c: Vector2 = on_body(0.6, -0.35)
	over_art.flash(c, a, 7, 0.3)
	over_art.sparks(c, -dir, a, 5, 2.2)
	for i: int in 2:
		var t: float = float(a) / 60.0
		var v: Vector2 = Vector2(dir.x * 1.2 + (i - 0.5) * 1.6, dir.y) * (1.0 + over_art.rnd(i))
		var p: Vector3 = RobotDeathArt.ballistic(t, v, 2.2 + 0.8 * i, 2.0, 0.6 * height_px / ppm)
		var spin: float = t * (5.0 + 3.0 * i) if p.z > 0.0 else 0.6 + i
		over_art.plate(RobotDeathArt.at_px(Vector2(c.x, 0.0), p, ppm), spin, 0.24)
	if a >= FALL.y:
		over_art.dust(Vector2.ZERO, a - FALL.y, 0.9)


func _over_burnt(a: int) -> void:
	var power: float = span(a, 0, 10) * (1.0 - 0.8 * span(a, SLUMP.x, SLUMP.y + 30))
	var w: float = width_px / ppm
	over_art.flames(pivot.transform * on_body(0.08), a, 0.8, power, w * 0.8)
	over_art.flames(pivot.transform * on_body(0.42, 0.15), a + 5, 0.6, power * 0.9, w * 0.5)
	over_art.flames(pivot.transform * on_body(0.72, -0.1), a + 9, 0.45, power * 0.8, w * 0.3)
	if a < 300:
		over_art.smoke(pivot.transform * on_body(0.7), a, 5 if a < SLUMP.y else 3, 0.18, 54)
	if a >= SLUMP.y and a < 360:
		for i: int in 4:
			if (a / 6 + i) % 3 != 0:
				var p: Vector2 = on_body(
					0.1 + 0.15 * over_art.rnd(i), over_art.rnd(i + 5) * 2.0 - 1.0
				)
				over.draw_circle(p, 0.035 * ppm, Color(RobotDeathArt.AMBER, 0.9))
