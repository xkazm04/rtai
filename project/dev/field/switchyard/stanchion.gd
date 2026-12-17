class_name YardStanchion
extends YardPaint
## Keep the chipped lit edge on the collision plane. Rear trusses darken
## beneath it and the eye can follow the uninterrupted ivory foot line.

var pier: YardPier


func _draw() -> void:
	var w := pier.width
	if pier.link == YardPier.Link.FINISH:
		w += 391.
	var low := 800. - pier.origin.y
	if pier.has_hook():
		_track()
	if pier.moving():
		_hoist(w)
	else:
		_trestle(w, low)
		_props(w)
	_floor(w)


func _track() -> void:
	var pin := pier.pin(0) - pier.origin
	var w := pin.x + 396.
	var left := pin.x - 424.
	var h := -pier.origin.y - 28.
	if pier.id == 0:
		left = pin.x - 110.
		w += 390.
	for x: float in [left + 41., w - 41.]:
		beam(Vector2(x, h - 185.), Vector2(x, h + 65.), SIDE, 15.)
		beam(Vector2(x + 32., h - 85.), Vector2(x, h + 46.), NAVY, 8.)
	for i: int in 3:
		var x := left + 31. + (w - left) * .27 * i
		var b := Vector2(x + (w - left) * .27, h + 64.)
		cable(Vector2(x, h + 66.), b, 52. + 9. * sin(i), 5.)
	art(STEEL, BEAM, Vector2((left + w) * .5, h + 62.), Vector2(w - left, 97.))


func _trestle(w: float, h: float) -> void:
	var count := maxi(1, roundi(w / 294.))
	var span := w / count
	var tint := Color("bd897c") if pier.id % 3 == 2 else Color("aba09b")
	for i: int in count:
		var x := span * (i + .5)
		var spot := Vector2(x, h * .5 + 56.)
		if i % 2:
			spot.x -= 9.
		art(STEEL, PIER, spot, Vector2(span - 23., h + 92.), tint)
	for i: int in 2:
		var a := Vector2(17., 34. + 6. * i)
		cable(a, Vector2(w - 18., 39.), 87. - 19. * i, 7.)
	if pier.id > 0 and pier.id % 3 == 2:
		var pipe := Vector2(w * .5 - 24., h - 19.)
		var size := Vector2(minf(w + 73., 508.), 217. + 43. * sin(pier.id))
		art(STEEL, PIPE, pipe, size)
	if pier.id == 0:
		draw_set_transform(Vector2(19., -453.), PI * .5)
		art(STEEL, PIPE, Vector2.ZERO, Vector2(328., 217.))
		draw_set_transform(Vector2.ZERO)
		art(STEEL, PIPE, Vector2(27., h - 12.), Vector2(410., 254.))
	elif pier.id == 1:
		draw_set_transform(Vector2(w - 155., h - 21.), 0., Vector2(-1., 1.))
		art(STEEL, PIPE, Vector2.ZERO, Vector2(588., 264.))
		draw_set_transform(Vector2.ZERO)


func _hoist(w: float) -> void:
	var left := Vector2(w * .22, 30)
	var right := Vector2(w * .78, 30)
	beam(left, Vector2(w * .47, 79), OJ, 19.)
	beam(right, Vector2(w * .53, 79), OJ, 19.)
	art(STEEL, BEAM, Vector2(w * .5, 85.), Vector2(158., 46.))
	for i: int in 2:
		var x := w * .5 - 25. + i * 50.
		draw_circle(Vector2(x, 94.), 13., INK)
		lamp(Vector2(x, 98.), 7., JADE)


func _floor(w: float) -> void:
	var h := 62. if pier.moving() else 74.
	block(Rect2(15., 12., w - 30., h - 13.), 8., INK)
	# Symmetric end slices retain the width of the corner plates and hazard paint.
	var span := clampf(w * 1.04, 344., DECK.size.x * .5)
	for s: float in [-1., 1.]:
		var start := DECK.position if s < 0. else Vector2(DECK.end.x - span, DECK.position.y)
		var src := Rect2(start, Vector2(span, DECK.size.y))
		var center := Vector2(w * .5 + s * (w * .25 + 2.), h * .5 - 14.)
		art(STEEL, src, center, Vector2(w * .5 + 5., h))
		var a := Vector2(w * .5 + s * (w * .5 - 15.), 3.)
		var b := a - s * Vector2(48., 0.)
		rule(a, b, Color(LEMON, .28), 8.)
		rule(a, b, MILK, 2.5)
	if (pier.id + 1) % 5 == 0 and not pier.moving():
		_number(w, h - 11.)


func _number(w: float, h: float) -> void:
	var p := Vector2(w * .5, h - 10.).round()
	block(Rect2(p - Vector2(29, 13), Vector2(58, 26)), 6., NAVY)
	block(Rect2(p - Vector2(22, 12), Vector2(44, 23)), 4., LEMON)
	for s: float in [-1., 1.]:
		bolt(p + Vector2(s * 24., 0.), 2.2)
	var mark := "%02d" % (pier.id + 1)
	draw_string(
		ThemeDB.fallback_font, p + Vector2(-19., 6.), mark, HORIZONTAL_ALIGNMENT_CENTER, 38, 18, INK
	)


func _props(w: float) -> void:
	if pier.id < 2 or pier.link == YardPier.Link.FINISH:
		return
	if pier.id % 3 == 2 or pier.drive == YardPier.Drive.PRESS:
		var end := minf(w * .44, 156.)
		for dy: float in [-23., -43.]:
			beam(Vector2(22., dy), Vector2(end, dy), SIDE, 4.)
		for x: float in [22., end]:
			beam(Vector2(x, -43.), Vector2(x, 0.), SIDE, 6.)
			bolt(Vector2(x, -43.), 3.)
	elif pier.id % 4 == 0 and pier.link != YardPier.Link.SPRING:
		art(PLANT, CRATE, Vector2(66, -30), Vector2(68., 62.), Color("93654f"))
