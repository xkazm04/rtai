extends RefCounted
## Crew history is attached to the person. The receipt is attached to the deal.
const RUST := Color("ff8264")


func member(h: ShiftHUD01, who: int, b: Rect2) -> void:
	var c := h.state
	if not c.available(who):
		h.plate(b.grow(-3.), Color(.18, .012, .032, .63), 11.)
		_band(h, b, &"SHIFT__CUSTODY", RUST)
	elif c.signer == who:
		_band(h, b, &"SHIFT__SIGNATORY", h.AMBER)
	elif who == 0 and c.copied_key >= 0:
		_band(h, b, &"SHIFT__KEY", h.AMBER)
	elif c.trust[who]:
		if who > 0 and c.signer < 0:
			_band(h, b, &"SHIFT__FAITH", h.MINT)
		else:
			h.jewel(b.end - Vector2(4, 4), h.MINT)


func _band(h: ShiftHUD01, b: Rect2, key: StringName, tone: Color) -> void:
	var r := Rect2(b.position.x + 3., b.end.y - 20., b.size.x - 6., 21.)
	h.plate(r.grow(2.), h.INK, 6.)
	h.fade(r, tone.lightened(.18), tone.darkened(.13), 5.)
	h.label(tr(key), r.grow(-2.), 15, h.INK)


func receipt(h: ShiftHUD01) -> void:
	var c := h.state
	if c.paid < 20 or c.presenting():
		return
	var employer: String = tr(&"SHIFT__OWN")
	var who: int = 2 + c.employer
	if c.employer != ShiftCase01.Hire.CREW:
		employer = tr(&"SHIFT__PARTNER").format({"boss": tr(h.scriptbook.NAMES[who])})
	var detail := tr(&"SHIFT__STAFF_FREE" if c.freed() else &"SHIFT__CARRY")
	if c.debt:
		detail = tr(&"SHIFT__BOUND")
	elif c.freed() and c.carries_gold():
		detail = tr(&"SHIFT__BOTH")
	var box := Rect2(962, 14, 293, 63)
	h.plate(box.grow(5.), h.INK)
	h.fade(box.grow(2.), h.PALE, h.AMBER, 11.)
	h.plate(box, h.NIGHT, 9.)
	h.label(employer, Rect2(976, 16, 265, 26), 17, h.PALE, true)
	h.label(detail, Rect2(976, 42, 265, 30), 18, RUST if c.debt else h.MINT)
