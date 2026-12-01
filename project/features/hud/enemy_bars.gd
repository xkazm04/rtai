class_name EnemyBars
extends Node2D
## n36 hudfx: a small health bar over every living enemy's drawn head (FigureTop), screen px on
## CombatOverlays' layer. Shown for a kind with more than 1 hp, and for any enemy that has taken
## damage (a 1 hp human dies of one blade hit, so his bar would only ever read full: noise). Width
## by the max hp (log2, so the war machine's 26 reads wider than a thug's 6, not four times as
## wide), ink frame, cream track, a gunmetal fill (an ink fill merged with the frame: a full bar
## read as a black slab at 32 px/m), vermilion (danger) under DANGER_FRAC; the hp just lost
## lingers as a pale ink tail that slides down to the fill. Bosses keep their own top bar.
## Render only.

const DANGER_FRAC: float = 0.3
## Width px: BASE_W + PER_DOUBLING_W per doubling of max hp, clamped.
const BASE_W: float = 22.0
const PER_DOUBLING_W: float = 8.0
const MIN_W: float = 22.0
const MAX_W: float = 62.0
const HEIGHT: float = 5.0
## Screen px between the drawn head top and the bar's bottom edge.
const GAP_PX: float = 5.0
## The lost-hp tail slides down this share of the bar per tick (about 1.6 a second).
const TAIL_PER_TICK: float = 0.027
const TAIL: Color = Color(0.090, 0.075, 0.106, 0.35)
const FILL: Color = Color("#6B6570")

var arena: CombatArena
var figures: FigureTop
var tick_of: Callable = func() -> int: return 0
## Each enemy's tail: the fill it is easing down from.
var _tail: Dictionary[int, float] = {}
var _ticks: int = 0
var _last_tick: int = -1


## True when `h` gets a bar: alive, not a boss or an outside brain, and either a multi-hp kind or
## already hurt.
static func shows(h: Fighter) -> bool:
	if not h.alive() or h.kind != Fighter.Kind.GUARD or h.brain_owned:
		return false
	return h.max_hp > 1.0 or h.hp < h.max_hp


## The bar's width in screen px for a kind of `max_hp`.
static func width_px(max_hp: float) -> float:
	var w: float = BASE_W + PER_DOUBLING_W * log(maxf(max_hp, 1.0)) / log(2.0)
	return clampf(w, MIN_W, MAX_W)


## The fill colour at `frac` of the hp left.
static func fill_of(frac: float) -> Color:
	return Ink.VERMILION if frac < DANGER_FRAC else FILL


## The bar's rect for a figure whose head top is (at.x, at.y): GAP_PX above it, centred, whole px.
static func rect_of(at: Vector4, max_hp: float) -> Rect2:
	var w: float = width_px(max_hp)
	var bottom: Vector2 = Vector2(at.x, at.y - GAP_PX)
	var r: Rect2 = Rect2(bottom - Vector2(w * 0.5, HEIGHT), Vector2(w, HEIGHT))
	r.position = r.position.round()
	return r


## The lost-hp tail after `ticks` more ticks: slides from `was` down to `frac`, never below it.
static func tail_after(was: float, frac: float, ticks: int) -> float:
	return maxf(frac, was - TAIL_PER_TICK * ticks)


## Ticks stepped since `last` (0 on the first frame, at most 10 after a hitch or a pause).
static func ticks_since(now: int, last: int) -> int:
	return clampi(now - last, 0, 10) if last >= 0 else 0


func _process(_delta: float) -> void:
	var now: int = tick_of.call()
	_ticks = ticks_since(now, _last_tick)
	_last_tick = now
	queue_redraw()


func _draw() -> void:
	if arena == null:
		return
	var seen: Dictionary[int, bool] = {}
	for h: Fighter in arena.hostiles:
		if not shows(h):
			continue
		var at: Vector4 = figures.locate(h)
		if not is_finite(at.x):
			continue
		seen[h.id] = true
		var frac: float = clampf(h.hp / maxf(h.max_hp, 0.001), 0.0, 1.0)
		var was: float = _tail.get(h.id, frac)
		var tail: float = tail_after(was, frac, _ticks)
		_tail[h.id] = tail
		_bar(rect_of(at, h.max_hp), frac, tail)
	for id: int in _tail.keys():
		if not seen.has(id):
			@warning_ignore("return_value_discarded")
			_tail.erase(id)


func _bar(r: Rect2, frac: float, tail: float) -> void:
	draw_rect(r.grow(1.5), Ink.INK, true)
	draw_rect(r, Ink.CREAM, true)
	if tail > frac:
		draw_rect(Rect2(r.position, Vector2(r.size.x * tail, r.size.y)), TAIL, true)
	draw_rect(Rect2(r.position, Vector2(r.size.x * frac, r.size.y)), fill_of(frac), true)
