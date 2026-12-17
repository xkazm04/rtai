class_name MailGauges
extends RefCounted
## Low-profile flight instruments. Numbers share the same baseline even
## as callsigns and key prompts change between devices.

const WHITE := Color("fff7ef")
const AMBER := Color("ffcd84")
const SALMON := Color("ff5336")
const JADE := Color("95faff")
const INK := Color(.013, .018, .046, .839)
const PLATE := Color(.015, .027, .067, .651)
const ETCH := Color(.738, .847, 1., .473)
var panel: Control
var type := FontVariation.new()


func setup(canvas: Control) -> void:
	panel = canvas
	type.base_font = ThemeDB.fallback_font
	type.variation_embolden = .914
	type.spacing_glyph = 1


func text(copy: String, p: Vector2, px: int, tone: Color, align: float = .5) -> void:
	var x := type.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x * align
	var at := p - Vector2(x, 0.)
	panel.draw_string_outline(type, at, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 4, INK)
	panel.draw_string(type, at, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px, tone)


func bar(p: Vector2, w: float, ratio: float, tone: Color) -> void:
	panel.draw_rect(Rect2(p - Vector2.ONE * 1.5, Vector2(w + 3., 7.)), INK)
	panel.draw_rect(Rect2(p, Vector2(w, 4.)), Color("575671"))
	panel.draw_rect(Rect2(p, Vector2(w * ratio, 4.)), tone)


func callsign(copy: String, p: Vector2) -> void:
	var w := type.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 12.
	var offset := Vector2(w * .5, 14.)
	var flag := Rect2(p - offset, Vector2(w, 17.))
	panel.draw_rect(flag, Color(PLATE, .811))
	text(copy, p, 14, AMBER)


func annunciator(copy: String, p: Vector2, tone: Color, ratio: float) -> void:
	var w := type.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	var d := Vector2(maxf(w * .5 + 15., 78.), 0.)
	var hi := p - Vector2.DOWN * 21.
	var lo := p + Vector2.DOWN * 16.
	var corner := d - Vector2.RIGHT * 9.
	var edge := PackedVector2Array([hi - d, hi + d, lo + corner, lo - corner])
	panel.draw_colored_polygon(edge, Color(PLATE, .778))
	_rail(hi - d, lo - corner, tone, 2.)
	_rail(hi + d, lo + corner, tone, 2.)
	text(copy, p, 17, tone)
	bar(p + Vector2(-62., 8.), 124., ratio, tone)


func _rail(a: Vector2, b: Vector2, tone: Color, width: float = 1.16) -> void:
	panel.draw_line(a, b, Color(INK, .601), width + 2.67, true)
	panel.draw_line(a, b, tone, width, true)


func _glass(p: Vector2, inward: Vector2, tone: Color) -> void:
	var x := Vector2.RIGHT * inward.x
	var y := Vector2.DOWN * inward.y
	var shadow := PackedVector2Array([p, p + x, p + x + y, p + y])
	var clear := Color(PLATE, .0)
	panel.draw_polygon(shadow, PackedColorArray([PLATE, clear, clear, Color(PLATE, .0)]))
	var a := p + Vector2(15., 14.) * inward.sign()
	var dx := x.normalized()
	var dy := y.normalized()
	var path := PackedVector2Array([a + dy * 25., a + dy * 7., a + dx * 7., a + dx * 51.])
	panel.draw_polyline(path, Color(INK, .62), 3.7, true)
	panel.draw_polyline(path, ETCH, 1.3, true)
	_rail(a + dx * 7., a + dx * 29., tone, 1.73)


func _pointer(base: Vector2, up: Vector2) -> void:
	var left := base + up * 10. + Vector2.LEFT * 5.
	var right := base + up * 10. + Vector2.RIGHT * 5.
	var point := base + up * 4.
	panel.draw_polyline(PackedVector2Array([left, point, right, left]), INK, 2.4, true)
	panel.draw_colored_polygon(PackedVector2Array([left, point, right]), AMBER)


func compass(f: MailFlight) -> void:
	var base := Vector2(panel.size.x * .5, 49.)
	var tint := Color(AMBER, .931)
	var tape := PackedVector2Array()
	var ticks := PackedVector2Array()
	for i: int in range(-9, 10):
		var x := i * 23. + f.bank.x * 12.
		var p := base + Vector2(x, x * x * .00011)
		var h := 6. if i % 3 == 0 else 2.71
		@warning_ignore("return_value_discarded")
		tape.append(p)
		if i:
			ticks.append_array(PackedVector2Array([p - Vector2.UP * h, p + Vector2.UP * h]))
	var shade := Color(INK, .614)
	panel.draw_polyline(tape, shade, 3.311, true)
	panel.draw_multiline(ticks, shade, 3.413, true)
	panel.draw_polyline(tape, tint, 1.186, true)
	panel.draw_multiline(ticks, tint, 1.237, true)
	_pointer(base, Vector2.UP)
	_pointer(base, Vector2.DOWN)


func status(f: MailFlight) -> void:
	var w := panel.size.x
	var acetime := f.captain != null
	_glass(Vector2.ZERO, Vector2(241., 96.), SALMON if acetime else AMBER)
	_glass(Vector2(w, 0.), Vector2(-193., 111.), AMBER)
	var role := tr(&"MAIL__ACE") if acetime else tr(&"MAIL__SQUAD")
	if not acetime and f.kills >= MailChart.QUOTA:
		role = Loc.t(&"MAIL__TALLY", {"n": f.kills})
	text(role, Vector2(29, 36), 15, AMBER, 0.)
	if acetime:
		_wedge(Vector2(30, 59), 158., f.captain.hp / float(MailInterceptor.SHIELD), SALMON)
	elif f.kills >= MailChart.QUOTA:
		var wait := maxi(0, ceili((MailChart.ACE_TIME - f.tick) / 60.))
		text(Loc.t(&"MAIL__REINFORCE", {"s": wait}), Vector2(29, 63), 17, WHITE, 0.)
	else:
		var goal := Loc.t(&"MAIL__COUNT", {"n": f.kills, "quota": MailChart.QUOTA})
		text(goal, Vector2(28, 66), 24, WHITE, 0.)
	var remaining := maxf(.0, (f.DEADLINE - f.tick) / 60.)
	text(tr(&"MAIL__TIME"), Vector2(w - 31., 36.), 15, AMBER, 1.)
	var clock := "%02d:%02d" % [floori(remaining / 60.), floori(remaining) % 60]
	text(clock, Vector2(w - 31., 66.), 24, SALMON if remaining < 14. else WHITE, 1.)
	text("%06d" % f.score, Vector2(w - 31., 91.), 16, AMBER, 1.)


func _wedge(p: Vector2, w: float, ratio: float, tone: Color) -> void:
	var rise := Vector2(3.2, -6.5)
	var full := Vector2.RIGHT * w
	var fill := full * clampf(ratio, .0, 1.)
	var edge := PackedVector2Array([p, p + rise, p + rise + full, p + full, p])
	panel.draw_polyline(edge, INK, 3.8, true)
	panel.draw_colored_polygon(edge.slice(0, 4), Color("423f56"))
	if fill.x < .1:
		return
	var corners := PackedVector2Array([p, p + rise, p + rise + fill, p + fill])
	var low := tone.darkened(.176)
	panel.draw_polygon(corners, PackedColorArray([low, tone, tone, low]))


func hull(f: MailFlight) -> void:
	var p := Vector2(30., panel.size.y - 47.)
	var tone := AMBER if f.hull > 2 else SALMON
	_glass(Vector2(0., panel.size.y), Vector2(254., -89.), tone)
	text(tr(&"MAIL__HULL"), p, 15, tone, 0.)
	for i: int in f.MAX_HULL:
		var point := p + Vector2(22. * i, 17.)
		_wedge(point, 18., 1. if i < f.hull else .0, tone)


func weapons(f: MailFlight) -> void:
	var p := panel.size - Vector2(30., 47.)
	var tone := JADE if f.lock >= f.LOCK and not f.rack else AMBER
	_glass(panel.size, Vector2(-306., -89.), tone)
	text(tr(&"MAIL__FOX"), p, 15, tone, 1.)
	_wedge(p + Vector2(-97., 17.), 94., 1. - f.rack / float(f.RACK), tone)
	p.x -= 123.
	text(tr(&"MAIL__ROLL"), p, 15, JADE, 1.)
	_wedge(p + Vector2(-79., 17.), 76., f.roll.age / float(f.roll.RELOAD), JADE)
