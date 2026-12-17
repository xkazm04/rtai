extends Node2D
## Contact shadows on the board stay under both live 3D figures.
var art: RewireFloor09
var circuit: RewireCircuit09


func _draw() -> void:
	if not circuit.grid:
		return
	if circuit.step >= 0.:
		_travel()
	_shadows(art.dealer, 58., 1.)
	_shadows(art.hero, 51., clampf(1. - art.lift * .46, .26, 1.))
	var g: RewireGrid09 = circuit.grid
	var gold := Color("ffcb64")
	_ring(art.left, gold if g.PORTS.has(g.hero) else Color("79ffde"), art.cool)
	_ring(art.right, gold if g.PORTS.has(g.house) else Color("ff9542"), art.heat)
	_aim()


func _shadows(point: Vector2, width: float, power: float) -> void:
	draw_set_transform(point, -.067, Vector2(1., .345))
	draw_circle(
		Vector2(17., -32.), width * 1.12, Color(.041, .032, .157, .21 * power), true, -1., true
	)
	draw_circle(Vector2(5., -9.), width, Color(.027, .027, .091, .381 * power), true, -1., true)
	draw_circle(Vector2.ZERO, width * .662, Color(.011, .013, .055, .621 * power), true, -1., true)
	draw_set_transform(Vector2.ZERO)


func _ring(point: Vector2, ink: Color, glow: float) -> void:
	draw_set_transform(point, 0, Vector2(1., .47))
	draw_arc(Vector2.ZERO, 62, 0, TAU, 54, Color(ink, .224), 11. + glow * 6., true)
	for i: int in 4:
		var angle: float = PI * .5 * i + .21 * art.clock
		draw_arc(Vector2.ZERO, 62, angle, angle + 1.414, 22, ink, 3.8, true)
	draw_set_transform(Vector2.ZERO)


func _aim() -> void:
	var g: RewireGrid09 = circuit.grid
	if not g or not circuit.can_shoot:
		return
	var cursor: bool = g.order(circuit.hover) >= 0
	var a: Vector2 = circuit.cell(circuit.hover if cursor else g.hero)
	var b: Vector2 = circuit.cell(g.house)
	var length: float = a.distance_to(b)
	var dir: Vector2 = a.direction_to(b)
	var ink: Color = Color("82ffe7") if circuit.legal else Color("ff5f54")
	for i: int in range(13 if cursor else 43, floori(length - 52.), 19):
		var p: Vector2 = a + dir * i
		draw_line(p, p + dir * 11, Color("111329"), 7., true)
		draw_line(p, p + dir * 11, ink, 3.8, true)


func _travel() -> void:
	var g: RewireGrid09 = circuit.grid
	for i: int in range(1, g.track.size()):
		var end: Vector2 = circuit.cell(g.track[i])
		var start: Vector2 = circuit.cell(g.track[i - 1])
		var strength: float = 1. - smoothstep(i - .24, i + .62, circuit.step)
		if strength < .02:
			continue
		var point: Vector2 = start.lerp(end, smoothstep(i - 1, i, circuit.step))
		var ink := Color(.57, 1., .86, strength)
		draw_line(start, end, Color(.04, .072, .16, strength), 7., true)
		draw_line(start, end, ink, 3.2, true)
		draw_line(start, point, Color(ink, .271 * strength), 22., true)
		draw_circle(end, 11., Color(.04, .072, .16, strength), true, -1., true)
		draw_circle(end, 7., ink, true, -1., true)
		draw_set_transform(start, 0, Vector2(1., .47))
		var width: float = 1. - smoothstep(i - 1, i, circuit.step)
		var pulse: float = 38. + 38. * (1. - width)
		if width > .01:
			draw_arc(Vector2.ZERO, pulse, 0., TAU, 38, Color(ink, width), width * 10., true)
		draw_set_transform(Vector2.ZERO)
