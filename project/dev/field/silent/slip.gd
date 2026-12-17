extends RefCounted
## The three perforated slips carry the contract, initiative and alarm.
const POSTS: Array[StringName] = [
	&"SILENT__LIFT",
	&"SILENT__VENT",
	&"SILENT__TALLY",
	&"SILENT__STRIP",
	&"SILENT__RELAY",
	&"SILENT__BOAT"
]
var _pad: bool = false
var _help: String = ""
var _usage: String = ""
var _crush: String = ""


func draw(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	var pad: bool = InputDevice.shared().pad
	if _help.is_empty() or _pad != pad:
		_pad = pad
		_help = ActionLabels.with_keys(tr(&"SILENT__PAD_GUIDE" if pad else &"SILENT__GUIDE"), pad)
		_usage = ActionLabels.with_keys(tr(&"SILENT__USE"), pad)
		_crush = ActionLabels.with_keys(tr(&"SILENT__CRUSH"), pad)
	_goal(h)
	_round(h)
	_warning(h)
	if s.operating >= 0:
		_using(h, s.roof.marks[s.operating], true)
	elif s.roof.nearest(s.runner.at) >= 0 and s.watch.danger == 0 and not s.orders.busy():
		_using(h, s.roof.marks[s.roof.nearest(s.runner.at)], false)
	else:
		_hint(h)
	if s.watch.charge > 0:
		var ratio: float = minf(1., s.watch.charge / float(s.watch.COOLDOWN))
		var p := h.action_box(2).position
		h.plate(Rect2(p + Vector2(57., 69.), Vector2(101. * (1. - ratio) + .1, 4.)), h.MINT, 2.)


func _goal(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	var words: String = tr(&"SILENT__APRON")
	if s.sector == 1:
		words = (
			tr(&"SILENT__RECORDS").format({"n": s.papers}) if s.papers < 2 else tr(&"SILENT__FILES")
		)
	elif s.sector == 2:
		words = tr(&"SILENT__PIER")
	var r := Rect2(22., 22., 414., 53.)
	h.badge(r, h.PAPER)
	h.plate(Rect2(25., 25., 73., 47.), h.PAPER)
	var floor_id: String = tr(&"SILENT__INDEX").format({"n": s.sector + 1})
	h.title(floor_id.replace(" ", ""), Rect2(27., 26., 68., 44.), 22, h.NIGHT)
	h.label(words, Rect2(103., 24., 312., 47.), 18)


func _round(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	var player: bool = s.orders.patrol <= 0
	var caption: String = tr(&"SILENT__YOUR_MOVE" if player else &"SILENT__ENEMY")
	var shade: Color = h.MINT if player else h.WARN
	var box := Rect2(486., 16., 308., 65.)
	h.badge(box, shade)
	for i: int in 7:
		var p := box.position + Vector2(24. + i * 6., 67.)
		h.draw_line(p, p + Vector2(-7., 8. - i), h.NIGHT, 2.3, true)
	var label: String = tr(&"SILENT__TURN").format({"n": s.orders.turn})
	h.label(label, Rect2(503., 29., 80., 38.), 18)
	h.title(caption, Rect2(588., 30., 186., 36.), 24, shade)
	var done: float = 1. - s.orders.patrol / float(s.orders.PHASE)
	if not player and done > .0:
		h.plate(Rect2(518., 70., 243. * done, 4.), shade)


func _warning(h: SilentHUD06) -> void:
	var w: SilentWatch06 = h.state.watch
	var r := Rect2(844., 22., 414., 53.)
	var copy: String = tr(&"SILENT__SILENT")
	var colour: Color = h.PAPER
	var fraction: float = .0
	if w.danger > 0:
		copy = tr(&"SILENT__HIDE" if w.visible else &"SILENT__WAIT")
		colour = h.WARN
		fraction = w.danger / 162. if w.visible else w.hidden_for / float(w.HIDE_TICKS)
	elif w.peak > .095 or w.visible:
		copy = tr(&"SILENT__SEEN")
		fraction = w.peak
		colour = h.WARN
	elif w.relief > 0:
		copy = tr(&"SILENT__SAFE")
		colour = h.MINT
	elif w.disabled > 0:
		copy = tr(&"SILENT__SOFT").format({"n": ceili(w.disabled / 60.)})
		colour = h.MINT
	elif w.dispatch.shared_for > 0:
		copy = tr(&"SILENT__CALLED")
	h.badge(r, colour)
	h.label(copy, Rect2(863., 23., 257., 49.), 18, colour)
	if fraction > .001:
		h.plate(Rect2(869., 65., 240. * fraction, 4.), colour, 3.)
	var notices := Rect2(1132., 26., 120., 44.)
	h.plate(notices, h.WARN if w.reports > 0 else h.OPAQUE)
	h.label(tr(&"SILENT__ALARM").format({"n": w.reports}), notices.grow(-6.), 16, h.PAPER)


func _using(h: SilentHUD06, p: SilentMark06, running: bool) -> void:
	var r := Rect2(464., 610., 352., 56.)
	var shade: Color = h.PAPER if running else h.MINT
	h.badge(r, shade)
	if p.kind == SilentMark06.Kind.RELAY:
		_offer(h)
	var caption: String = tr(POSTS[p.kind])
	if not running:
		caption = _usage.format({"task": caption})
	h.label(caption, Rect2(475., 613., 330., 38.), 19)
	var progress: float = h.state.press / float(p.duration) if running else 1.
	h.plate(Rect2(489., 651., 302., 6.), h.OPAQUE, 3.)
	h.plate(Rect2(489., 651., maxf(1., 302. * progress), 6.), h.MINT, 3.)


func _offer(h: SilentHUD06) -> void:
	var order: SilentRecall06 = h.state.recall
	var progress: float = order.holds / float(order.COMMIT)
	var prompt := Rect2(371., 548., 538., 47.)
	h.badge(prompt, h.WARN)
	var copy: String = _crush if order.holds < order.COMMIT else tr(&"SILENT__ARMED")
	h.label(copy, Rect2(386., 550., 508., 34.), 17)
	h.plate(Rect2(392., 584., maxf(1., progress * 496.), 4.), h.WARN)


func _hint(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	var line: String
	if h.aiming:
		line = _aim_hint(h)
	elif s.tick < h.notice_until:
		line = h.notice
	elif h.slot == 0:
		var i: int = s.orders.shot.nearest(s)
		var cut: bool = (
			i >= 0 and s.runner.at.distance_to(s.watch.guards[i].at) <= s.orders.shot.GRIP
		)
		line = tr(&"SILENT__WARN_CUT" if cut else &"SILENT__WARN_CONTACT")
	elif h.slot == 1:
		line = tr(&"SILENT__OVER_CAPTION")
	elif h.slot == 2 and not _pad:
		line = ActionLabels.with_keys(tr(&"SILENT__WARN_CHIME"), _pad)
	elif h.slot == 4:
		line = tr(&"SILENT__WARN_TURN")
	elif s.survey or (s.tick < 143 and s.watch.peak < .035):
		line = _help
	elif s.orders.overwatch:
		line = tr(&"SILENT__OVER_CAPTION")
	elif s.recall.age >= s.recall.IMPACT and s.recall.age < 185:
		line = Loc.t(&"SILENT__RECEIPT")
	elif s.sector == 0 and s.tick >= 155 and s.tick < 298:
		line = Loc.t(&"SILENT__HIRE")
	elif (
		s.runner.speed < .04 and s.orders.patrol == 0 and h.target < 0 and not h.cursor.is_finite()
	):
		line = _help
	if line.is_empty():
		return
	var wide: bool = line == _help and not _pad
	var width: float = 714. if wide else 513.
	var r := Rect2(640. - width * .5, 632., width, 36.)
	h.plate(r.grow(2.), h.NIGHT)
	h.plate(r, h.PAPER)
	h.label(line, r.grow(-6.), 17, h.NIGHT)


func _aim_hint(h: SilentHUD06) -> String:
	var s: SilentRun06 = h.state
	if s.watch.charge > 0:
		return tr(&"SILENT__COOL")
	if not s.orders.can_act():
		return tr(&"SILENT__LOW")
	if not h.cursor.is_finite():
		return tr(&"SILENT__DECK")
	if h.cursor.distance_to(s.runner.at) > s.watch.CHIME_RANGE:
		return tr(&"SILENT__RANGE")
	return ActionLabels.with_keys(tr(&"SILENT__AIM"), false)
