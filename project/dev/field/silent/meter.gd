extends RefCounted
## An ID card with two spendable action strokes, then five real click targets.
const LABELS: Array[StringName] = [
	&"SILENT__SHOOT", &"SILENT__AMBUSH", &"SILENT__PLAY", &"SILENT__WORK", &"SILENT__PASS"
]
const KEYS: Array[StringName] = [&"reload", &"car", &"melee", &"interact", &"cover"]
const ICONS := preload("res://dev/field/silent/icons.gd")
var _selected: int
var _can: bool
var _close: bool
var _busy: bool
var _halt: bool


func draw(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	_selected = s.orders.shot.nearest(s)
	_can = s.orders.can_act()
	_busy = s.orders.busy() or s.operating >= 0
	_halt = s.orders.patrol > 0 and (s.runner.target >= 0 or not s.runner.route.is_empty())
	_close = (
		_selected >= 0
		and s.runner.at.distance_to(s.watch.guards[_selected].at) <= s.orders.shot.GRIP
	)
	_portrait(h)
	for i: int in 5:
		_order(h, i)


func _portrait(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	var o: SilentOrders06 = s.orders
	var box := Rect2(21., 688., 290., 90.)
	h.badge(box, h.PAPER)
	h.plate(Rect2(24., 691., 92., 84.), Color("ad0e1e"), 9.)
	h.title(tr(&"SILENT__RIVET"), Rect2(126., 695., 81., 29.), 19)
	var status: StringName = &"SILENT__COVER" if s.runner.tucked else &"SILENT__OPEN"
	var sheltered: bool = s.runner.tucked
	if s.runner.loud:
		status = &"SILENT__RUSH"
	for g: SilentWarden06 in s.watch.guards:
		if sheltered and g.sees and not s.roof.screened(s.runner.at, g.at):
			sheltered = false
			status = &"SILENT__FLANKED"
	h.label(tr(status), Rect2(211., 696., 76., 24.), 15, h.MINT if sheltered else h.PAPER)
	for i: int in o.MAX_HP:
		h.plate(Rect2(126. + 23. * i, 728., 20., 12.), h.WARN if i < o.hp else h.OPAQUE, 3.)
	var used: float = o.available / o.STEP
	for i: int in 2:
		var width: float = 49. * clampf(used - i, 0., 1.)
		var r := Rect2(125. + 54. * i, 751., 49., 13.)
		h.plate(r, h.OPAQUE, 4.)
		if width > .1:
			r.size.x = width
			h.plate(r, h.MINT, 4.)
	var budget: float = o.available * o.pace(h.quick)
	var dist: String = tr(&"SILENT__AP").format({"n": String.num(budget, 1)})
	h.label(dist, Rect2(231., 745., 59., 22.), 16, h.PAPER)


func _enabled(s: SilentRun06, i: int) -> bool:
	if _busy:
		return _halt and i == 4
	match i:
		0:
			return _can and _selected >= 0
		1:
			return _can and s.orders.rounds > 0
		2:
			return _can and s.watch.charge == 0
		3:
			return s.roof.nearest(s.runner.at) >= 0 and s.watch.danger == 0
		_:
			return true


func _order(h: SilentHUD06, i: int) -> void:
	var pad: bool = InputDevice.shared().pad
	var key: StringName = KEYS[i]
	if pad and i == 4:
		key = &"menu_tab_prev"
	elif pad and i == 0:
		key = &"fire"
	var words: StringName = &"SILENT__CUT" if i == 0 and _close else LABELS[i]
	if i == 4 and _halt:
		words = &"SILENT__CANCEL"
	var enabled: bool = _enabled(h.state, i)
	var hot: bool = h.slot == i or (i == 0 and h.target >= 0 and h.slot < 0)
	var tone: Color = h.MINT if hot and enabled else h.PAPER
	if not enabled:
		tone = Color("b8b8b9")
	var box := h.action_box(i)
	var dark: Color = h.NIGHT if enabled else Color("26252d")
	var p: Vector2 = box.position
	h.plate(box.grow(4.), h.NIGHT)
	h.plate(box.grow(1.), tone)
	h.plate(box.grow(-1.6), dark if not hot else h.OPAQUE)
	var k := Rect2(p + Vector2(17., 9.), Vector2(36., 21.))
	h.plate(k, tone, 3.)
	h.label(ActionLabels.name_of(key, pad), k, 15, dark)
	ICONS.draw(h, p + Vector2(31., 53.), i, tone)
	var line := Rect2(p + Vector2(61., 9.), Vector2(103., 29.))
	h.label(tr(words), line, 19, tone)
	var cost := Rect2(p + Vector2(52., 43.), Vector2(111., 28.))
	h.label(_price(h.state, i), cost, 15, h.MINT if enabled else tone)


func _price(s: SilentRun06, i: int) -> String:
	if i == 0 and not _close:
		if s.orders.rounds == 0:
			return tr(&"SILENT__RELOAD")
		return tr(&"SILENT__AMMO").format({"n": s.orders.rounds})
	if i == 1:
		return tr(&"SILENT__END_ORDER")
	if i == 2 and s.watch.charge > 0:
		return tr(&"SILENT__COLD").format(
			{"n": floori(100. - 100. * s.watch.charge / s.watch.COOLDOWN)}
		)
	if i == 4:
		var price: StringName = &"SILENT__ROUTE" if _halt else &"SILENT__AP_AVAILABLE"
		return tr(price).format({"n": 2})
	return tr(&"SILENT__ONE_ACTION")
