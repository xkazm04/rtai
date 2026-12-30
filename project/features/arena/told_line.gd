class_name ToldLine
extends Control
## n45 told-down: one plain line on the city's paper strip when Rivet is back after a fall in a boss
## fight: that he went down, and what it did to the boss's health (BossPhaseBack gives it back up to
## the mark his phase began at). At the bottom, right of the ghost strip and the health card, where
## no bar hangs and no boss's words stand. Steps on the stage's tick; view only.

const SHOW_S: float = 4.0
## Solid for this long whoever stands there, so it is read; then it gives way as the card does.
const READ_S: float = 2.5
const IN_S: float = 0.15
const OUT_S: float = 0.35
const FONT_PX: int = 24
const TEXT_H: float = 52.0
const TEXT_AT: Vector2 = Vector2(18.0, 38.0)
const BOTTOM: float = 26.0
## The ghost strip and the card end left of this; the strip keeps as far from the right edge.
const SIDE: float = 350.0
## The bar moved at least this share of the whole: he got health back.
const HEALED: float = 0.005
const WHOLE_KEY: StringName = &"ARENA__TOLD_WHOLE"
const MARK_KEY: StringName = &"ARENA__TOLD_MARK"
const FELL_KEY: StringName = &"ARENA__TOLD_FELL"

var tick_of: Callable = func() -> int: return 0
var deaths_of: Callable = func() -> int: return 0
var under_of: Callable = func(_card: Rect2) -> Vector2: return Vector2(INF, 0.0)
var fight: BossFight = null
var words: String = ""
var see: HudSeeCalm = HudSeeCalm.new()
var _age_s: float = SHOW_S
var _tick: int = -1
var _deaths: int = -1
var _frac: float = 1.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## What is said of a boss at `now` of his health who had `before` when Rivet fell.
static func key(before: float, now: float) -> StringName:
	if now >= 1.0 - HEALED:
		return WHOLE_KEY
	return MARK_KEY if now > before + HEALED else FELL_KEY


## One look at the fight, `ticks` on: a new death starts the line.
func step(ticks: int) -> void:
	var deaths: int = deaths_of.call()
	var now: float = fight.hp_frac() if fight != null else 1.0
	if _deaths >= 0 and deaths > _deaths:
		words = Loc.t(key(_frac, now))
		_age_s = 0.0
		see.reset()
	elif _age_s < SHOW_S:
		_age_s += ticks * SimClock.TICK_DT
	_deaths = deaths
	_frac = now


func alpha() -> float:
	return clampf(minf(_age_s / IN_S, (SHOW_S - _age_s) / OUT_S), 0.0, 1.0)


## The words' box on a screen of `screen` px for words `text_w` px wide.
static func box(screen: Vector2, text_w: float) -> Rect2:
	var w: float = clampf(text_w + TEXT_AT.x * 2.0, HudView.NOTICE_MIN_W, screen.x - SIDE * 2.0)
	return Rect2((screen.x - w) * 0.5, screen.y - BOTTOM - TEXT_H, w, TEXT_H)


func _process(_delta: float) -> void:
	var now: int = tick_of.call()
	var ticks: int = maxi(now - _tick, 0) if _tick >= 0 else 0
	_tick = now
	step(ticks)
	visible = alpha() > 0.0 and DisplayServer.get_name() != "headless"
	if not visible:
		return
	var under: Vector2 = under_of.call(HudView.paper_of(_box()))
	if _age_s >= READ_S:
		see.step(under.x, under.y > 0.0, ticks)
	modulate.a = alpha() * see.alpha
	queue_redraw()


func _draw() -> void:
	var r: Rect2 = _box()
	HudPaper.draw(self, HudView.paper_of(r))
	var font: Font = ThemeDB.fallback_font
	var left: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
	draw_string(font, r.position + TEXT_AT, words, left, -1, FONT_PX, UiTheme.INK)


func _box() -> Rect2:
	var font: Font = ThemeDB.fallback_font
	var w: float = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_PX).x
	return box(get_viewport_rect().size, w)
