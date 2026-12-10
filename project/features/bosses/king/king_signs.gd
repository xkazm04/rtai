class_name KingSigns
extends RefCounted
## n37 visual (render only): the signs over the King that are not his plates: three coins
## circling his crown while he is DOWN (a king seeing stars), and the roar of his last stand
## (vermilion danger rings off him while the phase turns). Drawn by KingPlates.

const GOLD: Color = Color("#D9A933")
const GOLD_HI: Color = Color("#F6D678")
const STARS: int = 3
const STAR_M: float = 0.55
const CROWN_M: float = 2.5
const ROAR_RINGS: int = 3
const ROAR_M: float = 4.5


static func stars(ci: CanvasItem, fight: BossFight, at: Vector2) -> void:
	var p: float = BossView.INK_PX_PER_M
	var up: Vector2 = ViewMode.shared().lift_px(CROWN_M)
	for i: int in STARS:
		var ang: float = float(fight.now()) * 0.14 + TAU * float(i) / float(STARS)
		var c: Vector2 = at + up + Vector2(cos(ang), sin(ang) * 0.4) * STAR_M * p
		ci.draw_circle(c, 6.0, BossView.INK_INK)
		ci.draw_circle(c, 4.6, GOLD)
		ci.draw_circle(c + Vector2(-1.4, -1.4), 1.6, GOLD_HI)


static func roar(ci: CanvasItem, fight: BossFight, at: Vector2) -> void:
	for i: int in ROAR_RINGS:
		var k: float = fposmod(float(fight.t) / 40.0 + float(i) / float(ROAR_RINGS), 1.0)
		var r: float = (0.6 + ROAR_M * k) * BossView.INK_PX_PER_M
		ci.draw_arc(at, r, 0.0, TAU, 40, Color(BossView.INK_INK, (1.0 - k) * 0.8), 11.0)
		ci.draw_arc(at, r, 0.0, TAU, 40, Color(BossView.INK_VERMILION, 1.0 - k), 7.0)
