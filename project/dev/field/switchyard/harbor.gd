class_name YardHarbor
extends YardPaint
## A distant matte, silhouetted port cranes, a passing freight train and
## the surf move at different depths beneath the active course.

const HARBOR: Texture2D = preload("harbor.png")
const STEAM := Color("c4e7fd")
const AIR := Color("568ade")
const FAR := Color("3474bf")
const TIDE := Color("326dc1")
var _travel: float
var _matte := Sprite2D.new()
var _port := YardPaint.new()
var _foam := ShaderMaterial.new()
var _clock: float
var _sea := ColorRect.new()
var _swell := ShaderMaterial.new()


func _ready() -> void:
	_matte.texture = HARBOR
	_matte.centered = false
	_matte.show_behind_parent = true
	_matte.scale = Vector2.ONE * 1.122
	add_child(_matte)
	var fog := ShaderMaterial.new()
	fog.shader = preload("haze.gdshader")
	_port.material = fog
	_port.show_behind_parent = true
	add_child(_port)
	@warning_ignore("return_value_discarded")
	_port.draw.connect(_cranes)
	_sea.position = Vector2(0., 624.)
	_sea.size = Vector2(1280., 180.)
	_sea.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_swell.shader = preload("water.gdshader")
	_sea.material = _swell
	add_child(_sea)


func foreground(parent: Node2D) -> void:
	var surf := ColorRect.new()
	surf.position = _sea.position
	surf.size = _sea.size
	surf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_foam.shader = _swell.shader
	_foam.set_shader_parameter(&"front", true)
	surf.material = _foam
	parent.add_child(surf)


func update(dist: float, span: float, tick: int) -> void:
	_travel = dist
	var dx := (dist / span) * (HARBOR.get_width() * _matte.scale.x - 1300.)
	_matte.position = Vector2(-dx, -53.)
	_port.queue_redraw()
	_clock = tick / 60.
	_swell.set_shader_parameter(&"shift", dist * .81)
	_swell.set_shader_parameter(&"clock", _clock)
	_foam.set_shader_parameter(&"shift", dist * 1.07)
	_foam.set_shader_parameter(&"clock", _clock)
	queue_redraw()


func _cranes() -> void:
	for i: int in 7:
		var x := 177. + i * 614. - _travel * .105
		if x < -266. or x > 1585.:
			continue
		var h := .984 - .24 * fposmod(i * 1.38, 1.)
		var side := 1. if i % 2 == 0 else -1.
		_port.draw_set_transform(Vector2(x, 576.), 0., Vector2(h * side, h))
		_port.art(TRANSIT, CRANE, Vector2(0, -174), Vector2(390., 359.))
	_port.draw_set_transform(Vector2.ZERO)
	var x := fposmod(591. + _clock * 24. - _travel * .146, 1920.) - 200.
	var bob := .84 * sin(_clock * 2.7)
	_port.art(TRANSIT, SHIP, Vector2(x, 533. + bob), Vector2(318., 88.))


func _draw() -> void:
	_boats()
	_viaduct()
	_train()
	_gulls()


func _boats() -> void:
	var u := fposmod(2841. + _clock * 178. - _travel * .046, 3330.) - 290.
	var y := 141. + 55. * sin(_clock * .81)
	var pos := Vector2(u, y)
	art(TRANSIT, PLANE, pos, Vector2(120., 54.), Color(.86, 1., 1.12, .62))
	rule(pos - Vector2(39., 0.), pos - Vector2(173., -8.), Color(WHITE, .36), 2.)


func _viaduct() -> void:
	var x := -fposmod(_travel * .237, 183.)
	for i: int in 9:
		var start := x + i * 183.
		draw_rect(Rect2(start, 574., 21., 82.), Color(TIDE, .617))
		draw_rect(Rect2(start, 594., 8., 62.), Color(STEAM, .51))
		draw_rect(Rect2(start - 10., 575., 41., 16.), Color(TIDE, .725))
		for j: int in 12:
			draw_rect(Rect2(start + 15.3 * j, 558., 1.7, 14.), Color(FAR, .735))
	draw_rect(Rect2(0., 558., 1280., 2.), Color(STEAM, .83))
	draw_rect(Rect2(0., 567., 1280., 13.), Color(TIDE, .726))
	draw_rect(Rect2(0., 568., 1280., 3.), Color(STEAM, .61))


func _train() -> void:
	var head := fposmod(1886. + _clock * 184. - _travel * .102, 3150.)
	for i: int in range(6, -1, -1):
		var x := head - i * 87.
		if x < -10. or x >= 1400.:
			continue
		if not i:
			art(
				TRANSIT,
				ENGINE,
				Vector2(x - 43., 547.),
				Vector2(91., 42.),
				Color(.7, .925, 1.2, .72)
			)
			continue
		draw_rect(Rect2(x - 93., 558., 92., 7.), AIR)
		for j: int in 3:
			var p := Vector2(x - 77. + j * 27., 548.)
			art(PLANT, CRATE, p, Vector2(26., 23.), Color(.67, .75, 1.4, .51))


func _gulls() -> void:
	for i: int in 8:
		var x := fposmod(i * 167. + _clock * 33. - _travel * .14, 1750.) - 150.
		var y := 163. + 185. * (.5 + .5 * cos(i * 7.7 + _clock * .14))
		var t := sin(_clock * 4.3 + i)
		for hand: float in [-1., 1.]:
			var v := Vector2(x, y)
			var a := v + Vector2(hand * 6., -3. + t * 2.)
			rule(v, a, Color(WHITE, .75), 1.6)
			rule(a, a + Vector2(hand * 5., t * 3.), Color(WHITE, .75), 1.25)
