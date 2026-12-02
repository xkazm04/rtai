class_name HudVitals
extends Control
## Rivet's health on the HUD (UX-13, owner call C4 a): a bar bottom-left above the ghost strip, so
## health, madness and the ghosts sit together. Ink plate, paper fill, a pale tail for hp just
## lost (it drains after TAIL_HOLD_S, like EnemyBars), and the hp as a number. Setting
## `hud_vitals` (off until its bar passes); never drawn headless. View only.

const SIZE: Vector2 = Vector2(260, 22)
## From the screen's bottom-left: just above the ghost strip (its plate tops out ~152 px up).
const MARGIN: Vector2 = Vector2(16, 178)
const TAIL_HOLD_S: float = 0.5
const TAIL_DRAIN_PER_S: float = 0.6
const NUMBER_PX: int = 18

## Rivet now (the arena keeps one fighter; a Callable so a test needs no arena).
var rivet_of: Callable = func() -> Fighter: return null
var store: SettingsStore = SettingsStore.shared()
var tail: float = 1.0
var _hold_s: float = 0.0
var _last_frac: float = 1.0


func _ready() -> void:
	name = &"HudVitals"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func shown() -> bool:
	return store.b(&"hud_vitals") and _rivet() != null


func fraction() -> float:
	var r: Fighter = _rivet()
	if r == null:
		return 0.0
	return clampf(r.hp / maxf(r.max_hp, 0.001), 0.0, 1.0)


## The tail toward the fraction: it holds after a drop, then drains (`dt` in seconds).
func advance(dt: float) -> void:
	var f: float = fraction()
	if f < _last_frac:
		_hold_s = TAIL_HOLD_S
	_last_frac = f
	if f >= tail:
		tail = f
	elif _hold_s > 0.0:
		_hold_s -= dt
	else:
		tail = maxf(f, tail - TAIL_DRAIN_PER_S * dt)


func _process(_delta: float) -> void:
	visible = shown() and DisplayServer.get_name() != "headless"
	if visible:
		advance(1.0 / float(Engine.physics_ticks_per_second))
		queue_redraw()


func _draw() -> void:
	var at: Vector2 = Vector2(MARGIN.x, get_viewport_rect().size.y - MARGIN.y)  # a CanvasLayer child
	var f: float = fraction()
	draw_rect(Rect2(at - Vector2(4, 4), SIZE + Vector2(96, 8)), UiTheme.INK)
	draw_rect(Rect2(at, Vector2(SIZE.x * tail, SIZE.y)), Color(UiTheme.PAPER, 0.4))
	draw_rect(Rect2(at, Vector2(SIZE.x * f, SIZE.y)), UiTheme.PAPER)
	var r: Fighter = _rivet()
	var text: String = "%d / %d" % [ceili(r.hp), roundi(r.max_hp)]
	var font: Font = ThemeDB.fallback_font
	draw_string(
		font,
		at + Vector2(SIZE.x + 14, SIZE.y - 3),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		NUMBER_PX,
		UiTheme.PAPER
	)


func _rivet() -> Fighter:
	return rivet_of.call()
