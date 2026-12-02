class_name HitTone
extends TextureRect
## n36 hudfx: Rivet hurt tints the screen's edges red (the owner's ask: the one exception to "red
## is blood only"; the blood's own red). A radial vignette, clear over the middle CLEAR_K of the
## screen, that rises over RISE_TICKS and fades over FADE_TICKS (about 0.35 s); its strength
## grows with the share of Rivet's hp the hit took, from MIN_PEAK to MAX_PEAK (capped so the
## fight stays readable). A hit during the fade restarts it at the stronger of the two. Screen
## px on CombatOverlays' layer; ticks are the stage's. Render only.

const RED: Color = Color(0.64, 0.02, 0.035)
const RISE_TICKS: int = 2
const FADE_TICKS: int = 21
const MIN_PEAK: float = 0.22
const MAX_PEAK: float = 0.55
## Peak per share of max hp lost: a tenth of his hp reads at about 0.37.
const PEAK_PER_HP: float = 1.5
## The clear middle of the vignette (gradient offset where the red starts).
const CLEAR_K: float = 0.5

var peak: float = 0.0
var hit_tick: int = -1000
var tick_of: Callable = func() -> int: return 0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	texture = vignette()
	modulate.a = 0.0


## The peak tone of a hit that took `amount` of `max_hp`.
static func peak_of(amount: float, max_hp: float) -> float:
	var share: float = amount / maxf(max_hp, 0.001)
	return clampf(MIN_PEAK + PEAK_PER_HP * share, MIN_PEAK, MAX_PEAK)


## The tone `ticks` after a hit of `p_peak`: up over RISE_TICKS, then out over FADE_TICKS.
static func alpha_at(p_peak: float, ticks: int) -> float:
	if ticks < 0 or ticks >= RISE_TICKS + FADE_TICKS:
		return 0.0
	if ticks < RISE_TICKS:
		return p_peak * float(ticks + 1) / float(RISE_TICKS + 1)
	var t: float = float(ticks - RISE_TICKS) / float(FADE_TICKS)
	return p_peak * (1.0 - t) * (1.0 - t)


## A hit that took `amount` of Rivet's `max_hp`.
func hit(amount: float, max_hp: float) -> void:
	var now: int = tick_of.call()
	peak = maxf(peak_of(amount, max_hp), alpha_at(peak, now - hit_tick))
	hit_tick = now


## The edge vignette: clear inside CLEAR_K of the half-diagonal, RED at the corners.
static func vignette() -> GradientTexture2D:
	var g: Gradient = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, CLEAR_K, 0.82, 1.0])
	g.colors = PackedColorArray([Color(RED, 0.0), Color(RED, 0.0), Color(RED, 0.55), RED])
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 1.0)
	tex.width = 256
	tex.height = 256
	return tex


func _process(_delta: float) -> void:
	var now: int = tick_of.call()
	modulate.a = alpha_at(peak, now - hit_tick)
