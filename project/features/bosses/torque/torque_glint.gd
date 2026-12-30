class_name TorqueGlint
extends RefCounted
## Body tells for the Torque duel. Fit to the actual tool, even while the card
## turns, leans, changes facing, mirrors, recoils or leaves the ground.

## Leading metal tip in each attack cell, in source pixels from its top left.
## On a tuck use the exposed elbow valve. The hand disappears behind Rivet.
## Looking away from the player, use the exposed top of his arm.
const SHEET: String = TorqueWardrobe.ART_DIR + "p70/robot_thug_attack.png"
const TIPS: Array[Vector2] = [
	Vector2(65, 92),
	Vector2(114, 89),
	Vector2(73, 58),
	Vector2(41, 42),
	Vector2(310, 31),
	Vector2(99, 197),
	Vector2(153, 211),
	Vector2(355, 167),
	Vector2(336, 94),
	Vector2(327, 60),
	Vector2(178, 164),
	Vector2(331, 206),
	Vector2(349, 158),
	Vector2(282, 45),
	Vector2(226, 57),
	Vector2(107, 151),
	Vector2(158, 153),
	Vector2(193, 145),
	Vector2(217, 150),
	Vector2(258, 111),
]
const FLASH_TICKS: int = 8


static func tip(card: TorqueCard, fallback: Vector2) -> Vector2:
	var drawn: Vector2 = TorqueTells.tip(card)  # n45: a wind-up with a drawing of its own
	if drawn.is_finite() and card.visible:
		return drawn
	if (
		card == null
		or not card.visible
		or card.texture == null
		or card.texture.resource_path != SHEET
	):
		return fallback
	var p: Vector2 = TIPS[card.frame]
	if card.flip_h:
		p.x = card.get_rect().size.x - p.x
	return card.transform * (card.offset + p)


## Fired exactly once at the plant. A feint or a blow pulled just before lock has no catch.
static func pulse(f: BossFight) -> float:
	if f.brain == null or f.state != BossFight.State.WINDUP or not f.locked:
		return 0.0
	if f.attack.damage <= 0.0:
		return 0.0
	var age: int = f.attack.lock - f.tell_left()
	return 1.0 - smoothstep(0.0, float(FLASH_TICKS), float(age))


static func show(fx: Node2D, f: BossFight, at: Vector2, heat: float) -> void:
	if heat > 0.0:  # the heavy's tool heats, no floating ring
		fx.draw_circle(at, 3.0 + 9.0 * heat, Color(TorqueStrikeFx.AMBER, heat * 0.6))
		fx.draw_circle(at, 2.0 + 4.0 * heat, Color(TorqueStrikeFx.AMBER, 0.95))
		fx.draw_circle(at, 1.0 + 2.0 * heat, Color(BossView.INK_CREAM, heat))
	var k: float = pulse(f)
	if k <= 0.0:
		return
	var edge: Vector2 = Vector2(0.35, -0.94) * (8.0 + 13.0 * k)
	var cream: Color = Color(BossView.INK_CREAM, k)
	if f.attack.parryable:  # bare steel catches the light
		_ray(fx, at, edge, cream)
		_ray(fx, at, -edge * 0.8, cream)
		_ray(fx, at, edge.orthogonal() * 0.6, cream)
		_ray(fx, at, -edge.orthogonal() * 0.6, cream)
	else:  # two diverging sparks for a blow that cannot be turned
		var hot: Color = Color(BossView.INK_VERMILION, k)
		_ray(fx, at, edge.rotated(-0.88) * 1.15, hot)
		_ray(fx, at, edge.rotated(0.28), hot)
		_ray(fx, at, -edge * 0.44, cream)
	fx.draw_circle(at, 3.2 * k, cream)


static func _ray(fx: Node2D, at: Vector2, edge: Vector2, color: Color) -> void:
	var side: Vector2 = edge.orthogonal().normalized() * 3.0
	var pts: PackedVector2Array = PackedVector2Array([at + side, at + edge, at - side])
	fx.draw_polyline(pts, Color(BossView.INK_INK, color.a), 2.0)
	fx.draw_colored_polygon(pts, color)
