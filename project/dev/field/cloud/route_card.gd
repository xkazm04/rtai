class_name CloudRouteCard03
extends RefCounted
## A short idle leaves room to inspect the regular command first.
const SWITCH: int = -2
const RECT := Rect2(26., 119., 343., 34.)


func draw(d: CloudBattle03, p: CloudInk03, size: Vector2) -> void:
	if d.flight.unlocked(d):
		var title: String = tr(&"CLOUD__OPTION_FLARE" if d.flight.active else &"CLOUD__OPTION")
		p.plate(RECT, p.NAVY, p.HOT if d.flight.active else p.GOLD)
		p.text(title, Vector2(39, 142), 315, 16, p.PAPER)
		if d.flight.active:
			p.slab(Rect2(17, 155, 364, 31), p.INK)
			p.text(tr(&"CLOUD__STORM"), Vector2(30, 176), 333, 15, p.GOLD)
	if not d.flight.active:
		return
	p.slab(Rect2(size.x - 507, 19, 161, 39), p.NAVY)
	p.text(tr(&"CLOUD__HARD"), Vector2(size.x - 491, 46), 134, 18, p.ROSE)
	if d.stage == d.Stage.CAST and d.kind == d.Action.LANCE:
		_warning(d, p, size)


func _warning(d: CloudBattle03, p: CloudInk03, size: Vector2) -> void:
	var hint: String = tr(&"CLOUD__DRAIN")
	var tint: Color = p.GOLD
	if d.perfect:
		tint = p.MINT
	elif d.blocked:
		tint = p.CYAN
		hint = tr(&"CLOUD__GUARDED")
	if d.age >= d.contact:
		if d.flight.transfer:
			var amount: String = "%+d" % d.flight.transfer
			hint = tr(&"CLOUD__SHIFT").format({"n": amount})
		elif not d.blocked:
			hint = tr(&"CLOUD__NO_SHIFT")
	elif d.perfect:
		hint = tr(&"CLOUD__REVERSE")
	p.slab(Rect2(size.x - 312, 112, 267, 32), p.NAVY)
	p.text(hint, Vector2(size.x - 298, 134), 238, 16, tint)
