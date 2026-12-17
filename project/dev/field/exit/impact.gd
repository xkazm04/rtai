extends RefCounted
## Ink beads, foil and weld sparks projected from the same world pose as contact.
const DRIP := Color("bd0317")
const DARK := Color("430012")
const PINK := Color("ff1e78")
const GOLD := Color("ffb918")
const GLOW := Color("fff7c0")
var _canvas: Control
var _lens: Camera3D
var _road: ExitRoad04
var _ink: bool = false
var _disc := GradientTexture2D.new()


func build(canvas: Control, lens: Camera3D, path: ExitRoad04) -> void:
	_canvas = canvas
	_lens = lens
	_road = path
	_ink = LaunchArgs.value("--blood") == "ink"
	_disc.width = 64
	_disc.height = 64
	_disc.fill = GradientTexture2D.FILL_RADIAL
	_disc.fill_from = Vector2(.5, .5)
	_disc.fill_to = Vector2(1., .5)
	var mask := Gradient.new()
	mask.offsets = PackedFloat32Array([0., .916, 1.])
	mask.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color(1., 1., 1., 0.)])
	_disc.gradient = mask


## A projected cluster can contain hundreds of dots. A shared alpha mask
## lets the canvas batch them without triangulating each circular outline.
func _dot(p: Vector2, r: float, shade: Color) -> void:
	var extent := Vector2.ONE * (r + .212)
	_canvas.draw_texture_rect(_disc, Rect2(p - extent, extent * 2.), false, shade)


func draw(sim: ExitChase04, vehicle: Node3D) -> void:
	_impact(sim, vehicle)
	if sim.dash > 0:
		_shimmer(sim, vehicle)
	var crowd := sim.crowd
	for i: int in crowd.count:
		var age: int = crowd.impact[i]
		if age <= 0 or age > 39:
			continue
		var point := _road.point(crowd.s[i], crowd.route[i], crowd.x[i])
		point += Vector3.UP * (.929 + crowd.height[i])
		if _lens.is_position_behind(point):
			continue
		var p := _lens.unproject_position(point)
		var scale: float = _canvas.size.y / maxf(5., point.distance_to(_lens.position))
		if not Rect2(Vector2.ZERO, _canvas.size).grow(4.6 * scale).has_point(p):
			continue
		_spray(p, age / 39., scale, i)
	if sim.impact > 8 and sim.contact == &"rival":
		for i: int in 2:
			if sim.rivals.roll[i] < 60 or sim.rivals.dist(i) < sim.s - 2.92:
				continue
			var lane: float = sim.rivals.lane(i) - 1.25 * sim.rivals.launch[i]
			var pos := _road.point(sim.rivals.dist(i), sim.rivals.route(i), lane)
			pos += Vector3.UP * .321
			if not _lens.is_position_behind(pos):
				_shower(
					_lens.unproject_position(pos),
					(85 - sim.rivals.roll[i]) / 26.,
					sim.rivals.launch[i]
				)


func _spray(origin: Vector2, t: float, k: float, offset: int) -> void:
	for i: int in 47:
		var a: float = i * 2.319 + offset * .874
		var ray := Vector2.from_angle(a) * Vector2(1.51, 1.14)
		var radius: float = .228 + .882 * absf(sin(i * 12.69))
		var drift := Vector2(.093 * sin(i * 7.547), 1.37 * t * t)
		var p: Vector2 = origin + (ray * radius * (.21 + 1.93 * t) + drift) * k
		var f: float = (1. - t) * k
		var r: float = maxf(1., (.021 + .043 * absf(cos(i * 7.11))) * f)
		if i % 4 == 0:
			_canvas.draw_line(p, p + ray * f * .18, PINK if i % 3 else GOLD, r * .84, true)
			continue
		var shade: Color = Color("20091d") if _ink else DARK
		var hue: Color = Color("481338") if _ink else DRIP
		var end: Vector2 = p + ray * f * (.041 if i % 3 else .198)
		_canvas.draw_line(p, end, shade, r * 1.41, true)
		_dot(end, r, shade)
		_dot(end - Vector2.ONE * r * .173, r * .73, hue)
		if i % 3 == 0:
			_dot(end - Vector2.ONE * r * .43, r * .204, GLOW)


func _shower(pos: Vector2, t: float, side: float) -> void:
	var k: float = _canvas.size.y / 800.
	for i: int in 47:
		var age: float = t - .337 * absf(sin(i * 3.18))
		if age < .0:
			continue
		var speed: float = 106. + 182. * absf(cos(i * 2.45))
		var vx: float = (.457 + sin(i * 1.17)) * side
		var vy: float = -(.321 + .78 * cos(i * 1.452))
		var launch := Vector2(vx, vy)
		var velocity := launch * speed + Vector2.DOWN * 382. * age
		var tip := pos + k * age * (launch * speed + Vector2.DOWN * 191. * age)
		var from := tip - velocity * k * (1. - age) * .097
		var width: float = k * (1. - t) * (1.1 + .82 * sin(i * 1.89))
		_canvas.draw_line(from, tip, Color(1., .165, .024, .67), 4.78 * width, true)
		_canvas.draw_line(from, tip, GOLD if i % 2 else GLOW, 1.57 * width, true)


func _impact(sim: ExitChase04, vehicle: Node3D) -> void:
	if sim.impact <= 7:
		return
	var t: float = (34 - sim.impact) / 27.
	var center: Vector2 = _lens.unproject_position(
		vehicle.to_global(Vector3(sim.contact_side * 1.424, .64, -.77))
	)
	var k: float = _canvas.size.y / 800.
	var heat: float = 1. - smoothstep(.0, .163, t)
	var orange := Color(1., .232, .013, heat * .31)
	if heat > 0.:
		_dot(center, 12.41 * k * heat, orange)
		_dot(center, 6.41 * k * heat, GLOW)
	for index: int in 19:
		var age: float = t - .127 * absf(sin(index * 3.412))
		if age < .0:
			continue
		var shell: float = cos(index * 2.39)
		var x: float = sim.contact_side * (122. + 167. * shell)
		var v := Vector2(x, -67. + 196. * sin(index * 1.713))
		var fall: float = 191. * age
		var end: Vector2 = center + k * age * (v + Vector2.DOWN * fall)
		var tail: Vector2 = (v + Vector2.DOWN * 2. * fall) * k * (.12 - .08 * age)
		var width: float = (1. - age) * k * (1.46 + .47 * shell)
		_canvas.draw_line(end - tail, end, Color(1., .169, .019, .581), width * 2.16, true)
		_canvas.draw_line(end - tail * .721, end, GLOW if index % 3 else GOLD, width, true)
		if index % 3 == 0:
			_dot(end, width * 1.233, GOLD)


func _shimmer(sim: ExitChase04, vehicle: Node3D) -> void:
	var k: float = _canvas.size.y / 800.
	var charge: float = smoothstep(0., 15., sim.dash)
	for sign_x: int in [-1, 1]:
		var origin := vehicle.to_global(Vector3(sign_x * 1.357, .123, 1.882))
		var center := _lens.unproject_position(origin)
		for j: int in 23:
			var age: float = fposmod(sim.tick * .084 + sin(j * 3.721 + sign_x), 1.)
			var x: float = sign_x * (57. + 63. * cos(j * 3.912))
			var y: float = 127. + 106. * sin(j * 1.25)
			var dir := Vector2(x, y)
			var point := center + dir * k * age
			var width: float = k * charge * (1. - age)
			_canvas.draw_line(
				point, point + dir * k * .094, Color(1., .352, .08, .71), 2.34 * width, true
			)
			if j % 3 == 0:
				_dot(point, 1.81 * width, Color("ffe084"))
