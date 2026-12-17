extends YardPaint
## An orange orbit marks the crates as moving footholds. The spring cap
## shares its top edge with YardPier.surface and compresses on an actual launch.

const SILVER := Color("cbc6af")
const PEACH := Color("ff7422")


func drum(deck: YardPier, f: YardRunner, t: float) -> void:
	var p := deck.origin + Vector2(deck.width - 145., -31.)
	draw_set_transform(p)
	art(PLANT, Rect2(1102., 681., 280., 223.), Vector2(0., 18.), Vector2(64., 25.))
	art(STEEL, DECK, Vector2(0, 1), Vector2(219., 28.))
	var pulse: float = 1. - f.pogo / 30. if f.last_pad == deck.pad() else 1.
	var axis := (t - .5) * 2.7
	_orbit(t, -1.)
	for behind: bool in [true, false]:
		for i: int in 3:
			var phase := axis + i * TAU / 3.
			var depth := cos(phase)
			if (depth < 0.) != behind:
				continue
			var x := sin(phase) * 82.
			var y := -38. + depth * 4.
			var s := Vector2.ONE * (58. + depth * 4.)
			var tint := Color("bc7563") if behind else Color.WHITE
			art(PLANT, CRATE, Vector2(x, y), s, tint)
			if i == 0:
				_ivory(Vector2(x, y), s.x)
		if behind:
			_cap(pulse)
	_orbit(t, 1.)
	draw_set_transform(Vector2.ZERO)


func _cap(pulse: float) -> void:
	var d := .77 + .23 * pulse
	art(PLANT, CRATE, Vector2(0, -38), Vector2(59., 61.), Color("9e6459"))
	_ivory(Vector2(0, -38), 59.)
	art(PLANT, Rect2(1023., 566., 436., 125.), Vector2(0, -73. * d), Vector2(79., 30.))
	rule(Vector2(-18., -84. * d), Vector2(12., -84. * d), Color(MILK, .84), 2.)


func _ivory(p: Vector2, side: float) -> void:
	var h := side * .311
	for i: int in 6:
		var x := (i - 2.5) * side * .098
		var a := p + Vector2(x, -h)
		var b := p + Vector2(x, h)
		rule(a, b, SILVER, side * .085)
		rule(a, a.lerp(b, .382), MILK, side * .082)
		rule(a.lerp(b, .716), b, Color(TIN, .72), side * .085)
	beam(p - Vector2(h + 4., 0.), p + Vector2(h + 4., 0.), SIDE, 3.8)


func _orbit(t: float, side: float) -> void:
	var center := Vector2(0., -37.)
	for j: int in 3:
		var start := j * PI * .6667 - t * 1.6
		var depth := side * sin(start)
		if depth < 0.:
			continue
		var path := PackedVector2Array()
		for i: int in 15:
			var a := start + .044 * i
			var pt := center + Vector2(cos(a) * 135., sin(a) * 31.)
			@warning_ignore("return_value_discarded")
			path.append(pt)
		draw_polyline(path, Color(PEACH, .38), 9.)
		draw_polyline(path, LEMON, 4.2)
		draw_polyline(path, MILK, 2.1)
		var end := path[0]
		var arrow := (end - path[2]).normalized()
		var wing := arrow.orthogonal()
		var tip := end + arrow * 6.
		var tail := end - arrow * 8.
		poly([tip, tail + wing * 7., tail - wing * 7.], LEMON)
		poly([tip, tail + wing * 3., tail - wing * 3.], WHITE)
		var star := path[5]
		rule(star - Vector2.DOWN * 6., star + Vector2.DOWN * 6., MILK, 2.)
		rule(star - Vector2.RIGHT * 6., star + Vector2.RIGHT * 6., WHITE, 2.)
