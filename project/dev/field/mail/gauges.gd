class_name MailGauges
extends RefCounted
## Low-profile flight instruments. Numbers share the same baseline even
## as callsigns and key prompts change between devices.

const WHITE := Color("fff7ef")
const AMBER := Color("ffcd84")
const SALMON := Color("ff5336")
const JADE := Color("95faff")
const INK := Color(.019, .028, .058, .813)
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


func compass(f: MailFlight) -> void:
	var base := Vector2(panel.size.x * .5, 49.)
	var tint := Color(AMBER, .85)
	var last := Vector2.ZERO
	for i: int in range(-9, 10):
		var x := i * 25. + f.bank.x * 12.
		var p := base + Vector2(x, x * x * .00011)
		var h := 6. if i % 3 == 0 else 2.71
		if i > -9:
			panel.draw_line(last, p, tint, 1.05, true)
		if i:
			panel.draw_line(p - Vector2.UP * h, p + Vector2.UP * h, tint, 1.132, true)
		last = p
	for side: float in [-1., 1.]:
		var up := Vector2.UP * side
		panel.draw_colored_polygon(
			PackedVector2Array(
				[
					base + up * 4.,
					base + up * 11. + Vector2.LEFT * 6.,
					base + up * 11. + Vector2.RIGHT * 6.
				]
			),
			AMBER
		)


func status(f: MailFlight) -> void:
	var w := panel.size.x
	var acetime := f.captain != null
	var role := tr(&"MAIL__ACE") if acetime else tr(&"MAIL__SQUAD")
	if not acetime and f.kills >= MailChart.QUOTA:
		role = Loc.t(&"MAIL__TALLY", {"n": f.kills})
	text(role, Vector2(29, 36), 15, AMBER, 0.)
	if acetime:
		bar(Vector2(30, 53), 133., f.captain.hp / float(MailInterceptor.SHIELD), SALMON)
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


func hull(f: MailFlight) -> void:
	var p := Vector2(30., panel.size.y - 53.)
	var tone := AMBER if f.hull > 2 else SALMON
	text(tr(&"MAIL__HULL"), p, 15, tone, 0.)
	for i: int in f.MAX_HULL:
		var point := p + Vector2(22. * i, 11.)
		bar(point, 18., 1. if i < f.hull else .0, tone)


func weapons(f: MailFlight) -> void:
	var p := panel.size - Vector2(30., 53.)
	text(tr(&"MAIL__FOX"), p, 15, AMBER, 1.)
	bar(p + Vector2(-94., 11.), 94., 1. - f.rack / float(f.RACK), AMBER)
	p.x -= 123.
	text(tr(&"MAIL__ROLL"), p, 15, JADE, 1.)
	bar(p + Vector2(-76., 11.), 76., f.roll.age / float(f.roll.RELOAD), JADE)
