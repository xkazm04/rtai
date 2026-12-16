class_name MailDispatch
extends RefCounted
## A perforated fare slip. Reserve this space for the optional underpass
## so normal ring, hull and input cues keep their usual positions.

const LILAC := Color("efa5ff")
const PLUM := Color("8739ac")
const INK := Color(.028, .04, .113, .898)


func draw(g: MailGauges, f: MailFlight) -> void:
	var p := f.parcel
	var age := f.tick - p.stamp
	var head := ""
	var line := ""
	var tone := LILAC
	if p.aboard:
		if f.roll.gate == f.index:
			head = Loc.t(&"MAIL__COMMITTED")
			line = Loc.t(&"MAIL__RISK")
			tone = g.OJ
		else:
			head = Loc.t(&"MAIL__TRAPPED")
			line = Loc.t(&"MAIL__SAFE", {"n": p.CASH})
			if age > 86 and f.energy >= f.roll.COST:
				head = Loc.t(&"MAIL__DOUBLE_OR")
				line = Loc.t(&"MAIL__WAGER", {"n": p.DOUBLE})
	elif p.event == &"arrive" and age < 113:
		head = Loc.t(&"MAIL__DOUBLE") if p.last_payment == p.DOUBLE else Loc.t(&"MAIL__PAID")
		line = Loc.t(&"MAIL__PUNCH", {"n": p.last_payment})
		tone = g.JADE
	elif p.event == &"spill" and age < 113:
		head = Loc.t(&"MAIL__SPILL")
		line = Loc.t(&"MAIL__SCRAP")
		tone = g.SALMON
	elif f.index in MailChart.VIOLET:
		var under := MailChart.below(f.index, f.p)
		if f.p.z - MailChart.target(f.index).z < 32. and not under:
			return
		head = Loc.t(&"MAIL__FRAGILE", {"n": p.CASH})
		line = Loc.t(&"MAIL__UNDER")
	if not head.is_empty():
		_print(g, head, line, tone)


func _print(g: MailGauges, head: String, line: String, tone: Color) -> void:
	var w := maxf(240., g.type.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 32.)
	var p := Vector2(g.panel.size.x - w - 35., 27.)
	g.bar(p, w, 64., INK)
	g.bar(p, w, 4., tone)
	g.bar(p - Vector2(66., 0), 64., 64., PLUM if tone == LILAC else g.INK)
	var center := p + Vector2(w * .5 - 7., 0.)
	g.text(head, center + Vector2(0, 29), 20, tone, false)
	g.text(line, center + Vector2(0, 51), 15, g.WHITE, false)
	for i: int in 7:
		var pos := p + Vector2(-1. - i * 2.15, 5. + 8.88 * i)
		g.panel.draw_line(pos, pos + Vector2(-1., 3.7), g.WHITE, 2., true)
	_face(g, p + Vector2(-44., 34.), tone)


func _face(g: MailGauges, p: Vector2, tone: Color) -> void:
	var c := g.panel
	c.draw_rect(Rect2(p - Vector2(18., 13.), Vector2(36., 26.)), tone)
	c.draw_rect(Rect2(p - Vector2(15., 9.), Vector2(30., 16.)), INK)
	for s: float in [-1., 1.]:
		var antenna := p + Vector2(10. * s, -19.)
		c.draw_line(p + Vector2(7. * s, -13.), antenna, tone, 2., true)
		c.draw_circle(antenna, 2., tone, true, -1., true)
		c.draw_circle(p + Vector2(18. * s, 0.), 4., tone, true, -1., true)
		var eye := p + Vector2(7. * s, -1.)
		if tone != g.SALMON:
			c.draw_circle(eye, 3., tone, true, -1., true)
		else:
			for slope: float in [-1., 1.]:
				var cross := Vector2(3. * slope, 3.)
				c.draw_line(eye - cross, eye + cross, tone, 2., true)
