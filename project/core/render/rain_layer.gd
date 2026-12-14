class_name RainLayer
extends CanvasLayer
## n39 gfx: the rain of `--sky-n39=rain` (assets/shaders/rain_ink.gdshader): one full-screen rect on
## the `light` canvas above the lights, so the drops fall in front of the lit page and under the
## HUD. Time is the sim tick (step(tick)), never a frame delta: a replayed or filmed run rains the
## same. Only mounted when SkyN39.raining().

const SHADER: String = "res://assets/shaders/rain_ink.gdshader"
## Above the `lights` band (100) of the light canvas.
const Z_ABOVE_LIGHTS: int = 50
## n40 gfx: the share of rain slots that carry a drop, and the paper family's ink (n39: 0.22, 0.5).
const DENSITY_N40: float = 0.3
const PAPER_K_N40: float = 0.62

## n40 gfx: rain setting in (RainFall), stepped here on the tick; null once full or never.
var fall: RainFall = null
var _mat: ShaderMaterial = ShaderMaterial.new()


## The layer under `parent`, or null when it does not rain.
static func mount(parent: Node) -> RainLayer:
	if not SkyN39.raining():
		return null
	return mount_now(parent)


## n40 gfx: the layer under `parent` whatever the sky says (a place where rain sets in mid-run:
## RainFall ramps its amount); null without the shader.
static func mount_now(parent: Node) -> RainLayer:
	if not ResourceLoader.exists(SHADER):
		return null
	var r: RainLayer = RainLayer.new()
	r._build()
	parent.add_child(r)
	return r


func _build() -> void:
	layer = RenderLayers.canvas(&"light")
	var rect: ColorRect = ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.z_index = RenderLayers.z(&"lights") + Z_ABOVE_LIGHTS
	_mat.shader = load(SHADER)
	_mat.set_shader_parameter(&"grime_tex", GrimeLattice.texture())
	var ink: Color = PaletteTokens.shared().color(&"ink")
	var paper: Color = PaletteTokens.shared().color(&"paper")
	_mat.set_shader_parameter(&"ink_tone", Vector3(ink.r, ink.g, ink.b))
	_mat.set_shader_parameter(&"paper_tone", Vector3(paper.r, paper.g, paper.b))
	if LookN40.on():  # n40 gfx: a rain a player reads as rain at a glance (more strokes, paper bolder)
		_mat.set_shader_parameter(&"density", DENSITY_N40)
		_mat.set_shader_parameter(&"paper_k", PAPER_K_N40)
	rect.material = _mat
	add_child(rect)


## Once a frame: the rain at sim tick `tick`, locked sideways to `world_px`.
func step(tick: int, world_px: Vector2) -> void:
	_mat.set_shader_parameter(&"t", seconds(tick))
	if StreetWear.live != null:  # n40 gfx: the street's drop rings on the same clock
		StreetWear.live.set_rain_clock(seconds(tick))
	_mat.set_shader_parameter(&"world_px", world_px)
	if fall != null and fall.advance(tick):
		fall = null


## n40 gfx: how much of the rain falls, 0..1 (RainFall's ramp).
func set_amount(a: float) -> void:
	_mat.set_shader_parameter(&"amount", clampf(a, 0.0, 1.0))


## Shader time for a tick, wrapped so a long session keeps float precision (the pattern repeats).
static func seconds(tick: int) -> float:
	return float(tick % 216000) * SimClock.TICK_DT
