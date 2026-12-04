class_name OverclockHeatView
extends Node2D
## Rivet running hot: from level 3 his back vents lick fire and shed embers and steam, and every
## level change breaks out over him (a hot ring and the new level, or a burst of cold steam).
## Screen px on CombatOverlays' layer, over the drawn figure. View only.

const HOT_LEVEL: int = 3
const RING_TICKS: int = 22
const WORD_TICKS: int = 75
const STEAM: Color = Color("#e9e2d6")
const AMBER: Color = PlayerGuardView.AMBER
const EMBERS: int = 9
const PUFFS: int = 5

var clock: Overclock
var arena: CombatArena
var figures: FigureTop
var still: bool = false
var _heat: float = 0.0


static func mount(overlays: CombatOverlays) -> void:
	var p_clock: Overclock = Overclock.of(overlays.arena)
	if p_clock == null:
		return
	var v: OverclockHeatView = OverclockHeatView.new()
	v.name = &"OverclockHeatView"
	v.clock = p_clock
	v.arena = overlays.arena
	v.figures = overlays.figures
	v.still = overlays.settings != null and overlays.settings.reduced_motion
	overlays.add_child(v)


func _process(_delta: float) -> void:
	var goal: float = 0.0
	if arena.rivet.alive() and clock.level() >= HOT_LEVEL:
		goal = 0.6 if clock.level() == HOT_LEVEL else 1.0
	_heat = move_toward(_heat, goal, 0.04)
	queue_redraw()


func _draw() -> void:
	var at: Vector4 = figures.locate(arena.rivet)
	if not is_finite(at.x):
		return
	var tall: float = maxf(at.w - at.y, 24.0)
	var core: Vector2 = Vector2(at.z, lerpf(at.w, at.y, 0.6))
	if _heat > 0.0:
		_vents(core, tall)
	var age: int = arena.tick - clock.turn_tick
	if age >= 0 and age < WORD_TICKS:
		_turned(core, tall, age)


func _vents(core: Vector2, tall: float) -> void:
	var back: Vector2 = -arena.rivet.facing
	var side: Vector2 = back.orthogonal()
	var now: int = 0 if still else arena.tick
	for s: float in [-1.0, 1.0]:
		var vent: Vector2 = core + back * tall * 0.16 + side * s * tall * 0.15
		var lick: float = 0.75 + 0.25 * sin(now * 0.9 + s * 1.7)
		_flame(vent, (back + Vector2(0, -0.9)).normalized(), tall * 0.34 * _heat * lick)
	for i: int in EMBERS:
		var t: float = fposmod(now / 34.0 + i * 0.37, 1.0)
		var drift: float = sin(i * 2.4 + t * 5.0) * tall * 0.2
		var p: Vector2 = core + back * tall * 0.2 + Vector2(drift, -t * tall * 0.95)
		draw_rect(Rect2(p, Vector2.ONE * 3.0), Color(AMBER, (1.0 - t) * _heat))
	for i: int in PUFFS:
		var t: float = fposmod(now / 58.0 + i * 0.2, 1.0)
		var p: Vector2 = core + back * tall * (0.2 + 0.2 * t) + Vector2(0, -t * tall * 0.8)
		draw_circle(p, tall * (0.05 + 0.1 * t), Color(STEAM, 0.3 * (1.0 - t) * _heat))


func _flame(root: Vector2, along: Vector2, length: float) -> void:
	if length < 2.0:
		return
	var half: Vector2 = along.orthogonal() * length * 0.28
	var tip: Vector2 = root + along * length
	draw_colored_polygon(PackedVector2Array([root - half, tip, root + half]), AMBER)
	var inner: Vector2 = root + along * length * 0.55
	var core: PackedVector2Array = [root - half * 0.5, inner, root + half * 0.5]
	draw_colored_polygon(core, UiTheme.PAPER)


func _turned(core: Vector2, tall: float, age: int) -> void:
	var up: bool = clock.turned > 0
	var t: float = float(age) / RING_TICKS
	if t < 1.0 and not still:
		if up:
			var r: float = tall * lerpf(0.35, 1.25, sqrt(t))
			draw_arc(core, r, 0.0, TAU, 40, Color(AMBER, 1.0 - t), lerpf(7.0, 1.0, t), true)
		else:
			for i: int in 8:
				var ray: Vector2 = Vector2.from_angle(i * TAU / 8.0)
				var p: Vector2 = core + ray * tall * lerpf(0.2, 0.75, sqrt(t))
				draw_circle(p, tall * lerpf(0.06, 0.16, t), Color(STEAM, 0.55 * (1.0 - t)))
	var text: String = tr("OVERCLOCK__UP" if up else "OVERCLOCK__DOWN")
	_word(core - Vector2(0, tall * 0.85 + age * 0.35), text.format({"level": clock.level()}), age)


func _word(at: Vector2, text: String, age: int) -> void:
	var font: Font = ThemeDB.fallback_font
	var px: int = 22 if clock.turned > 0 else 17
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var alpha: float = minf(1.0, 3.0 * (1.0 - float(age) / WORD_TICKS))
	var from: Vector2 = at - Vector2(width * 0.5, 0)
	var left: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
	draw_string_outline(font, from, text, left, -1, px, 6, Color(UiTheme.INK, alpha))
	var tint: Color = AMBER if clock.turned > 0 else STEAM
	draw_string(font, from, text, left, -1, px, Color(tint, alpha))
