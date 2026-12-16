class_name CloudCommands03
extends RefCounted
## The three rows double as mouse targets. A second press within the timing
## window improves a move. Passing the window still completes the command.
var _canvas: CanvasItem
var _pen: CloudInk03


func _init(canvas: CanvasItem, pen: CloudInk03) -> void:
	_canvas = canvas
	_pen = pen


func _bounds(i: int, selected: bool) -> Rect2:
	var left: float = 43. if i == 1 else 18.
	return Rect2(left, -207. + 65. * i, 235. if selected else 211., 61.)


func hover(pointer: Vector2, selected: int) -> int:
	for i: int in 3:
		var r: Rect2 = _bounds(i, selected == i)
		var skew: float = .51 if i == 2 else -.51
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
	p.slab(Rect2(-47, -209, 178, 201), p.NAVY, 0.)
	for i: int in 3:
		var selected: bool = i == d.cursor
		var locked: bool = i == d.Action.LINK and d.energy[d.actor] < d.NEED
		var r: Rect2 = _bounds(i, selected)
		var slide: float = -.51 if i != 2 else .51
		var edge: Color = p.MINT if selected else p.PAPER
		var label: String = tr(&"CLOUD__HIT") if i == 0 else tr(&"CLOUD__COVER")
		if i == d.Action.LINK:
			label = tr(&"CLOUD__LINK")
		if locked:
			edge = p.ROSE if d.error else p.GREY
		p.slab(Rect2(r.position - Vector2(18, 0), Vector2(44, 61)), p.HOT, slide)
		if selected:
			p.slab(r.grow(6.), Color(edge, .29), slide)
		var tone: Color = p.TEAL if selected and not locked else p.BLUE
		p.plate(r, tone, edge, slide)
		var at: Vector2 = r.position + Vector2(49, 31)
		var ink: Color = p.GREY if locked else p.PAPER
		p.symbol(i, at, ink)
		p.text(label.to_upper(), at + Vector2(22, 8), 107, 22, ink)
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
	detail = detail.format(CloudImpact03.preview(d.actor, d.cursor == d.Action.LINK, d.breach))
	p.slab(Rect2(285, -116, 340, 100), Color(p.INK, .87), .339)
	p.slab(Rect2(301, -116, 321, 3), p.CYAN)
	p.text(move.to_upper(), Vector2(301, -87), 319, 19, p.MINT)
	p.text(detail, Vector2(290, -60), 319, 16)
	var hint: StringName = &"CLOUD__PAD" if pad else &"CLOUD__KEYS"
	p.text(tr(&"CLOUD__MOUSE" if mouse else hint), Vector2(287, -32), 311, 15, p.GOLD)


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
	var center := Vector2(103, -110)
	p.plate(Rect2(73, -143, 346, 75), p.NAVY, tone, .4)
	p.text(p.label(d).to_upper(), Vector2(163, -110), 214, 22, p.PAPER)
	var hint: String = tr(&"CLOUD__PARRY" if foe else &"CLOUD__BEAT")
	if d.perfect:
		hint = tr(&"CLOUD__BLOCK" if foe else &"CLOUD__PERFECT")
	elif d.pressed:
		hint = tr(&"CLOUD__EARLY")
	elif d.age >= d.contact:
		hint = tr(&"CLOUD__MISSED")
	elif lit:
		hint = tr(&"CLOUD__NOW")
	p.text(hint, Vector2(154, -85), 223, 16, tone)
	_canvas.draw_circle(center, 51, p.INK)
	_canvas.draw_circle(center, 47, p.BLUE)
	_canvas.draw_arc(center, 43, 0, TAU, 64, p.PAPER, 3., true)
	var radius: float = (
		43. + clampf(float(diff) / float(d.contact - d.flight.window), -.52, 1.) * 47.
	)
	if not d.pressed and d.age < d.contact:
		_canvas.draw_arc(center, radius, 0, TAU, 64, p.INK, 8., true)
		_canvas.draw_arc(center, radius, 0, TAU, 64, tone, 4., true)
	else:
		p.symbol(2 if foe else 0, center, tone)
		return
	var button: StringName = &"CLOUD__TAP_PAD" if pad else &"CLOUD__TAP"
	p.text(tr(&"CLOUD__CLICK" if mouse else button), center - Vector2(37, -7), 74, 20, tone)
