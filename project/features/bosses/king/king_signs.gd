class_name KingSigns
extends RefCounted
## n37 visual (render only): the signs over the King that are not his plates: three coins
## circling his crown while he is DOWN (a king seeing stars), and the roar of his last stand
## (vermilion danger rings off him while the phase turns), and the coin he flips while he breathes
## between two bursts: the showman's idle hand, and the player's sign that this is the window.
## Drawn by KingPlates.

const GOLD: Color = Color("#D9A933")
const GOLD_HI: Color = Color("#F6D678")
const STARS: int = 3
const STAR_M: float = 0.55
const CROWN_M: float = 2.5
## n38: on foot over the 2.0x card's crown, on a wider ring, bigger (at 2.5 m they sat on his gold
## chain, at 5.6 and 6.8 m inside his crown: unseen; the 2.0x card is 8.2 m tall at 55 degrees).
const FOOT_CROWN_M: float = 9.0
const FOOT_STAR_K: float = 1.5
const FOOT_RING_K: float = 2.0
const ROAR_RINGS: int = 3
const ROAR_M: float = 4.5
## The flipped coin: its hand beside him (m), how high it goes (drawn m), a flip's ticks.
const FLIP_SIDE_M: float = 1.7
const FLIP_FROM_M: float = 2.6
const FLIP_UP_M: float = 3.4
const FLIP_TICKS: int = 30
## n38: the glint off a plate as his aim locks (the beat to leave the blow), its ticks and size.
const GLINT_TICKS: int = 10
const GLINT_PX: float = 30.0
const GLINT: Color = Color("#FFF6D8")


static func stars(ci: CanvasItem, fight: BossFight, at: Vector2, on_foot: bool = false) -> void:
	var p: float = BossView.INK_PX_PER_M
	var up: Vector2 = ViewMode.shared().lift_px(FOOT_CROWN_M if on_foot else CROWN_M)
	var k: float = FOOT_STAR_K if on_foot else 1.0
	for i: int in STARS:
		var ang: float = float(fight.now()) * 0.14 + TAU * float(i) / float(STARS)
		var ring: float = STAR_M * p * (FOOT_RING_K if on_foot else 1.0)
		var c: Vector2 = at + up + Vector2(cos(ang), sin(ang) * 0.4) * ring
		ci.draw_circle(c, 6.0 * k, BossView.INK_INK)
		ci.draw_circle(c, 4.6 * k, GOLD)
		ci.draw_circle(c + Vector2(-1.4, -1.4) * k, 1.6 * k, GOLD_HI)


static func roar(ci: CanvasItem, fight: BossFight, at: Vector2) -> void:
	for i: int in ROAR_RINGS:
		var k: float = fposmod(float(fight.t) / 40.0 + float(i) / float(ROAR_RINGS), 1.0)
		var r: float = (0.6 + ROAR_M * k) * BossView.INK_PX_PER_M
		ci.draw_arc(at, r, 0.0, TAU, 40, Color(BossView.INK_INK, (1.0 - k) * 0.8), 11.0)
		ci.draw_arc(at, r, 0.0, TAU, 40, Color(BossView.INK_VERMILION, 1.0 - k), 7.0)


## The coin of a breath, `t` ticks into it: up from his hand and down again, turning edge-on.
static func coin_flip(ci: CanvasItem, at: Vector2, t: int) -> void:
	var u: float = fposmod(float(t) / float(FLIP_TICKS), 1.0)
	var h: float = FLIP_FROM_M + FLIP_UP_M * 4.0 * u * (1.0 - u)
	var c: Vector2 = (
		at + Vector2(FLIP_SIDE_M * BossView.INK_PX_PER_M, 0.0) + ViewMode.shared().lift_px(h)
	)
	var wide: float = maxf(absf(cos(u * TAU * 2.0)), 0.25)
	ci.draw_set_transform(c, 0.0, Vector2(1.0, wide))
	ci.draw_circle(Vector2.ZERO, 10.0, BossView.INK_INK)
	ci.draw_circle(Vector2.ZERO, 8.0, GOLD)
	ci.draw_circle(Vector2(-2.4, -2.4), 2.6, GOLD_HI)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## n38 gap 1: a four-pointed glint on a thrown plate at `at` for GLINT_TICKS from his lock (the
## body's "now": what is locked is coming), shrinking as it fades. Cream, never red.
static func glint(ci: CanvasItem, at: Vector2, fight: BossFight) -> void:
	if fight == null or fight.state != BossFight.State.WINDUP:
		return
	var d: int = fight.t - KingTrack.set_at(fight)
	if d < 0 or d >= GLINT_TICKS:
		return
	var r: float = GLINT_PX * (1.0 - float(d) / float(GLINT_TICKS))
	for rot: float in [0.0, PI * 0.5]:
		var a: Vector2 = Vector2.from_angle(rot) * r
		var n: Vector2 = a.orthogonal() * 0.14
		var star: PackedVector2Array = PackedVector2Array([at + a, at + n, at - a, at - n])
		ci.draw_colored_polygon(star, GLINT)
	ci.draw_circle(at, r * 0.22, Color.WHITE)
