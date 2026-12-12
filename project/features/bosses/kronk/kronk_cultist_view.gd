class_name KronkCultistView
extends RefCounted
## Kronk's hooded scrap cultists (his phase adds), drawn by KronkDraw on either side of his body:
## the painted cultist (KronkArt `cultist`) or a drawn robe and hood, and its hook. Render only.

const HAZARD: Color = KronkDraw.HAZARD
const HOOD: Color = KronkDraw.HOOD
const STEEL: Color = KronkDraw.STEEL


## A hooded scrap cultist (first pass: a robe, a hood, a hook arm along its facing).
static func draw(ci: CanvasItem, c: BossFight) -> void:
	var p: float = KronkDraw.PX
	var at: Vector2 = KronkDraw.px(c.body.pos)
	var r: float = c.body.radius_m * p
	ci.draw_circle(at, r * 1.1, Color(KronkDraw.INK, 0.25))
	var art: Texture2D = KronkArt.tex(&"cultist")
	if art != null:
		var lunge: Vector2 = (
			c.body.facing * r * 0.6 if c.state == BossFight.State.ACTIVE else Vector2.ZERO
		)
		KronkArt.stamp(ci, art, at + Vector2(0.0, -r * 1.5) + lunge, r * 3.4, Vector2(0.0, 1.0))
		_hook(ci, c, at + lunge + Vector2(0.0, -r * 1.6))
		return
	var robe: PackedVector2Array = PackedVector2Array(
		[
			at + Vector2(-r, 0.0),
			at + Vector2(r, 0.0),
			at + Vector2(r * 0.6, -r * 2.6),
			at + Vector2(-r * 0.6, -r * 2.6),
		]
	)
	ci.draw_colored_polygon(robe, KronkDraw.INK)
	ci.draw_colored_polygon(
		PackedVector2Array([robe[0] + Vector2(3, -2), robe[1] + Vector2(-3, -2), robe[2], robe[3]]),
		HOOD
	)
	ci.draw_circle(at + Vector2(0.0, -r * 2.9), r * 0.75, KronkDraw.INK)
	ci.draw_circle(at + Vector2(0.0, -r * 2.9), r * 0.55, STEEL)
	_hook(ci, c, at + Vector2(0.0, -r * 1.6))


## The cultist's hook (n38: with the floor zones off its swipe is told by the arm): carried short
## at rest, drawn back and raised over its shoulder through the tell, thrown out in the blow.
static func _hook(ci: CanvasItem, c: BossFight, hand: Vector2) -> void:
	var p: float = KronkDraw.PX
	var tip: Vector2 = hand + c.body.facing * 0.7 * p
	if c.state == BossFight.State.ACTIVE:
		tip = hand + c.body.facing * 1.4 * p
	elif c.state == BossFight.State.WINDUP and c.attack != null:
		var k: float = clampf(float(c.t) / float(maxi(c.attack.windup, 1)), 0.0, 1.0)
		tip = (
			hand
			+ (-c.body.facing * 0.8 + Vector2(0.0, -0.9)) * p * k
			+ c.body.facing * 0.7 * p * (1.0 - k)
		)
	ci.draw_line(hand, tip, KronkDraw.INK, 6.0)
	ci.draw_line(hand, tip, HAZARD, 2.0)
