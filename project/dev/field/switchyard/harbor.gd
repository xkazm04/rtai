class_name YardHarbor
extends YardPaint
## Three depth planes. The skylight gives way to the burning roofline
## in the last stretch. Distance drives parallax even on a reversal.

const FIRE: Texture2D = preload("fire.png")
const INSIDE: Texture2D = preload("interior.png")
var fracture := -1
var _broken: Dictionary[int,int] = {}
var _travel: float
var _matte := Sprite2D.new()
var _heat := ShaderMaterial.new()
var _clock: float
var _calm: bool
var _ash := YardPaint.new()
var _pool := ShaderMaterial.new()


func _ready() -> void:
	_matte.texture = FIRE
	_matte.centered = false
	_matte.show_behind_parent = true
	_matte.scale = Vector2(1730., 816.) / FIRE.get_size()
	_heat.shader = preload("haze.gdshader")
	_heat.set_shader_parameter(&"foundry", INSIDE)
	_matte.material = _heat
	add_child(_matte)
	var pool := ColorRect.new()
	pool.position = Vector2(0., 572.)
	pool.size = Vector2(1280., 228.)
	pool.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pool.shader = preload("water.gdshader")
	pool.material = _pool
	add_child(pool)


func foreground(parent: Node2D) -> void:
	@warning_ignore("return_value_discarded")
	_ash.draw.connect(_cinders)
	parent.add_child(_ash)


func update(dist: float, span: float, tick: int) -> void:
	_calm = PlayerSettings.shared().reduced_motion
	_travel = dist
	for id: int in [3, 6, 9, 12]:
		if not _broken.has(id) and _chain_x(id) < 965.:
			_broken[id] = tick
			fracture = tick
	var u := clampf(dist / span, 0., 1.)
	_clock = tick / 60.
	var heat := _clock * (.2 if _calm else 1.)
	_matte.position = Vector2(-448. * u, -8.)
	_heat.set_shader_parameter(&"clock", heat)
	_heat.set_shader_parameter(&"course", u)
	_pool.set_shader_parameter(&"shift", dist * .317)
	_pool.set_shader_parameter(&"clock", heat)
	_ash.queue_redraw()
	queue_redraw()


func _chain_x(id: int) -> float:
	return 405. + id * 624. - _travel * .302


func _draw() -> void:
	_girders()
	for i: int in 15:
		var x := _chain_x(i)
		if x < -218. or x > 1450.:
			continue
		var falling := _broken.has(i) and not _calm
		var age := _clock - _broken[i] / 60. if falling else 0.
		_boiler(i, x, age)
		if age > .83 and age < 1.77:
			_shower(Vector2(x, 680.), (age - .83) / .94)
	if not _calm:
		_wind()


## The second set of chains tears out in stages. The loose stub swings
## back over empty air while the kiln continues into the waste channel.
func _boiler(i: int, x: float, age: float) -> void:
	var sway := sin(_clock * 1.53 + i * 7.23)
	var dy := 137. + 59. * cos(i * 6.93)
	var spin := .012 + (.0 if _calm else sway * .079)
	draw_set_transform(Vector2(x, -49.), spin + .54 * sin(age * 7.9) * exp(-age * 1.6))
	var span := 199. + 28. * cos(i)
	for side: float in [-1., 1.]:
		var hang := dy if age <= 0. else 76.
		beam(Vector2(side * 2., 0.), Vector2(side * 2., hang), SIDE, 3.)
	if i % 2 == 0:
		art(STEEL, KILN, Vector2(116., dy - 61.), Vector2(93., 170.), Color("946d62"))
	draw_set_transform(Vector2.ZERO)
	if age > 1.13:
		return
	var spot := Vector2(x, -49.) + Vector2(0., dy).rotated(spin)
	spot.y += 768. * age * age
	draw_set_transform(spot, spin + age * 1.41)
	var r := Vector2(span * .66, span)
	var tint := Color("b18c7c") if age <= 0. else Color("754a44")
	art(STEEL, KILN, Vector2.ZERO, r, tint)
	glow(Vector2(0., span * .17), Vector2(69., 52.), Color(OJ, .29 + .083 * sway))
	draw_set_transform(Vector2.ZERO)


func _shower(p: Vector2, u: float) -> void:
	glow(p, Vector2(267., 248.), Color(OJ, sin(u * PI) * .7))
	for i: int in 51:
		var v := Vector2(cos(i) * 217., -271. - 184. * sin(i * 4.31))
		var at := p + u * v + Vector2.DOWN * 420. * u * u
		var dir := (v + Vector2.DOWN * 840. * u).normalized()
		rule(at, at + dir * 27., Color(OJ, 1. - u), 4.3)
		rule(at, at + dir * 18., Color(MILK, 1. - u), 2.)


func _girders() -> void:
	for i: int in 13:
		var x := 780. + i * 551. - _travel * .182
		if x < -155. or x > 2070.:
			continue
		var angle := -.278 if i % 2 == 0 else .19
		var y := 506. + 84. * sin(i * 1.7)
		var ink := Color(.06, .046, .069, .52)
		draw_set_transform(Vector2(x, y), angle)
		for j: int in 11:
			var a := Vector2(-51. * j, 0.)
			var b := a + Vector2(-51., 0.)
			rule(a, b, ink, 11.)
			rule(a + Vector2.DOWN * 29., b + Vector2.DOWN * 29., ink, 7.)
			rule(a, b + Vector2.DOWN * 29., ink, 5.)
			rule(a + Vector2.DOWN * 29., b, ink, 4.)
		draw_set_transform(Vector2.ZERO)
		for s: float in [0., 36.]:
			rule(Vector2(x - s, y), Vector2(x - s, 815.), ink, 8.)
		cable(Vector2(x, y), Vector2(x + 182., y + 325.), 133., 4.)
		glow(Vector2(x, y + 240.), Vector2(171., 161.), Color(RED, .36))


func _wind() -> void:
	for i: int in 96:
		var u := fposmod(_clock * .33 + i * .3167, 1.)
		var x := fposmod(i * 638. - _travel * .26 + u * 421., 1380.) - 50.
		var y := 748. - u * (372. + sin(i) * 317.) + sin(i + _clock) * 19.
		var p := Vector2(x, y)
		var dir := Vector2(5. + 4.1 * sin(i), -3.)
		rule(p, p + dir, Color(OJ, .86 * sin(u * PI)), 1.91)


func _cinders() -> void:
	if _calm:
		return
	for i: int in 45:
		var u := fposmod(_clock * (.42 + .17 * cos(i)) + i * .7631, 1.)
		var x := fposmod(i * 817. - _travel * .91 + u * 649., 1390.) - 50.
		var p := Vector2(x, 862. - u * (541. + cos(i * 4.82) * 324.))
		var vector := Vector2(8. + 7.5 * sin(i), -6. - 4.2 * cos(i))
		var strength := sin(u * PI)
		_ash.rule(p - vector, p + vector, Color(RED, strength * .52), 4.)
		_ash.rule(p, p + vector, Color(LEMON, strength), 2.3)
		_ash.rule(p + vector * .57, p + vector, Color(MILK, strength), 1.2)
