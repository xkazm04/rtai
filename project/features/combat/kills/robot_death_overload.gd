class_name RobotDeathOverload
extends RobotDeathFx
## n36 routes2 W2 `robot_overloaded`: the war machine's own electric death (robot_deaths.json
## bosses.war_machine.deaths.electric; the boss is never shut down). Live current crawls over the
## frame (ElectricArc strokes whose ends wander up and across the body) while it shudders and its
## cockpit lights fail one by one (robot_overload.gdshader on the card copy); then a last surge: a
## flash on the core, every lamp flares, the arcs leap from the core to the street and sparks
## fountain up; it sags on its legs, darkens, and smokes from its stacks with a dying spark now and
## then. Colours are the shipped electric look (ElectricArc: cream core, amber halo), no red.

const SHADER: Shader = preload("res://features/combat/kills/robot_overload.gdshader")
## Arcs crawl until the surge; each light fails at its own tick inside LIGHTS.
const ARCS: int = 3
const LIGHTS: Vector2i = Vector2i(8, 48)
const SURGE: int = 56
const FLARE_TICKS: int = 4
const LEAP_TICKS: int = 10
const SAG: Vector2i = Vector2i(62, 100)
const SMOKE_AT: int = 64
const EMBER_GAP: int = 29
const EMBERS_UNTIL: int = 240

var current: ElectricArc = null
var lamps: Array[ShaderMaterial] = []


func build() -> void:
	current = ElectricArc.new(victim_id, still, ppm)
	over_art.pale = 0.8
	for n: Node in body.find_children("*", "Sprite2D", true, false):
		var spr: Sprite2D = n as Sprite2D
		if spr.texture == null or spr.material != null:
			continue  # the louvres' additive glow keeps its own blend
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = SHADER
		var size: Vector2 = Vector2(1.0 / spr.hframes, 1.0 / spr.vframes)
		m.set_shader_parameter(&"cell", Rect2(Vector2(spr.frame_coords) * size, size))
		m.set_shader_parameter(&"cell_px", spr.texture.get_size() * size)
		m.set_shader_parameter(&"fail_from", float(LIGHTS.x))
		m.set_shader_parameter(&"fail_to", float(LIGHTS.y))
		m.set_shader_parameter(&"still", still)
		spr.material = m
		lamps.append(m)


func pose(a: int) -> void:
	var sag: float = ease_out(span(a, SAG.x, SAG.y))
	lay(-0.1 * sag, lerpf(1.0, 0.8, sag))
	pivot.position.x += shudder(a)
	var jolt: float = 1.0 - span(a, SURGE, SURGE + 6) if a >= SURGE else 0.0
	pivot.scale.y *= 1.0 + 0.04 * jolt
	var flare: float = 1.0 if a >= SURGE and a < SURGE + FLARE_TICKS else 0.0
	for m: ShaderMaterial in lamps:
		m.set_shader_parameter(&"age", float(a))
		m.set_shader_parameter(&"flare", flare)
		m.set_shader_parameter(&"dim", 0.28 * sag)


func paint_under(a: int) -> void:
	if a < SURGE:
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, scorch_px(a), Color(RobotDeathArt.SOOT, 0.45))
	draw_set_transform(Vector2.ZERO)


func paint_over(a: int) -> void:
	var core: Vector2 = on_body(0.5)
	if a < SURGE:
		for i: int in ARCS:
			if RobotDeathArt.hash01(victim_id + i, a / 4) > 0.2 or still:
				_arc(crawl(i, a), i)
		return
	var b: int = a - SURGE
	over_art.flash(core, b, 10, 1.4)
	over_art.sparks(core, Vector2.UP, b, 14, 2.8)
	if leaping(a):
		for i: int in 6:
			var foot: Vector2 = Vector2.RIGHT.rotated(TAU * (i + 0.3) / 6.0) * 1.7 * ppm
			_arc([core, core.lerp(foot * Vector2(1.0, 0.5), 0.6), foot * Vector2(1.0, 0.5)], 4 + i)
	if a >= SMOKE_AT:
		for k: int in 2:
			over_art.smoke(on_body(0.95, -0.35 + 0.3 * k), a - SMOKE_AT, 5, 0.2, 70)
	if ember_age(a) >= 0:
		var n: int = (a - SURGE) / EMBER_GAP
		var at: Vector2 = on_body(0.3 + 0.5 * art.rnd(n), art.rnd(n + 9) - 0.5)
		over_art.sparks(at, Vector2.UP, ember_age(a), 4, 1.8)


## The shudder while the current crawls (px across), growing toward the surge; none after it.
func shudder(a: int) -> float:
	if still or a < 0 or a >= SURGE:
		return 0.0
	return sin(a * 2.9) * 0.018 * ppm * (0.5 + 0.5 * span(a, 0, SURGE))


## True while the surge's arcs leap from the core to the street.
func leaping(a: int) -> bool:
	return a >= SURGE and a < SURGE + LEAP_TICKS


## The scorch the surge leaves (px radius): grows over 8 ticks from the surge to 1.2 m.
func scorch_px(a: int) -> float:
	return 1.2 * span(a, SURGE, SURGE + 8) * ppm if a >= SURGE else 0.0


## The age of the dying spark now (ticks into its EMBER_GAP cycle), or -1 outside the embers.
func ember_age(a: int) -> int:
	if a < SURGE or a >= EMBERS_UNTIL:
		return -1
	return (a - SURGE) % EMBER_GAP


## Arc `i`'s path at tick `a` (px): its ends wander up and across the body, a kink between.
func crawl(i: int, a: int) -> PackedVector2Array:
	var u: float = 0.25 + 0.6 * fposmod(art.rnd(i) + a * 0.011 * (1.0 + 0.4 * i), 1.0)
	var x: float = sin(a * 0.07 + i * 2.1) * 0.8
	var from: Vector2 = on_body(u, x)
	var to: Vector2 = on_body(maxf(u - 0.22 - 0.15 * art.rnd(i + 3), 0.1), -x * 0.6)
	var mid: Vector2 = from.lerp(to, 0.5) + Vector2(0.12 * ppm * (art.rnd(i + 5) - 0.5), 0.0)
	return PackedVector2Array([from, mid, to])


## One ElectricArc stroke along `points` (px) in the over layer (the arc draws in metres).
func _arc(points: PackedVector2Array, slot: int) -> void:
	var m: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in points:
		@warning_ignore("return_value_discarded")
		m.append(p / ppm)
	over.draw_set_transform(Vector2.ZERO, 0.0, Vector2(ppm, ppm))
	current.draw(over, m, arena.tick if arena != null else born, slot)
	over.draw_set_transform(Vector2.ZERO)
