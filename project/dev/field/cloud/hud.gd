class_name CloudHud03
extends Control
## Painted headshots sit on one initiative strip. The status diamonds are
## the three radio links each crew member can restore for a peaceful ending.

var state: CloudBattle03
var mouse: bool
var actor_points: Array[Vector2] = []
var _pen: CloudInk03
var _cards := preload("cards.gd").new()
var _dispatch := CloudDispatch03.new()
var _menu: CloudCommands03
var _route := CloudRouteCard03.new()
var _pad: bool
var _lift: Array[float] = [0., 0., 0.]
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
	_dispatch.record(state)
	actor_points.clear()
	for bot: CloudFighter03 in party:
		actor_points.append(lens.unproject_position(bot.head.global_position))
	actor_points.append(lens.unproject_position(enemy.prow.global_position))
	_health = move_toward(_health, float(state.hp[3]) / state.MAX_HP[3], .008)
	for i: int in 3:
		_lift[i] = move_toward(_lift[i], float(state.actor == i), .116)
	queue_redraw()


func _draw() -> void:
	var d: CloudBattle03 = state
	if d.stage == d.Stage.END:
		_dispatch.ending(d, _pen, size)
		return
	if d.finisher.is_empty():
		_cards.order(d, _pen)
		_status(d)
	for i: int in 3:
		_cards.party(d, _pen, i, size, _lift[i])
	draw_set_transform(Vector2(0, size.y))
	_menu.paint(d, _pad, mouse)
	draw_set_transform(Vector2.ZERO)
	_feedback(d)
	_dispatch.radio(d, _pen)
	_route.draw(d, _pen, size)


func _status(d: CloudBattle03) -> void:
	var p := _pen
	var x := size.x - 334.
	var tone: Color = p.ROSE if d.angry else p.GOLD
	p.plate(Rect2(x, 13, 316, 61), p.NAVY, tone)
	p.film.glaze(Rect2(x + 10, 17, 31, 53), tone, p.HOT)
	p.slab(Rect2(x + 15, 17, 28, 53), p.INK)
	p.film.glaze(Rect2(x + 20, 17, 28, 53), tone, p.HOT)
	var title: String = tr(&"CLOUD__RAGE" if d.angry else &"CLOUD__DAYSTAR")
	p.text(title.to_upper(), Vector2(x + 59, 42), 155, 19, tone)
	p.text(str(d.hp[3]), Vector2(x + 212, 42), 73, 24)
	p.slab(Rect2(x + 27, 52, 248, 11), p.INK)

	if d.hp[3] > 0:
		p.meter(Vector2(x + 27, 52), 248, 11, float(d.hp[3]) / d.MAX_HP[3], tone)
		_projection(d, x, tone)
		_trail(d, x)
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


func _trail(d: CloudBattle03, x: float) -> void:
	var length: float = 243. * float(d.hp[3]) / d.MAX_HP[3]
	var lead: float = 243. * _health - length
	if lead > .2:
		_pen.slab(Rect2(x + 27 + length, 52, 5. + lead, 11), _pen.PAPER)


func _projection(d: CloudBattle03, x: float, tone: Color) -> void:
	if d.stage != d.Stage.CHOOSE or d.cursor == d.Action.COVER:
		return
	var link: bool = d.cursor == d.Action.LINK
	if link and (d.actor == 1 or d.energy[d.actor] < d.NEED):
		return
	var hit: int = CloudImpact03.amount(d.actor, link, false, d.breach)
	if d.cursor == d.Action.SCRAP:
		if d.salvage.locked(d, d.cursor):
			return
		hit = d.salvage.damage(d, false)
	var hp: int = maxi(0, d.hp[3] - hit)
	var length: float = 243. / d.MAX_HP[3]
	var start: float = x + 27. + length * hp
	var ink: Color = tone.lerp(_pen.INK, .64 + .23 * cos(d.tick * .163))
	_pen.slab(Rect2(start, 52, (d.hp[3] - hp) * length + 5., 11), ink)


func _feedback(d: CloudBattle03) -> void:
	var p := _pen
	if d.stage == d.Stage.CHOOSE:
		var point: Vector2 = actor_points[d.actor] - Vector2(0, 78. + 4. * sin(d.tick * .143))
		p.film.crosshair(point, p.CYAN)
		return
	if d.actor == d.FOE and d.age < d.contact:
		CloudWarning03.lock(d, p, actor_points)
	for i: int in 4:
		var delta: int = d.change[i]
		if delta == 0:
			continue
		var rise: float = d.age - d.contact
		var point: Vector2 = actor_points[i] - Vector2(0, 68 + rise * 1.16)
		if delta > 0 and d.actor == 1:
			point.x += [-.0, -.96, -1.34][i] * 78.
			point.y += 18. * float(i == 2)
		point = point.clamp(Vector2(74, 135), size - Vector2(74, 202))
		var ink: Color = p.MINT if delta > 0 else (p.GOLD if i == 3 else p.ROSE)
		p.pop("%+d" % delta, point, 33 + roundi(11. * exp(-rise * .194)), ink)
