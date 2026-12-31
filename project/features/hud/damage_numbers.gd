class_name DamageNumbers
extends Node2D
## n36 hudfx: RPG damage numbers over the fight (screen px, CombatOverlays' layer). Each number is
## thrown up and out from the victim's drawn chest (FigureTop), alternately left and right, eases
## to a hover, pulses each time a stream hit adds to it, and fades out after its last hit. Colour by
## the hit's read: EFFECTIVE bright cream and larger, NORMAL cream, POOR small grey; all inked. A
## kill pops bigger with a heavier ink rim. Anchored in the rigs' world, so it rides the camera.
## Render only; numbers come from DamageNumberFeed.

## The throw: this long to the hover point, rising UP_PX and drifting OUT_PX sideways.
const THROW_TICKS: float = 26.0
const UP_PX: float = 38.0
const OUT_PX: float = 24.0
## The chest: this share of the figure from the foot up.
const CHEST_UP: float = 0.62
## A hit's pulse: scale 1 + PULSE_K (a kill KILL_PULSE_K) easing back over PULSE_TICKS.
const PULSE_TICKS: float = 7.0
const PULSE_K: float = 0.45
const KILL_PULSE_K: float = 0.9
## Fades over the last FADE_FROM of its life.
const FADE_FROM: float = 0.6
const OUTLINE_PX: int = 5
const KILL_OUTLINE_PX: int = 7
const BRIGHT: Color = Color("#FFF9EC")
const GREY: Color = Color("#A39C90")

var feed: DamageNumberFeed = DamageNumberFeed.new()
var figures: FigureTop
var tick_of: Callable = func() -> int: return 0
## n45: whole numbers only (DamageNumberFeed.whole_of); CombatOverlays.write_whole sets it.
var whole: bool = false


## One hit on `victim` (hp `amount`, scale `k`); `kill` when it died of it.
func add(victim: Fighter, amount: float, k: float, kill: bool) -> void:
	var now: int = tick_of.call()
	var n: DamageNumberFeed.Number = feed.add(victim.id, amount, k, kill, now)
	if n.hits > 1:
		return
	var at: Vector4 = figures.locate(victim)
	var chest: Vector2 = Vector2(at.z, at.w).lerp(Vector2(at.x, at.y), CHEST_UP)
	if not chest.is_finite():
		return
	n.anchor = figures.world_xf().affine_inverse() * chest


## A hit on a thing that is not a fighter (07's cars): `key` merges its hits, `world_px` is where
## the number starts (in the world canvas, as `figures.world_xf()` maps it).
func add_at(key: int, amount: float, world_px: Vector2) -> void:
	var now: int = tick_of.call()
	var n: DamageNumberFeed.Number = feed.add(key, amount, 1.0, false, now)
	if n.hits == 1:
		n.anchor = world_px


func _process(_delta: float) -> void:
	var now: int = tick_of.call()
	feed.step(now)
	queue_redraw()


func _draw() -> void:
	if feed.live.is_empty():
		return
	var tick: int = tick_of.call()
	var xf: Transform2D = figures.world_xf()
	var font: Font = ThemeDB.fallback_font
	for n: DamageNumberFeed.Number in feed.live:
		var age: float = DamageNumberFeed.age_k(n, tick)
		var alpha: float = 1.0 - smoothstep(FADE_FROM, 1.0, age)
		var since_last: float = float(tick - n.last)
		var pulse: float = 1.0 - clampf(since_last / PULSE_TICKS, 0.0, 1.0)
		var k: float = 1.0 + pulse * (KILL_PULSE_K if n.kill else PULSE_K)
		var px: int = roundi(DamageNumberFeed.font_px(n.total, n.rate, n.kill) * k)
		var text: String = _words(n.total)
		var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var at: Vector2 = xf * n.anchor + throw_px(float(tick - n.born), n.side)
		var base: Vector2 = at + Vector2(-w * 0.5, px * 0.35)
		var rim: int = KILL_OUTLINE_PX if n.kill else OUTLINE_PX
		var ink: Color = Color(Ink.INK, alpha)
		draw_string_outline(font, base, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, rim, ink)
		draw_string(font, base, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, fill_of(n, alpha))


func _words(amount: float) -> String:
	return DamageNumberFeed.whole_of(amount) if whole else DamageNumberFeed.text_of(amount)


## The throw's offset from the chest after `ticks`: up and out, easing into a hover.
static func throw_px(ticks: float, side: float) -> Vector2:
	var u: float = clampf(ticks / THROW_TICKS, 0.0, 1.0)
	var ease_out: float = 1.0 - (1.0 - u) * (1.0 - u)
	return Vector2(side * OUT_PX * u, -UP_PX * ease_out)


static func fill_of(n: DamageNumberFeed.Number, alpha: float) -> Color:
	if n.kill or n.rate == TypeHint.EFFECTIVE:
		return Color(BRIGHT, alpha)
	return Color(GREY if n.rate == TypeHint.POOR else Ink.CREAM, alpha)
