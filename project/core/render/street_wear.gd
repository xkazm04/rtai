class_name StreetWear
extends Control
## n39 gfx: the street's wear as a print layer (assets/shaders/street_wear.gdshader). It reads the
## printed world frame, finds the flat charcoal field (the road, the arena floor) by tone and a
## flatness test, and draws what the poster's asphalt has and the game's did not: cracks, repair
## patches, tyre arcs, oil blots, puddles, grit. Anchored in world metres through the canvas
## transform (stable under any zoom or tilt), drawn in ink and paper only (the colour law cannot
## move), under the actors (nothing a fight needs is covered). Only mounted when LookN39.on().

const SHADER: String = "res://assets/shaders/street_wear.gdshader"
const GRIME_FROM_PPM: float = 16.0
const GRIME_FULL_PPM: float = 44.0
## The road's multiply (round 2): a slightly cool charcoal. Rivet and most machines are warm
## (orange-brown to olive); round 1's warm road moved the ground into their hue.
const ROAD_TINT: Vector3 = Vector3(0.97, 1.0, 1.05)
## The wear shader's wake arrays (points per tyre track).
const WAKE_MAX: int = 12
## n40 gfx: the most foot splashes the print carries (FootSplash).
const SPLASH_MAX: int = 16
## n40 gfx: the streaks' strength per unit of wetness (the rain's 0.55 gives about 0.8).
const STREAK_PER_WET: float = 1.5

## The mounted layer (one host draws at a time), or null: LightLayer hands it its lights.
static var live: StreetWear = null
## The share of the street under water, 0..1 (a rain look raises it; every layer reads it).
static var wet: float = 0.0
## n40 gfx: how hard it rains, 0..1, while a place's rain sets in (RainFall); -1 = the sky's answer.
static var rain_amt: float = -1.0

## How many lights the ground print carries this tick.
var lights: int = 0
## How many wake points per tyre track it carries.
var wake: int = 0
var _mat: ShaderMaterial = ShaderMaterial.new()
## The grade material that follows this layer's lights and world lock (set_lights), or null.
var _grade: ShaderMaterial = null


## The layer under `parent` (a host's print CanvasLayer), or null when the look is off.
static func mount(parent: Node) -> StreetWear:
	if not LookN39.on() or not ResourceLoader.exists(SHADER):
		return null
	wet = SkyN39.wet_of(SkyN39.id())
	rain_amt = -1.0
	var s: StreetWear = StreetWear.new()
	s._build()
	parent.add_child(s)
	return s


## As LookOverlay.create: sized and filled before it enters the tree.
func _build() -> void:
	z_index = RenderLayers.z(&"print_overlay")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var copy: BackBufferCopy = BackBufferCopy.new()
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(copy)
	var rect: ColorRect = ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mat.shader = load(SHADER)
	_mat.set_shader_parameter(&"grime_tex", GrimeLattice.texture())
	var ink: Color = PaletteTokens.shared().color(&"ink")
	var paper: Color = PaletteTokens.shared().color(&"paper")
	_mat.set_shader_parameter(&"ink_tone", Vector3(ink.r, ink.g, ink.b))
	_mat.set_shader_parameter(&"paper_tone", Vector3(paper.r, paper.g, paper.b))
	_mat.set_shader_parameter(&"road_tint", ROAD_TINT)
	_mat.set_shader_parameter(&"n40", 1.0 if LookN40.on() else 0.0)  # n40 gfx: wet reflections
	_mat.set_shader_parameter(&"ink_keep", 1.0 if LightN43.on() else 0.0)  # n43 light
	rect.material = _mat
	add_child(rect)


func _ready() -> void:
	live = self
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_pre_draw.connect(_lock)


func _exit_tree() -> void:
	if live == self:
		live = null
	if RenderingServer.frame_pre_draw.is_connected(_lock):
		RenderingServer.frame_pre_draw.disconnect(_lock)


## Just before the frame draws: the world lock for the camera as it stands now.
func _lock() -> void:
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var fc: Transform2D = vp.get_final_transform() * vp.canvas_transform
	var inv: Transform2D = fc.affine_inverse()
	var streak: float = streak_on()
	for m: ShaderMaterial in [_mat, _grade]:
		if m != null:
			m.set_shader_parameter(&"streak_on", streak)
			m.set_shader_parameter(&"inv_x", inv.x)
			m.set_shader_parameter(&"inv_y", inv.y)
			m.set_shader_parameter(&"world_px", lock_px(fc))
	var ppm: float = px_per_m(inv)
	_mat.set_shader_parameter(&"px_per_m", ppm)
	_mat.set_shader_parameter(&"grime_amt", grime_at(ppm))
	_mat.set_shader_parameter(&"wet", clampf(wet, 0.0, 1.0))
	_mat.set_shader_parameter(&"rain", rain_now())


## n40 gfx: how strongly the lights mirror on the soaked street (0 dry, or the n40 look off).
static func streak_on() -> float:
	if not LookN40.on():
		return 0.0
	return clampf(wet * STREAK_PER_WET, 0.0, 1.0)


## How hard it rains on the street print now: a place's ramp, else 1 under a rain sky, else 0.
static func rain_now() -> float:
	if rain_amt >= 0.0:
		return clampf(rain_amt, 0.0, 1.0)
	return 1.0 if SkyN39.raining() else 0.0


## The lights printed into the ground this tick (GroundLight.rows: a, b, c per light). `grade`
## (LightLayer's grade material) gets the same rows and, each frame, the same world lock, so the
## time-of-day grade lifts inside exactly the shapes drawn on the ground.
func set_lights(rows: Array[PackedVector4Array], grade: ShaderMaterial = null) -> void:
	lights = rows[0].size()
	_grade = grade
	var full: Array[PackedVector4Array] = []
	if lights > 0:
		full = GroundLight.padded(rows)
	for m: ShaderMaterial in [_mat, grade]:
		if m == null:
			continue
		m.set_shader_parameter(&"light_n", lights)
		if lights > 0:
			m.set_shader_parameter(&"light_a", full[0])
			m.set_shader_parameter(&"light_b", full[1])
			m.set_shader_parameter(&"light_c", full[2])


## n40 gfx: the drop rings' clock (RainLayer.seconds of the sim tick; read only under the n40 look).
func set_rain_clock(seconds: float) -> void:
	_mat.set_shader_parameter(&"rain_t", seconds)


## n40 gfx: the foot splashes on the wet road (FootSplash.rows_now: x m, y m, age 0..1, 0).
func set_splash(rows: PackedVector4Array) -> void:
	_mat.set_shader_parameter(&"splash_n", mini(rows.size(), SPLASH_MAX))
	if rows.is_empty():
		return
	var full: PackedVector4Array = rows.duplicate()
	@warning_ignore("return_value_discarded")
	full.resize(SPLASH_MAX)
	_mat.set_shader_parameter(&"splash", full)


## The driven car's wake in the rain: its two rear tyres' recent track, WAKE_MAX points each as
## (x m, y m, fade 1..0, 0), oldest first; two empty arrays clear it.
func set_wake(left: PackedVector4Array, right: PackedVector4Array) -> void:
	wake = mini(left.size(), right.size())
	_mat.set_shader_parameter(&"wake_n", wake)
	if wake < 2:
		return
	var l: PackedVector4Array = left.duplicate()
	var r: PackedVector4Array = right.duplicate()
	@warning_ignore("return_value_discarded")
	l.resize(WAKE_MAX)
	@warning_ignore("return_value_discarded")
	r.resize(WAKE_MAX)
	_mat.set_shader_parameter(&"wake_l", l)
	_mat.set_shader_parameter(&"wake_r", r)


## The pavement dirt's share at `ppm` render px per metre: about 0.6 at the 32 px/m gameplay zoom,
## all of it from GRIME_FULL_PPM up (quest 1 and the arena at 48 px/m), none far out. Round 1 gated
## it off at 32 px/m after a +1 ms frame on the city riot; that run also carried a flag read per
## rig per frame, which was the CPU cost. Round 2, dirt on at 32 px/m, three pairs on a busy
## machine: GPU 0.30 -> 0.34 ms (inside the spread), and the gauntlet's pavement has the poster's
## dirty joints instead of clean tiles.
static func grime_at(ppm: float) -> float:
	return smoothstep(GRIME_FROM_PPM, GRIME_FULL_PPM, ppm)


## The print shaders' lock under `fc` (world canvas -> fragment): FRAGCOORD + this is the world
## point in screen px, and `fc`'s inverse basis turns that into world px.
static func lock_px(fc: Transform2D) -> Vector2:
	return -fc.origin


## The world px of fragment `frag` under `fc` (what the shader computes).
static func world_of(frag: Vector2, fc: Transform2D) -> Vector2:
	return fc.affine_inverse().basis_xform(frag + lock_px(fc))


## Render px per world metre along x under `inv` (line widths and the flatness radius).
static func px_per_m(inv: Transform2D) -> float:
	return FxPool.PX_PER_M / maxf(inv.x.length(), 0.0001)
