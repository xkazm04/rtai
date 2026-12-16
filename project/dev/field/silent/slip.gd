extends RefCounted
## Short dispatch signals. Colour is reinforced with a verb and the search gauge.
const POST: Array[StringName] = [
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
var _pointer: String = ""


func draw(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	var pad: bool = InputDevice.shared().pad
	if _help.is_empty() or _pad != pad:
		_pad = pad
		_help = ActionLabels.with_keys(tr(&"SILENT__PAD" if pad else &"SILENT__KEYS"), pad)
		_usage = ActionLabels.with_keys(tr(&"SILENT__USE"), pad)
		_pointer = ActionLabels.with_keys(tr(&"SILENT__TAP"))
	if s.recall.focus() > .15 and s.runner.speed < .1 and not s.survey:
		_report(h)
		return
	_goal(h)
	if s.watch.peak > .095 or s.watch.danger > 0 or s.watch.relief > 0:
		_warning(h)
	elif s.tick < h.notice_until and s.operating < 0:
		var status := Rect2(879., 23., 376., 43.)
		h.badge(status, h.AMBER)
		h.label(h.notice, status.grow(-6.), 17, h.PAPER)
	if s.operating >= 0:
		_using(h, s.roof.marks[s.operating], true)
	elif s.roof.nearest(s.runner.at) >= 0 and s.watch.danger == 0:
		_using(h, s.roof.marks[s.roof.nearest(s.runner.at)], false)
	elif s.survey or s.tick < 471 or s.runner.speed < .047:
		var r := Rect2(302., 725., 743., 42.)
		h.badge(r, h.BLUE)
		h.label(_help, r.grow(-8.), 17, h.PAPER)
		if s.tick >= 145 and not pad and (s.runner.travelled < .04 or s.survey):
			var tap := Rect2(419., 681., 508., 34.)
			h.plate(tap, Color(h.NIGHT, .94))
			h.label(_pointer, tap.grow(-5.), 16, h.BLUE)
	_hint(h)
	_report(h)


func _goal(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	var title: String = tr(&"SILENT__APRON")
	if s.sector == 1:
		title = (
			tr(&"SILENT__RECORDS").format({"n": s.papers}) if s.papers < 2 else tr(&"SILENT__FILES")
		)
	elif s.sector == 2:
		title = tr(&"SILENT__PIER")
	var r := Rect2(23., 23., 377., 47.)
	h.badge(r, h.MINT)
	h.plate(Rect2(27., 27., 67., 39.), h.OPAQUE)
	var floor_id: String = tr(&"SILENT__INDEX").format({"n": s.sector + 1})
	h.label(floor_id, Rect2(25., 24., 71., 45.), 18, h.AMBER)
	h.label(title, Rect2(103., 23., 284., 47.), 18)


func _using(h: SilentHUD06, p: SilentMark06, running: bool) -> void:
	var r := Rect2(464., 708., 352., 56.)
	var shade: Color = h.AMBER if running else h.MINT
	h.badge(r, shade)
	if p.kind == SilentMark06.Kind.RELAY:
		_offer(h)
	var caption: String = tr(POST[p.kind])
	if not running:
		caption = _usage.format({"task": caption})
	h.label(caption, Rect2(475., 711., 330., 38.), 19)
	var progress: float = h.state.press / float(p.duration) if running else 1.
	h.plate(Rect2(489., 749., 302., 6.), Color("304263"), 3.)
	h.plate(Rect2(489., 749., maxf(1., 302. * progress), 6.), shade, 3.)


func _warning(h: SilentHUD06) -> void:
	var w: SilentWatch06 = h.state.watch
	var r := Rect2(914., 23., 341., 52.)
	var alert: bool = w.danger > 0
	var colour: Color = h.WARN if alert else h.AMBER
	var copy: String = tr(&"SILENT__HIDE" if alert else &"SILENT__SEEN")
	if not alert and w.dispatch.shared_for > 0:
		copy = tr(&"SILENT__CALLED")
	var fraction: float = w.danger / 162. if alert else w.peak
	if alert and w.hidden_for > 0:
		copy = tr(&"SILENT__WAIT")
		fraction = w.hidden_for / float(w.HIDE_TICKS)
		colour = h.BLUE
	elif w.relief > 0:
		copy = tr(&"SILENT__SAFE")
		fraction = 1.
		colour = h.MINT
	h.badge(r, colour)
	h.label(copy, Rect2(925., 24., 302., 37.), 18, colour)
	h.plate(Rect2(936., 61., 292. * fraction, 6.), colour, 3.)


func _hint(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	var colour: Color = h.BLUE
	var copy: String = ""
	if s.watch.danger > 0 or s.watch.relief > 0:
		copy = tr(&"SILENT__REPORTS").format({"n": s.watch.reports})
		colour = h.WARN if s.watch.danger > 0 else h.AMBER
	elif s.watch.disabled > 0:
		copy = tr(&"SILENT__SOFT").format({"n": ceili(s.watch.disabled / 60.)})
		colour = h.MINT
	elif s.watch.charge > 0:
		copy = tr(&"SILENT__RECHARGE").format({"n": ceili(s.watch.charge / 60.)})
	elif s.survey or s.runner.speed < .1:
		copy = tr(&"SILENT__READY")
	if not copy.is_empty():
		var r := Rect2(1088., 727., 166., 37.)
		h.plate(r, Color(h.NIGHT, .919))
		h.label(copy, r.grow(-4.), 16, colour)


func _offer(h: SilentHUD06) -> void:
	var order: SilentRecall06 = h.state.recall
	var progress: float = order.holds / float(order.COMMIT)
	var prompt := Rect2(371., 650., 538., 47.)
	h.badge(prompt, h.WARN)
	var copy: String = ActionLabels.with_keys(tr(&"SILENT__CRUSH"), _pad)
	if order.holds >= order.COMMIT:
		copy = tr(&"SILENT__ARMED")
	h.label(copy, Rect2(386., 651., 508., 34.), 17)
	h.plate(Rect2(392., 686., maxf(1., progress * 496.), 4.), h.WARN)


func _report(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	if s.watch.danger > 0 or s.watch.peak > .095 or s.survey:
		return
	var copy: String
	if s.recall.age >= s.recall.IMPACT and s.recall.age < 185:
		copy = Loc.t(&"SILENT__RECEIPT")
	elif s.tick >= 24 and s.tick < 215:
		copy = Loc.t(&"SILENT__HIRE")
	elif s.watch.dispatch.shared_for > 0 and s.watch.relief == 0:
		copy = tr(&"SILENT__CALLED")
	else:
		return
	var r := Rect2(421., 26., 438., 41.)
	h.badge(r, h.AMBER)
	h.label(copy, r.grow(-6.), 17)
