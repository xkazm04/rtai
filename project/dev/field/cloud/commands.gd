class_name CloudCommands03
extends RefCounted
## The four rows double as mouse targets. A second press within the timing
## window improves a move. Passing the window still completes the command.
var _canvas: CanvasItem
var _pen: CloudInk03


func _init(canvas: CanvasItem, pen: CloudInk03) -> void:
	_canvas = canvas
	_pen = pen


func _bounds(i: int, selected: bool) -> Rect2:
	var left: float = [31., 50., 51., 29.][i]
	return Rect2(left, -234. + 55. * i, 218. if selected else 201., 51.)


func hover(pointer: Vector2, selected: int) -> int:
	for i: int in 4:
		var r: Rect2 = _bounds(i, selected == i)
		var skew: float = .38 if i >= 2 else -.38
		if pointer.y < r.position.y or pointer.y > r.end.y:
			continue
		var right: float = r.end.x - skew * (pointer.y - r.position.y)
		if pointer.x >= 0. and pointer.x <= right:
			return i
	return -1


func paint(d: CloudBattle03, pad: bool, mouse: bool) -> void:
	if d.stage == d.Stage.CHOOSE:
		_choices(d)
		_guide(d, pad, mouse)
	else:
		_timing(d, pad, mouse)


func _choices(d: CloudBattle03) -> void:
	var p := _pen
	p.film.glaze(Rect2(-48, -236, 117, 225), p.INK, p.BLUE, 0.)
	for i: int in 4:
		var selected: bool = i == d.cursor
		var locked: bool = d.salvage.locked(d, i)
		var r: Rect2 = _bounds(i, selected)
		var slide: float = -.38 if i < 2 else .38
		var edge: Color = p.MINT if selected else p.PAPER
		var label: String = tr(&"CLOUD__HIT") if i == 0 else tr(&"CLOUD__COVER")
		if i == d.Action.LINK:
			label = tr(&"CLOUD__LINK")
		elif i == d.Action.SCRAP:
			label = tr(&"CLOUD__SCRAP")
			edge = p.ROSE if d.salvage.armed else p.GOLD
		if locked:
			edge = p.ROSE if d.error else p.GREY
		p.film.glaze(
			Rect2(r.position - Vector2(21, 0), Vector2(17 + 51 * slide, 51)), p.HOT, p.GOLD, slide
		)
		var tone: Color = p.TEAL if selected and not locked else p.BLUE
		p.plate(r, tone, edge, slide)
		if selected:
			p.film.shine(r, edge, slide)
		var at: Vector2 = r.position + Vector2(35. + slide * 24., 26)
		var ink: Color = p.GREY if locked else p.PAPER
		p.symbol(i, at, ink)
		var line := Vector2(27, 0) + at
		_canvas.draw_line(
			line + Vector2(slide * 13., -14),
			line + Vector2(-slide * 13., 14),
			Color(ink, .39),
			1.2,
			true
		)
		p.text(label.to_upper(), at + Vector2(34, 7), 97, 19, ink)
		if selected:
			p.arrow(at + Vector2(144, 0), 11, p.PAPER)
		if i == 1 and not selected:
			p.diamond(at + Vector2(136, 0), 6, p.GOLD if not locked else p.GREY)


func _guide(d: CloudBattle03, pad: bool, mouse: bool) -> void:
	var p := _pen
	var detail: String = tr(&"CLOUD__HINT_COVER")
	var move: String = tr(&"CLOUD__COVER")
	if d.cursor == d.Action.STRIKE:
		detail = tr(&"CLOUD__HINT_HIT")
		move = tr(p.JABS[d.actor])
	elif d.cursor == d.Action.LINK:
		detail = tr(p.BAND[d.actor]) if d.energy[d.actor] >= d.NEED else tr(&"CLOUD__LOCKED")
		move = tr(p.LINK[d.actor])
	elif d.cursor == d.Action.SCRAP:
		move = tr(d.salvage.TITLES[d.actor])
		detail = _scrap_info(d)
	detail = detail.format(CloudImpact03.preview(d.actor, d.cursor == d.Action.LINK, d.breach))
	if d.cursor == d.Action.SCRAP and d.salvage.taken[d.actor] < 0:
		p.slab(Rect2(302, -151, 333, 32), p.INK)
		var message: String = tr(&"CLOUD__ARM" if d.salvage.armed else &"CLOUD__COST")
		if d.salvage.ruined():
			message = tr(&"CLOUD__PRICE")
		p.text(message, Vector2(311, -129), 314, 16, p.ROSE if d.salvage.armed else p.GOLD)
	p.film.glaze(Rect2(280, -117, 352, 103), Color(p.BLUE, .969), Color(p.INK, .967), .296)
	p.film.rim(Rect2(280, -117, 352, 103), p.INK, 2., .296)
	p.slab(Rect2(309, -117, 323, 3), p.CYAN)
	p.slab(Rect2(284, -44, 322, 27), Color(p.INK, .72), .296)
	p.text(move.to_upper(), Vector2(301, -87), 319, 19, p.MINT)
	p.text(detail, Vector2(293, -60), 321, 16)
	var hint: StringName = &"CLOUD__PAD" if pad else &"CLOUD__KEYS"
	p.text(tr(&"CLOUD__MOUSE" if mouse else hint), Vector2(287, -25), 311, 15, p.GOLD)


func _scrap_info(d: CloudBattle03) -> String:
	if d.salvage.taken[d.actor] >= 0:
		return tr(&"CLOUD__MISSING")
	if d.energy[d.actor] < d.NEED:
		return tr(&"CLOUD__HINT_SCRAP")
	var numbers: Dictionary[String,String] = {
		"low": str(d.salvage.damage(d, false)), "high": str(d.salvage.damage(d, true))
	}
	return tr(d.salvage.TRAITS[d.actor]).format(numbers)


func _timing(d: CloudBattle03, pad: bool, mouse: bool) -> void:
	var p := _pen
	var foe: bool = d.actor == d.FOE
	var diff: int = d.contact - d.flight.window - d.age
	var lit: bool = abs(diff) <= d.flight.window
	var tone: Color = p.HOT if foe else p.CYAN
	if d.perfect or (lit and not d.pressed):
		tone = p.MINT
	elif d.pressed:
		tone = p.ROSE
	var center := Vector2(85, -75)
	var tag := Rect2(53, -113, 318, 78)
	p.plate(tag, p.NAVY, tone)
	if d.perfect or (lit and not d.pressed):
		p.film.shine(tag, tone)
	p.text(p.label(d).to_upper(), Vector2(141, -79), 190, 21, p.PAPER)
	var hint: String = tr(&"CLOUD__PARRY" if foe else &"CLOUD__BEAT")
	if d.perfect:
		hint = tr(&"CLOUD__BLOCK" if foe else &"CLOUD__PERFECT")
	elif d.pressed:
		hint = tr(&"CLOUD__EARLY")
	elif d.age >= d.contact:
		hint = tr(&"CLOUD__MISSED")
	elif lit:
		hint = tr(&"CLOUD__NOW")
	p.text(hint, Vector2(130, -52), 196, 15, tone)
	p.film.dial(center, tone, float(d.age) / d.contact)
	var radius: float = (
		39. + clampf(float(diff) / float(d.contact - d.flight.window), -.52, 1.) * 33.
	)
	if not d.pressed and d.age < d.contact:
		_canvas.draw_arc(center, radius, 0, TAU, 64, p.INK, 8., true)
		_canvas.draw_arc(center, radius, 0, TAU, 64, tone, 4., true)
	else:
		p.symbol(2 if foe else d.kind, center, tone)
		return
	var button: StringName = &"CLOUD__TAP_PAD" if pad else &"CLOUD__TAP"
	p.text(tr(&"CLOUD__CLICK" if mouse else button), center - Vector2(37, -7), 74, 20, tone)
