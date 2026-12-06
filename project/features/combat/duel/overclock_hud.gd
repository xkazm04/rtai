class_name OverclockHud
extends Control
## The meter in the status corner: four core pips, the charge filling the next one, and the beat
## that moved it last in words. Amber (heat) only: vermilion stays danger. View only.

const AT: Vector2 = Vector2(18, 122)
const PLATE: Vector2 = Vector2(316, 54)
const PIP: Vector2 = Vector2(38, 14)
const PIP_STEP: float = 44.0
const PIPS_AT: Vector2 = Vector2(128, 9)
const WHY_TICKS: int = 110
const FLASH_TICKS: int = 26
const COLD: Color = Color("#4a4550")

var clock: Overclock
var arena: CombatArena


## Adds the meter to `hud` when the arena runs one (--overclock=on).
static func mount(hud: CanvasLayer, p_arena: CombatArena) -> void:
	var p_clock: Overclock = Overclock.of(p_arena)
	if p_clock == null:
		return
	var v: OverclockHud = OverclockHud.new()
	v.name = &"OverclockHud"
	v.clock = p_clock
	v.arena = p_arena
	v.position = AT
	v.size = PLATE
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(v)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, PLATE), UiTheme.INK)
	_words(Vector2(14, 22), tr("OVERCLOCK__TITLE"), UiTheme.PAPER, 1.0)
	var age: int = arena.tick - clock.turn_tick
	var flash: float = 1.0 - clampf(float(age) / FLASH_TICKS, 0.0, 1.0)
	for i: int in OverclockTuning.MAX_LEVEL:
		_pip(i, flash)
	var old: float = float(arena.tick - clock.why_tick) / WHY_TICKS
	if clock.why == &"" or old >= 1.0:
		return
	var up: bool = clock.why != Duel.HURT and clock.why != Overclock.DEATH
	var text: String = tr("OVERCLOCK__%s" % String(clock.why).to_upper())
	var tint: Color = PlayerGuardView.AMBER if up else UiTheme.PAPER
	_words(Vector2(14, 45), ("+ " if up else "- ") + text, tint, minf(1.0, 2.0 * (1.0 - old)))


func _pip(i: int, flash: float) -> void:
	var r: Rect2 = Rect2(PIPS_AT + Vector2(i * PIP_STEP, 0), PIP)
	var fill: float = 1.0 if i < clock.level() else 0.0
	if i == clock.level():
		fill = clock.charge()
	draw_rect(r, COLD)
	var hot: bool = i < clock.level()
	var tint: Color = PlayerGuardView.AMBER if hot else PlayerGuardView.AMBER.darkened(0.35)
	if flash > 0.0 and i == clock.level() - int(clock.turned > 0):
		tint = tint.lerp(UiTheme.PAPER, flash)
		r = r.grow(3.0 * flash)
		fill = maxf(fill, flash)
	draw_rect(Rect2(r.position, Vector2(r.size.x * fill, r.size.y)), tint)
	draw_rect(r.grow(1.0), UiTheme.PAPER.darkened(0.45), false, 1.0)


func _words(at: Vector2, text: String, tint: Color, alpha: float) -> void:
	var font: Font = ThemeDB.fallback_font
	var px: int = UiTheme.SMALL_PX
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(tint, alpha))
