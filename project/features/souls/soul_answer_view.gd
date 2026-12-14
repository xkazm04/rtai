class_name SoulAnswerView
extends Node2D
## n39 ghosts: defence paying the souls, drawn. A paid perfect parry or dodge closes a teal
## ring onto Rivet (the souls take it); the answering soul's strike is a teal stroke from him
## to each struck body in that soul's own hand: Kerf a straight cut, Ohm a forked bolt, Dent a
## heavy shove, Tonnage a ring. View only; a child of GhostDeployView; teal is the souls'.

const RING_TICKS: int = 18
const RING_FROM_M: float = 2.4
const SPOKES: int = 8
const SPOKE_M: float = 0.7
const STROKE_TICKS: int = 16
const BOLT_STEP_M: float = 0.7
const BOLT_JAG_M: float = 0.28

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView


func _process(_delta: float) -> void:
	var answer: SoulAnswer = host.stage.pilot.ghosts.answer
	var ring: bool = shows_ring(answer.paid_tick, answer.paid_held, host.stage.tick)
	var stroke: bool = (
		stroke_k(host.stage.tick - answer.answer_tick) > 0.0 and answer.answer_tick >= 0
	)
	visible = ring or stroke
	if visible:
		queue_redraw()


## Round 4: the paid ring on Rivet, unless the payment began a duel hold: then the chain closing
## round the boss (SoulDuelView) is the one teal ring of that parry.
static func shows_ring(paid_tick: int, held: bool, tick: int) -> bool:
	return paid_tick >= 0 and not held and ring_k(tick - paid_tick) > 0.0


## 1 at the paid tick, 0 after RING_TICKS.
static func ring_k(age: int) -> float:
	return clampf(1.0 - float(age) / RING_TICKS, 0.0, 1.0) if age >= 0 else 0.0


## 1 at the answer tick, 0 after STROKE_TICKS.
static func stroke_k(age: int) -> float:
	return clampf(1.0 - float(age) / STROKE_TICKS, 0.0, 1.0) if age >= 0 else 0.0


## The forked bolt's points from a to b (m): fixed zigzag, shifted by the tick so it crackles.
static func bolt(a: Vector2, b: Vector2, beat: int) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array([a])
	var steps: int = maxi(2, ceili(a.distance_to(b) / BOLT_STEP_M))
	var side: Vector2 = a.direction_to(b).orthogonal()
	for i: int in range(1, steps):
		var sign_k: float = 1.0 if (i + beat) % 2 == 0 else -1.0
		var wobble: float = BOLT_JAG_M * (0.6 + 0.4 * sin(float(i * 7 + beat * 3)))
		@warning_ignore("return_value_discarded")
		points.append(a.lerp(b, float(i) / steps) + side * sign_k * wobble)
	@warning_ignore("return_value_discarded")
	points.append(b)
	return points


func _draw() -> void:
	var ppm: float = SimConst.PX_PER_M
	var answer: SoulAnswer = host.stage.pilot.ghosts.answer
	var teal: Color = KerfView.TEAL
	var ink: Color = KerfView.INK
	var k: float = ring_k(host.stage.tick - answer.paid_tick)
	if shows_ring(answer.paid_tick, answer.paid_held, host.stage.tick):
		var at: Vector2 = host.stage.arena.rivet.pos * ppm
		var radius: float = lerpf(host.stage.arena.rivet.radius_m + 0.15, RING_FROM_M, k * k) * ppm
		draw_arc(at, radius, 0.0, TAU, 48, Color(ink, 0.7 - 0.4 * k), 9.0, true)
		draw_arc(at, radius, 0.0, TAU, 48, Color(teal, 1.0 - 0.4 * k), 5.0, true)
		for i: int in SPOKES:
			var dir: Vector2 = Vector2.from_angle(TAU * i / SPOKES + 0.2)
			var tip: Vector2 = at + dir * (radius + SPOKE_M * ppm * k)
			draw_line(at + dir * radius, tip, Color(teal, 0.9 * k), 3.0, true)
	var s: float = stroke_k(host.stage.tick - answer.answer_tick)
	if answer.answer_tick < 0 or s <= 0.0:
		return
	var from: Vector2 = answer.answer_from * ppm
	if answer.answer_form == OhmStage.GHOST and not answer.answer_to.is_empty():
		# The bolt leaves Ohm's hand, not Rivet: he stands at Rivet's side (SoulAnswerBody).
		var first: Vector2 = answer.answer_to[0]
		from = SoulAnswerBody.stand(OhmStage.GHOST, answer.answer_from, first) * ppm
	var beat: int = (host.stage.tick - answer.answer_tick) / 2
	if answer.answer_at != answer.answer_from:  # n40: Tonnage stamped the attacker, not Rivet
		_far_stamp(answer, s)
		return
	for to_m: Vector2 in answer.answer_to:
		_stroke(answer.answer_form, from, to_m * ppm, s, beat)


## n40 (TonnageAnswerReach): the stamp's ring opens on the attacker, and a teal track runs to it
## from Rivet (the soul went there).
func _far_stamp(answer: SoulAnswer, s: float) -> void:
	var ppm: float = SimConst.PX_PER_M
	var a: Vector2 = answer.answer_from * ppm
	var c: Vector2 = answer.answer_at * ppm
	draw_line(a, c, Color(KerfView.INK, 0.5 * s), 9.0 * s + 2.0, true)
	draw_line(a, c, Color(KerfView.TEAL, 0.8 * s), 4.0 * s + 1.0, true)
	var radius: float = SoulsN39.shipped().answer_ring_m * ppm * (1.0 - s * s * 0.8)
	draw_arc(c, radius, 0.0, TAU, 48, Color(KerfView.INK, 0.6 * s), 9.0 * s + 2.0, true)
	draw_arc(c, radius, 0.0, TAU, 48, Color(KerfView.TEAL, 0.95 * s), 5.0 * s + 1.0, true)


func _stroke(form: StringName, a: Vector2, b: Vector2, s: float, beat: int) -> void:
	var teal: Color = Color(KerfView.TEAL, 0.95 * s)
	var ink: Color = Color(KerfView.INK, 0.6 * s)
	match form:
		OhmStage.GHOST:
			var points: PackedVector2Array = bolt(a, b, beat)
			draw_polyline(points, ink, 7.0 * s + 1.0, true)
			draw_polyline(points, teal, 3.5 * s + 1.0, true)
			draw_polyline(points, Color(1, 1, 1, 0.8 * s), 1.2, true)
		DentStage.GHOST:
			draw_line(a, b, ink, 16.0 * s + 2.0, true)
			draw_line(a, b, teal, 10.0 * s + 1.0, true)
		HaulerStage.GHOST:
			var radius: float = a.distance_to(b) * (1.0 - s * s)
			draw_arc(a, radius, 0.0, TAU, 48, ink, 9.0 * s + 2.0, true)
			draw_arc(a, radius, 0.0, TAU, 48, teal, 5.0 * s + 1.0, true)
		_:
			draw_line(a, b, ink, 8.0 * s + 2.0, true)
			draw_line(a, b, teal, 4.5 * s + 1.0, true)
			draw_line(a, b, Color(1, 1, 1, 0.9 * s), 1.5, true)
			var across: Vector2 = a.direction_to(b).rotated(deg_to_rad(KerfView.CUT_DEG)) * 26.0
			draw_line(b - across, b + across, ink, 6.0 * s + 1.0, true)
			draw_line(b - across, b + across, teal, 3.5 * s + 1.0, true)
