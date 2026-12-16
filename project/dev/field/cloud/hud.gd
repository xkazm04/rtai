class_name CloudHud03
extends Control
## Painted headshots sit on one initiative strip. The status diamonds are
## the three radio links each crew member can restore for a peaceful ending.

var state: CloudBattle03
var mouse: bool
var actor_points: Array[Vector2] = []
var _pen: CloudInk03
var _menu: CloudCommands03
var _route := CloudRouteCard03.new()
var _pad: bool
var _selected: float
var _health: float = 1.


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pen = CloudInk03.new(self)
	_menu = CloudCommands03.new(self, _pen)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func pick(pointer: Vector2 = Vector2.INF) -> int:
	if state.stage != state.Stage.CHOOSE:
		return -1
	var p: Vector2 = pointer if pointer.is_finite() else get_local_mouse_position()
	if state.flight.unlocked(state) and _route.RECT.has_point(p):
		return _route.SWITCH
	return _menu.hover(p - Vector2(0, size.y), state.cursor)


func update(lens: CloudLens03, party: Array[CloudFighter03], enemy: CloudManta03) -> void:
	_pad = InputDevice.shared().pad
	actor_points.clear()
	for bot: CloudFighter03 in party:
		actor_points.append(lens.unproject_position(bot.head.global_position))
	actor_points.append(lens.unproject_position(enemy.prow.global_position))
	_health = move_toward(_health, float(state.hp[3]) / state.MAX_HP[3], .008)
	_selected = move_toward(_selected, float(state.actor), .19)
	queue_redraw()


func _draw() -> void:
	var d: CloudBattle03 = state
	if d.stage == d.Stage.END:
		_ending(d)
		return
	_order(d)
	_status(d)
	for i: int in 3:
		_pilot_card(d, i)
	draw_set_transform(Vector2(0, size.y))
	_menu.paint(d, _pad, mouse)
	draw_set_transform(Vector2.ZERO)
	_feedback(d)
	_route.draw(d, _pen, size)


func _order(d: CloudBattle03) -> void:
	var p := _pen
	p.slab(Rect2(15, 34, 724, 13), p.NAVY)
	p.slab(Rect2(18, 38, 732, 3), p.PAPER)
	p.diamond(Vector2(752, 39), 8, p.CYAN)
	p.diamond(Vector2(752, 39), 5, p.PAPER)
	p.slab(Rect2(0, 19, 116, 43), p.NAVY)
	for i: int in 2:
		p.arrow(
			Vector2(26 + i * 12 + sin(d.tick * .11) * 3., 39), 12, p.CYAN if i == 0 else p.PAPER
		)
	var x: float = 63.
	for i: int in d.watch.order.size():
		var id: int = d.watch.order[i]
		var foe: bool = id == 3
		var h: float = 52. if i < 4 else 34.
		var w: float = h * 1.72
		var at := Vector2(x, 40. - h * .5)
		var edge: Color = p.HOT if foe else p.PAPER
		if i == 0:
			edge = p.GOLD if foe else p.CYAN
			p.slab(Rect2(at, Vector2(w, h)).grow(4.), Color(edge, .43))
		p.plate(Rect2(at, Vector2(w, h)), p.INK, edge)
		p.avatar(id, at + Vector2(h * .254, 1.), h * 1.024)
		x += w - .29 * h


func _status(d: CloudBattle03) -> void:
	var p := _pen
	var x := size.x - 334.
	var tone: Color = p.ROSE if d.angry else p.GOLD
	p.plate(Rect2(x, 14, 316, 61), p.NAVY, tone)
	var title: String = tr(&"CLOUD__RAGE" if d.angry else &"CLOUD__DAYSTAR")
	p.text(title.to_upper(), Vector2(x + 30, 42), 178, 18, tone)
	p.text(str(d.hp[3]), Vector2(x + 212, 42), 73, 21)
	p.slab(Rect2(x + 27, 52, 248, 11), p.INK)
	p.slab(Rect2(x + 27, 52, 243 * _health + 5, 11), p.PAPER)
	if d.hp[3] > 0:
		p.slab(Rect2(x + 27, 52, 243 * float(d.hp[3]) / d.MAX_HP[3] + 5, 11), tone)
		_projection(d, x, tone)
	p.slab(Rect2(x + 34, 77, 239, 29), Color(p.INK, .93))
	var move: int = d.kind if d.actor == d.FOE else d.tell()
	var target: int = d.victim if d.actor == d.FOE else d.target()
	var nameplate: String = tr(&"CLOUD__ALL") if move == d.Action.TIDE else tr(p.NAMES[target])
	var details: Dictionary[String,String] = {"move": p.attack_name(d, move), "target": nameplate}
	p.text(tr(&"CLOUD__TELL").format(details), Vector2(x + 43, 97), 214, 16)
	if d.cover or d.breach:
		var buff: String = tr(&"CLOUD__STATUS" if d.cover else &"CLOUD__BREAK")
		p.slab(Rect2(x - 87, 74, 126, 29), p.BLUE)
		p.text(buff, Vector2(x - 82, 95), 112, 15, p.CYAN)


func _projection(d: CloudBattle03, x: float, tone: Color) -> void:
	if d.stage != d.Stage.CHOOSE or d.cursor == d.Action.COVER:
		return
	var link: bool = d.cursor == d.Action.LINK
	if link and (d.actor == 1 or d.energy[d.actor] < d.NEED):
		return
	var hit: int = CloudImpact03.amount(d.actor, link, false, d.breach)
	var hp: int = maxi(0, d.hp[3] - hit)
	var length: float = 243. / d.MAX_HP[3]
	var start: float = x + 27. + length * hp
	var ink: Color = tone.lerp(_pen.INK, .64 + .23 * cos(d.tick * .163))
	_pen.slab(Rect2(start, 52, (d.hp[3] - hp) * length + 5., 11), ink)


func _pilot_card(d: CloudBattle03, i: int) -> void:
	var p := _pen
	var active: bool = d.actor == i
	var lift: float = maxf(0., 1. - absf(_selected - i))
	var x: float = size.x - 628. + i * 194.
	var y: float = size.y - 106. - 10. * lift
	var outline: Color = p.CYAN if active else p.PAPER
	var alive: bool = d.hp[i] > 0
	if not alive:
		outline = p.ROSE
	p.plate(Rect2(x, y, 222, 93), p.BLUE if active else p.NAVY, outline)
	p.avatar(i, Vector2(x + 29, y - 26), 82, p.PAPER if alive else Color("697392"))
	p.text(tr(p.NAMES[i]), Vector2(x + 106, y + 21), 95, 16)
	p.text(str(d.hp[i]), Vector2(x + 110, y + 47), 67, 19, p.MINT if alive else p.ROSE)
	for j: int in 3:
		var pip := Vector2(x + 129 + 18 * j, y - 1)
		p.diamond(pip, 8, p.INK)
		p.diamond(pip, 5, p.CYAN if j < d.tuned[i] else p.GREY)
	var hp: float = float(d.hp[i]) / d.MAX_HP[i]
	p.meter(Vector2(x + 29, y + 55), 157, 12, hp, p.MINT if hp > .31 else p.ROSE)
	CloudWarning03.risk(d, p, i, Vector2(x + 29, y + 55))
	p.meter(Vector2(x + 22, y + 72), 130, 10, d.energy[i] * .01, p.HOT)
	p.slab(Rect2(x + 98, y + 71, 3, 12), p.PAPER, 0.)
	p.text(str(d.energy[i]), Vector2(x + 147, y + 83), 31, 13, p.GOLD)


func _feedback(d: CloudBattle03) -> void:
	var p := _pen
	if d.stage == d.Stage.CHOOSE:
		var point: Vector2 = actor_points[d.actor] - Vector2(0, 78. + 4. * sin(d.tick * .143))
		p.diamond(point, 11, p.INK)
		p.diamond(point, 8, p.CYAN)
		if d.turns <= 3 or d.age > 128:
			p.slab(Rect2(26, 79, 343, 34), Color(p.INK, .921))
			p.text(tr(&"CLOUD__GOAL"), Vector2(39, 102), 311, 16, p.PAPER)
		return
	if d.actor == d.FOE and d.age < d.contact:
		CloudWarning03.lock(d, p, actor_points)
	for i: int in 4:
		var delta: int = d.change[i]
		if delta == 0:
			continue
		var rise: float = d.age - d.contact
		var point: Vector2 = actor_points[i] - Vector2(0, 68 + rise * 1.16)
		point = point.clamp(Vector2(74, 135), size - Vector2(74, 202))
		var ink: Color = p.MINT if delta > 0 else (p.GOLD if i == 3 else p.ROSE)
		p.pop("%+d" % delta, point, 33 + roundi(11. * exp(-rise * .194)), ink)


func _ending(d: CloudBattle03) -> void:
	if d.age < 24:
		return
	var title: StringName = &"CLOUD__TUNED" if d.healed else &"CLOUD__WON"
	if d.finisher == &"loss":
		title = &"CLOUD__LOST"
	var x := size.x * .5
	var y := size.y * .807
	var tint: Color = _pen.CYAN if d.healed else _pen.GOLD
	if d.finisher == &"loss":
		tint = _pen.ROSE
	_pen.plate(Rect2(x - 236, y, 472, 72), _pen.NAVY, tint)
	_pen.text(tr(title), Vector2(x - 208, y + 48), 416, 30)
	var recap: StringName = &"CLOUD__HARD_RECAP" if d.flight.active else &"CLOUD__RECAP"
	var line: String = tr(recap).format({"turns": d.turns, "boosts": d.on_time})
	_pen.slab(Rect2(x - 184, y + 70, 331, 33), Color(_pen.INK, .93))
	_pen.text(line, Vector2(x - 177, y + 93), 317, 17, tint)
