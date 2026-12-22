class_name LampShadows
extends Node2D
## n43 light (`--light-n43`): on a lamp-lit page (dusk, rain, a boss room; never by day) the bodies
## best lit in view throw their own drawn silhouette on the ground away from the
## strongest light at their feet (LightCast: lamps, shop fans, headlights, fires, shots), hatched
## like every other ground shadow (lamp_shadow.gdshader). The shadows swing as people walk past a
## lamp and as a car drives past them. At most LightCast.max_bodies bodies, one light and one
## textured strip each, on one shared material: no viewport, no pass. Render only.

const SHADER: String = "res://assets/shaders/lamp_shadow.gdshader"
## Sim ticks between two walks of the actor layer for new bodies.
const LOOK_EVERY: int = 12
## A body this far outside the view (m) still throws into it.
const EDGE_M: float = 3.0
## A light half as strong as at its foot still throws full ink (print has no half tones).
const INK_GAIN: float = 1.9


## One body's shadow as drawn now.
class Held:
	extends RefCounted
	var key: int = -1
	var k: float = 0.0
	var dir: Vector2 = Vector2.DOWN
	var len_k: float = 0.0
	var seen: int = -1


static var _mat: ShaderMaterial = null

var cast: LightCast = LightCast.shipped()
## Bodies that throw a shadow this frame (tests and the journal's counts read it).
var thrown: int = 0
## Bodies no walk of the layer can find (a boss drawn by hand): BossRoom adds and moves them.
var extra: Array[LampShadowBody] = []
var _layer: Node = null
var _lights: LightLayer = null
var _bodies: Array[LampShadowBody] = []
var _held: Dictionary[int, Held] = {}
var _looked: int = -LOOK_EVERY
var _tick: int = -1
var _drawn: Array[LampShadowBody] = []


## The hook (RigCastShadows.attach): the shadows on the actor `layer`; nothing with the flag off.
static func attach(layer: Node) -> void:
	if not LightN43.on():
		return
	var s: LampShadows = LampShadows.new()
	s._layer = layer
	s.z_index = RenderLayers.z(&"actors") - 3 + RigDepthSort.ground_dz()
	s.process_priority = 101  # after the rigs and the depth sort have posed this frame
	s.material = shared_material()
	layer.add_child(s)


## The shadows on actor `layer`, or null (the flag off).
static func on_layer(layer: Node) -> LampShadows:
	for c: Node in layer.get_children():
		if c is LampShadows:
			return c as LampShadows
	return null


static func shared_material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load(SHADER)
		_mat.set_shader_parameter(&"grime_tex", GrimeLattice.texture())
	return _mat


## The view's light layer: both hosts (PrintStage, CityView) hold it beside the actor layer.
static func lights_beside(layer: Node) -> LightLayer:
	for c: Node in layer.get_parent().get_children():
		if c is LightLayer:
			return c as LightLayer
	return null


func _process(_delta: float) -> void:
	if _lights == null:
		_lights = lights_beside(_layer)
	var lights: LightLayer = _lights
	if lights == null or lights.grade == SkyN39.DAY:
		if visible:
			hide()
			_held.clear()
		return
	show()
	var tick: int = lights.last_tick
	if absi(tick - _looked) >= LOOK_EVERY:
		_looked = tick
		_bodies = LampShadowBody.collect(_layer)
		_bodies.append_array(extra)
	if tick != _tick:
		_step(lights, tick, maxi(tick - _tick, 1) if _tick >= 0 else 1)
		_tick = tick
	queue_redraw()


## One tick: the nearest bodies pick their lamp and their shadows ease toward it.
func _step(lights: LightLayer, tick: int, ticks: int) -> void:
	var lamps: Array[LightCast.Lamp] = cast.lamps(lights.pool, lights.kinds, tick)
	for b: LampShadowBody in _in_view():
		var id: int = b.id
		if not _held.has(id):
			_held[id] = Held.new()
		var h: Held = _held[id]
		h.seen = tick
		var at: Vector2 = b.feet_m()
		_ease(h, cast.pick(lamps, at, h.key), at, ticks)
	for id: int in _held.keys():
		if _held[id].seen != tick:
			@warning_ignore("return_value_discarded")
			_held.erase(id)
	_drawn = _boldest()


## `h` toward the shadow `lamp` throws from `p`: another lamp first lets the old shadow go.
func _ease(h: Held, lamp: LightCast.Lamp, p: Vector2, ticks: int) -> void:
	var by: float = float(ticks) / cast.ease_ticks
	if lamp == null or (lamp.key != h.key and h.k > 0.05 and not lamp.timed):
		h.k = maxf(h.k - by, 0.0)
		if h.k <= 0.0:
			h.key = -1
		return
	var want: float = lamp.strength(p)
	h.k = want if lamp.timed else move_toward(h.k, want, by)
	h.key = lamp.key
	var away: Vector2 = p - lamp.at
	h.dir = away.normalized() if away.length_squared() > 0.0001 else h.dir
	h.len_k = cast.length_k(away.length(), lamp.height)


## The standing bodies in or just outside the view.
func _in_view() -> Array[LampShadowBody]:
	var inv: Transform2D = get_viewport().get_canvas_transform().affine_inverse()
	var view: Rect2 = inv * get_viewport_rect()
	view = view.grow(EDGE_M * SimConst.PX_PER_M)
	return _bodies.filter(
		func(b: LampShadowBody) -> bool: return b.stands() and view.has_point(b.feet())
	)


## The max_bodies boldest shadows of this tick.
func _boldest() -> Array[LampShadowBody]:
	var out: Array[LampShadowBody] = _bodies.filter(
		func(b: LampShadowBody) -> bool: return _held.has(b.id) and _held[b.id].k > 0.02
	)
	if out.size() > cast.max_bodies:
		out.sort_custom(
			func(a: LampShadowBody, b: LampShadowBody) -> bool: return _held[a.id].k > _held[b.id].k
		)
	return out.slice(0, cast.max_bodies)


## 1 on the ground, 0 balled up in a roll or half a body's height in the air: there the contact
## shadow under him says where he is, and a thrown figure would lie apart from him.
static func grounded(body: Node2D) -> float:
	var rig: CutRig = body as CutRig
	if rig == null:
		return 1.0
	var lift: float = rig.get_meta(RigCastShadows.CAST_LIFT, 0.0)
	var up: float = absf(lift) / maxf(RigCastShadows.hip_px(rig), 1.0)
	return (1.0 - smoothstep(0.15, 0.5, rig.c_tuck)) * (1.0 - smoothstep(0.35, 1.0, up))


func _draw() -> void:
	thrown = 0
	for b: LampShadowBody in _drawn:
		var h: Held = _held.get(b.id)
		if h != null and h.k > 0.02 and b.stands():
			b.throw_on(self, h.dir, h.len_k, minf(h.k * INK_GAIN, 1.0) * grounded(b.node))
			thrown += 1
