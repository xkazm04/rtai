class_name RewireFloor09
extends Node2D
## Layer below the two live 3D actors. The floor markings stay fixed during a dash.
const PLATE = preload("res://dev/field/rewire/terminal.png")
const NIGHT = preload("res://dev/field/rewire/midnight.png")
var night: bool
var span := Vector2(1280, 800)
var hero: Vector2
var dealer: Vector2
var left: Vector2
var right: Vector2
var clock: float
var flare: float
var cool: float
var heat: float
var lift: float
var pad: float


func _draw() -> void:
	var start: Vector2 = (Vector2(1280, 800) - span) * .5
	draw_texture_rect(NIGHT if night else PLATE, Rect2(start, span), false)
	if night:
		_rain(start)
	_lights(start)
	draw_rect(Rect2(start, span), Color(.038, .071, .162, .286))
	if flare > 0.:
		draw_rect(Rect2(start, span), Color(1., .817, .568, .146 * flare))


func _lights(start: Vector2) -> void:
	var cup: Vector2 = start + span * Vector2(.058, .383)
	for j: int in 3:
		var path: Array[Vector2] = []
		var u: float = fposmod(clock * .48 + float(j) * .333, 1.)
		var factor: float = sin(PI * u)
		for p: int in 12:
			var y: float = 72. * u + p * 1.737
			var x: float = sin(y * .123 - clock * 2.35) * (.121 * y + 3.)
			path.append(cup + Vector2(x, -y))
		draw_polyline(
			PackedVector2Array(path), Color(1., .954, .847, .33 * factor), 4. * factor + .11, true
		)
	for j: int in 21:
		var x: float = fmod(j * 122.1 + clock * (8. + j % 5), 1280.)
		var y: float = 196. + 124. * cos(1.11 * j + clock * .171) + j
		draw_circle(
			Vector2(x, y), 1.321, Color(1., .95, .779, .19 + .16 * sin(clock + j)), true, -1., true
		)


func _rain(origin: Vector2) -> void:
	for i: int in 53:
		var x: float = .318 + .53 * fposmod(i * .746283, 1.)
		var t: float = fposmod(i * .2414 + clock * (.329 + .213 * sin(i)), 1.)
		var point: Vector2 = origin + span * Vector2(x, t * .302)
		var col := Color(.561, .761, 1., .317 * sin(PI * t))
		draw_line(point, point + Vector2(-1., 6. + 4. * sin(i)), col, 1.21, true)
	for j: int in 4:
		var p: Vector2 = origin + span * Vector2(.636, .146)
		if j == 1:
			p = origin + span * Vector2(.352, .202)
		elif j == 2:
			p = origin + span * Vector2(.394, .188)
		elif j == 3:
			p = origin + span * Vector2(.566, .279)
		var light: float = pow(maxf(0., cos(clock * 5.2 + j * 1.14)), 8.)
		var tint := Color(1., .093, .258, .658 * light)
		if j == 3:
			tint = Color(1., .72, .24, .34 + .21 * light)
		draw_circle(p, 7., Color(tint, tint.a * .33))
		draw_circle(p, 3., tint)
		draw_line(p - Vector2(12, 0), p + Vector2(12, 0), tint, 1.5, true)
