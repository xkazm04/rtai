class_name HudVitals
extends Control
## Rivet's health on the HUD (UX-13, owner call C4 a): a bar bottom-left above the ghost strip, so
## health, madness and the ghosts sit together. Ink plate, paper fill, a pale tail for hp just
## lost (it drains after TAIL_HOLD_S, like EnemyBars), and the hp as a number. Setting
## `hud_vitals` (off until its bar passes); never drawn headless. View only.
## n45 roam-health (--roam-health-n45): in the free-roam city (`enter_city`, the composition root)
## the same vitals are a paper card (VitalsCard) that comes when he is hurt and leaves once he
## has been whole for WHOLE_HOLD_S, whatever the setting. It steps on the stage's tick, and turns
## see-through by HudSeeCalm's rule, calmer than the HUD corners.
## n45 told-down (--told-down-n45): a boss fight in the arena has the same card (ToldDown), and in
## both places its bar reads the right way round (VitalsCard, `strong`).

const TOLD: String = "--told-down-n45"
const SIZE: Vector2 = Vector2(260, 22)
## From the screen's bottom-left: just above the ghost strip (its plate tops out ~152 px up).
const MARGIN: Vector2 = Vector2(16, 178)
const TAIL_HOLD_S: float = 0.5
const TAIL_DRAIN_PER_S: float = 0.6
const NUMBER_PX: int = 18
## The city card: how long it stays on a whole Rivet, and its way in and out.
const WHOLE_HOLD_S: float = 1.5
const IN_S: float = 0.12
const OUT_S: float = 0.35
## Badly hurt, the card stays readable over whoever is under it (n45 told-down).
const LOW_A: float = 0.65

## Rivet now (the arena keeps one fighter; a Callable so a test needs no arena).
var rivet_of: Callable = func() -> Fighter: return null
var store: SettingsStore = SettingsStore.shared()
var tail: float = 1.0
## The city card is in (n45); its stage clock, and who is under a screen rect (HudSeeCalm).
var city: bool = false
var tick_of: Callable = func() -> int: return 0
var under_of: Callable = func(_card: Rect2) -> Vector2: return Vector2(INF, 0.0)
var still: bool = false
## What he has left is his own metal, what he lost is bare paper (n45 told-down).
var strong: bool = false
var see: HudSeeCalm = HudSeeCalm.new()
## 0 = gone, 1 = fully in.
var presence: float = 0.0
var repairing: bool = false
var hit_age_s: float = 1.0
var _whole_left_s: float = 0.0
var _tick: int = -1
var _hold_s: float = 0.0
var _last_frac: float = 1.0


func _ready() -> void:
	name = &"HudVitals"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


## Makes these the city's vitals: `p_tick_of` the stage clock, `p_under_of` who is under the card
## (HudSeeCalm.watcher), `p_still` no shake (reduced motion).
func enter_city(p_tick_of: Callable, p_under_of: Callable, p_still: bool) -> void:
	city = true
	tick_of = p_tick_of
	under_of = p_under_of
	still = p_still
	strong = LaunchArgs.on(TOLD)


func shown() -> bool:
	if city:
		return presence > 0.0 and _rivet() != null
	return store.b(&"hud_vitals") and _rivet() != null


func health() -> int:
	var r: Fighter = _rivet()
	return 0 if r == null else ceili(r.hp)


func health_max() -> int:
	var r: Fighter = _rivet()
	return 0 if r == null else roundi(r.max_hp)


## One step of `dt` seconds of the city card: the tail, then whether it comes or goes.
func advance_city(dt: float) -> void:
	var was: float = _last_frac
	advance(dt)
	var f: float = fraction()
	hit_age_s = 0.0 if f < was else hit_age_s + dt
	if dt > 0.0 or f < was:
		repairing = f > was and f < 1.0
	if f < 1.0 or tail > f:
		_whole_left_s = WHOLE_HOLD_S
	else:
		_whole_left_s = maxf(0.0, _whole_left_s - dt)
	var target: float = 1.0 if _whole_left_s > 0.0 else 0.0
	presence = move_toward(presence, target, dt / (IN_S if target > presence else OUT_S))


## How far the card may fade for a body under it.
func least_alpha() -> float:
	return LOW_A if strong and fraction() <= VitalsCard.LOW else 0.0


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
	if city:
		_process_city()
		return
	visible = shown() and DisplayServer.get_name() != "headless"
	if visible:
		advance(1.0 / float(Engine.physics_ticks_per_second))
		queue_redraw()


func _process_city() -> void:
	var now: int = tick_of.call()
	var ticks: int = maxi(now - _tick, 0) if _tick >= 0 else 0
	_tick = now
	if _rivet() == null:
		visible = false
		return
	advance_city(ticks * SimClock.TICK_DT)
	if shown():
		var under: Vector2 = under_of.call(VitalsCard.rect(get_viewport_rect().size.y))
		see.step(under.x, under.y > 0.0, ticks)
	else:
		see.reset()
	visible = shown() and DisplayServer.get_name() != "headless"
	if not visible:
		return
	modulate = Color(1.0, 1.0, 1.0, presence * maxf(see.alpha, least_alpha()))
	queue_redraw()


func _draw() -> void:
	if city:
		var rest: Rect2 = VitalsCard.rect(get_viewport_rect().size.y)
		var off: Vector2 = VitalsCard.offset(presence, hit_age_s, still)
		VitalsCard.draw(self, rest.position + off, self)
		return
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
