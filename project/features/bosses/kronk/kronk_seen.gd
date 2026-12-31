class_name KronkSeen
extends Node
## n45 (`--kronk-seen-n45`, render only): Rivet and Kronk are two things. Kronk's body, crane and
## claw print in soot with their hazard stripes and lamps as painted (kronk_seen.gdshader), the
## magnet is the bright thing on him, and his scrap is dull iron while it only orbits or lies
## about: as the hurl gathers it a chunk goes the magnet's pale steel, and flies so. Bronze is
## Rivet's alone.
## Scrap needs its own material, so it is drawn on layers of its own at the depths it had.

const FLAG: String = "--kronk-seen-n45"
const SHADER: String = "res://features/bosses/kronk/kronk_seen.gdshader"
## The body's soot, and the same under the brace (BossBraceSkin darkens the whole body: on soot
## that would only be blacker, so the paint goes to bare cold iron) and at a glance's ring.
const BODY: Dictionary[StringName, float] = {&"lum_k": 0.5, &"rust": 0.62}
const BRACED: Vector2 = Vector2(1.0, 0.1)
const RUNG: Vector2 = Vector2(0.6, 0.1)
## The scrap: a dull grey near the floor's own, its stripes dulled with it.
const SCRAP: Dictionary[StringName, float] = {
	&"lum_k": 0.62, &"rust": 0.3, &"stripes": 0.0, &"edge": 0.0
}
## The magnet: pale worn steel, its stripes as painted; what it throws is as pale, less rusty.
const STEEL: Dictionary[StringName, float] = {
	&"lum_k": 1.25, &"rust": 0.32, &"warm_lo": 0.34, &"warm_hi": 0.46, &"edge": 0.0
}
const FLUNG: Dictionary[StringName, float] = {&"lum_k": 1.3, &"rust": 0.14, &"edge": 0.0}
## The code-drawn iron (claw arm, pivots, chain) in the soot's own tones.
const ARM: Color = Color("#3F3530")
const PIN: Color = Color("#322D2C")

## A test or a dev scene pins the answer here: 1 on, 0 off, -1 = read the launch flags.
static var forced: int = -1

var view: KronkBodyView = null
var body: ShaderMaterial = null
var soot: ShaderMaterial = null
var dull: ShaderMaterial = null
var steel: ShaderMaterial = null
var flung: ShaderMaterial = null
## What each layer prints with (a dev scene swaps them).
var paints: Array[Material] = []
var layers: Array[Node2D] = []
## n45 --kronk-scrap-n45: scrap and paint give way to Rivet. Null with it off.
var way: KronkGiveWay = null


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


## Dresses `to` (its body, `ground` and `air` layers); null and nothing touched when off.
static func attach(to: KronkBodyView, ground: Node2D, air: Node2D) -> KronkSeen:
	if not on():
		return null
	var s: KronkSeen = KronkSeen.new()
	s.name = &"kronk_seen"
	s.view = to
	to.paint.soot()
	s.body = _paint(BODY)
	s.soot = _paint(BODY)
	s.dull = _paint(SCRAP)
	s.steel = _paint(STEEL)
	s.flung = _paint(FLUNG)
	to.material = s.body
	ground.material = s.soot
	air.material = s.soot
	s._layer(ground, s.dull, s._draw_low)
	s.layers[0].show_behind_parent = true
	s._layer(ground, s.dull, s._draw_far)
	s._layer(ground, s.flung, s._draw_far_hot)
	s._layer(air, s.steel, s._draw_magnet)
	s._layer(air, s.soot, s._draw_claw)
	s._layer(air, s.dull, s._draw_near)
	s._layer(air, s.flung, s._draw_near_hot)
	s.way = KronkGiveWay.attach(s, ground)
	to.add_child(s)
	return s


static func _paint(values: Dictionary[StringName, float]) -> ShaderMaterial:
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = load(SHADER)
	for key: StringName in values:
		m.set_shader_parameter(key, values[key])
	return m


func _layer(under: Node2D, paint: Material, draw: Callable) -> void:
	var n: Node2D = Node2D.new()
	n.material = paint
	under.add_child(n)
	var err: Error = n.draw.connect(draw.bind(n))
	assert(err == OK)
	layers.append(n)
	paints.append(paint)


func _process(_delta: float) -> void:
	if way != null and _ready_to_draw():
		way.step()
	for n: Node2D in layers:
		n.queue_redraw()
	if view != null:
		var now: Vector2 = paint_for(view.self_modulate.r)
		body.set_shader_parameter(&"lum_k", now.x)
		body.set_shader_parameter(&"rust", now.y)


## The body's lum_k and rust while BossBraceSkin multiplies it by `skin` (1 = no brace).
static func paint_for(skin: float) -> Vector2:
	var free: Vector2 = Vector2(BODY[&"lum_k"], BODY[&"rust"])
	if skin > 1.0:
		return free.lerp(RUNG, clampf(inverse_lerp(1.0, BossBraceSkin.RING.r, skin), 0.0, 1.0))
	var iron: float = BossBraceSkin.tint(1.0, 0.0).r
	return free.lerp(BRACED, clampf(inverse_lerp(1.0, iron, skin), 0.0, 1.0))


func _ready_to_draw() -> bool:
	return view != null and view.fight != null and view.moves() != null


## The heaps and the plates on the yard, under everything of his.
func _draw_low(ci: Node2D) -> void:
	if _ready_to_draw():
		view.paint.heaps(ci, view.moves().solids())
		view.plates.draw(ci, view.fight.now(), KronkDraw.PX, false)


func _draw_far(ci: Node2D) -> void:
	if _ready_to_draw():
		KronkRing.draw(ci, view.fight, view.moves().halo, true, _shares())


func _draw_far_hot(ci: Node2D) -> void:
	if _ready_to_draw():
		KronkRing.draw_hot(ci, view.fight, view.moves().halo, true)


func _draw_magnet(ci: Node2D) -> void:
	if _ready_to_draw():
		view.paint.magnet(ci, view.fight, view.sway)


func _draw_claw(ci: Node2D) -> void:
	if _ready_to_draw():
		view.paint.claw(ci, view.fight, view.sway)


func _draw_near(ci: Node2D) -> void:
	if _ready_to_draw():
		KronkRing.draw(ci, view.fight, view.moves().halo, false, _shares())


func _shares() -> PackedFloat32Array:
	return way.over if way != null else PackedFloat32Array()


func _draw_near_hot(ci: Node2D) -> void:
	if _ready_to_draw():
		KronkRing.draw_hot(ci, view.fight, view.moves().halo, false)
		KronkRing.hurled(ci, view.fight, view.moves().halo)
