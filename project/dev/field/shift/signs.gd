extends RefCounted
## Project pennants above physical landmarks and keep distant objectives reachable
## by mouse. Their tails always point towards the real position.
var _tips: Array[Vector2] = []
var _pad: bool = false
var _help: String = ""


func place(h: ShiftHUD01) -> void:
	var c: ShiftCase01 = h.state
	h.marks.clear()
	_tips.clear()
	for i: int in ShiftQuay01.SPOTS.size():
		var pos: Vector3 = c.quay.position3(i)
		pos.y = 4.65 if i >= 5 else 2.98
		var point: Vector2 = h.local(h.lens.unproject_position(pos))
		if h.lens.is_position_behind(pos):
			point = Vector2(640 + signf(pos.x - c.quay.at.x) * 488, 780.)
		var high: float = 127. if c.quay.open else 107.
		var mark: Vector2 = point.clamp(Vector2(179, high), Vector2(1189, 664))
		for j: int in i:
			if not c.quay.enabled(j):
				continue
			var other: Vector2 = h.marks[j]
			if absf(other.x - mark.x) < 150. and absf(other.y - mark.y) < 55.:
				mark.y += 56. if other.y < 412 else -56.
		if not c.quay.open and i < ShiftQuay01.Site.EXIT:
			mark = _separate(mark, h.marks)
		h.marks.append(mark)
		_tips.append(point)


# Two or more distant landmarks can hit the same corner. Preserve the ordinary
# offset when it clears the earlier labels, then take the nearest free edge.
func _separate(mark: Vector2, placed: Array[Vector2]) -> Vector2:
	if _free(mark, placed):
		return mark
	var best: Vector2 = mark
	var distance: float = INF
	for other: Vector2 in placed:
		if absf(other.x - mark.x) >= 150.:
			continue
		for offset: float in [-56., 56.]:
			var p := Vector2(mark.x, other.y + offset)
			if p.y < 107. or p.y > 664. or absf(mark.y - p.y) >= distance:
				continue
			if _free(p, placed):
				distance = absf(mark.y - p.y)
				best = p
	return best


func _free(mark: Vector2, placed: Array[Vector2]) -> bool:
	for other: Vector2 in placed:
		if absf(other.x - mark.x) < 150. and absf(other.y - mark.y) < 55.:
			return false
	return true


func draw(h: ShiftHUD01) -> void:
	var q: ShiftQuay01 = h.state.quay
	for i: int in h.marks.size():
		if q.enabled(i):
			_pin(h, i)
	_top(h)
	_bottom(h)


func _pin(h: ShiftHUD01, i: int) -> void:
	var p: Vector2 = h.marks[i]
	var c: ShiftCase01 = h.state
	var active: bool = c.quay.target == i or i == h.hovered or c.quay.nearest() == i
	var done: bool = (i in [1, 2, 3] and c.evidence[i]) or (i == 4 and c.signer >= 0)
	var tone: Color = h.MINT if active or done or i >= 5 else h.AMBER
	if done:
		tone = Color("98ebd0")
	var r := Rect2(p - Vector2(69, 18), Vector2(138, 36))
	var dir: Vector2 = p.direction_to(_tips[i])
	if p.distance_to(_tips[i]) < 9.:
		dir = Vector2.DOWN
	var start: Vector2 = p + Vector2(dir.x * 64., dir.y * 15.)
	var wing: Vector2 = dir.orthogonal() * 7.
	h.draw_colored_polygon(
		PackedVector2Array([start + wing, start + dir * 16., start - wing]), tone
	)
	h.fittings.tag(h, r, tone, active)
	h.label(tr(h.scriptbook.SITES[i]), r.grow(-8.), 18, tone if active or done else h.PALE)
	if done:
		h.fittings.lozenge(h, r.end - Vector2(4, 5), 10., tone)


func _top(h: ShiftHUD01) -> void:
	var r := Rect2(371, 11, 538, 65)
	h.fittings.frame(h, r)
	h.label(h.scriptbook.goal(h.state), r.grow(-22.), 22, h.PALE, true)
	if h.state.quay.open:
		return
	if h.book.manual:
		h.book.sheet.badge(h)
		return
	var count: String = tr(&"SHIFT__PROOFS").format({"n": h.state.count})
	if h.state.count == 3:
		count = tr(&"SHIFT__COMPLETE")
	var box := Rect2(1044, 23, 211, 40)
	h.fittings.tag(h, box, h.AMBER, false)
	h.label(count, Rect2(1051, 23, 122, 40), 19, h.PALE)
	for i: int in 3:
		var tint := h.MINT if i < h.state.count else Color("664053")
		h.fittings.lozenge(h, Vector2(1188 + 22 * i, 43), 10., tint)


func _bottom(h: ShiftHUD01) -> void:
	var pad: bool = InputDevice.shared().pad
	if _help.is_empty() or pad != _pad:
		_pad = pad
		_help = ActionLabels.with_keys(tr(&"SHIFT__PAD" if pad else &"SHIFT__KEYS"), pad)
	var rect := Rect2(206, 715, 868, 69)
	h.fittings.frame(h, rect)
	var tip: String = tr(&"SHIFT__CLICK") if not pad else h.scriptbook.goal(h.state)
	var closest: int = h.state.quay.nearest()
	if h.state.quay.open:
		tip = h.scriptbook.goal(h.state)
	elif closest >= 0:
		tip = tr(&"SHIFT__INSPECT").format({"site": tr(h.scriptbook.SITES[closest])})
		tip = ActionLabels.with_keys(tip, pad)
	h.label(_help, Rect2(243, 725, 401, 50), 18)
	h.label(tip, Rect2(688, 725, 347, 50), 18, h.MINT)
	h.fittings.lozenge(h, Vector2(663, 749), 10., h.AMBER)
