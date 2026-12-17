extends RefCounted
## Only the five stops the party can visit before a verdict. A closed file
## returns the crew to its old route. A new destination replaces that route.
const TAB := Rect2(938, 14, 319, 58)
const COVER := Rect2(164, 40, 952, 720)
const STOPS: Array[int] = [1, 2, 3, 4, 0]
const HINT: Array[StringName] = [&"SHIFT__CASE_CLINIC", &"SHIFT__CASE_SCALE", &"SHIFT__CASE_WIRE"]
var active: bool
var manual: bool
var hot: bool
var selected: int
var sheet := preload("res://dev/field/shift/folio.gd").new()
var _held: bool


func slot(i: int) -> Rect2:
	return Rect2(244, 151 + i * 101, 792, 92)


func inspect(
	h: ShiftHUD01, cmd: ShiftCommand01, point: Vector2, click: bool, changed: bool
) -> bool:
	var toggle: bool = cmd.toggle_book
	if click or changed:
		hot = TAB.has_point(point)
	if cmd.step != 0 or toggle:
		hot = false
	if _held:
		_held = cmd.motion.length_squared() > .014
		cmd.motion = Vector2.ZERO
	if h.state.quay.open:
		active = false
		return false
	if toggle or (hot and click):
		active = not active
		selected = _initial(h.state)
	elif not active:
		return false
	elif cmd.back or (click and not COVER.has_point(point)):
		active = false
	else:
		_browse(cmd, point, click, changed)
	_held = not active and cmd.motion.length_squared() > .014
	cmd.study = cmd.site < 0
	cmd.motion = Vector2.ZERO
	cmd.press = false
	return true


func _browse(cmd: ShiftCommand01, point: Vector2, click: bool, changed: bool) -> void:
	var hit: bool = false
	if click or changed:
		for i: int in STOPS.size():
			if slot(i).has_point(point):
				selected = i
				hit = true
				break
	if cmd.step:
		selected = posmod(selected + cmd.step, STOPS.size())
	if cmd.press or (click and hit):
		cmd.site = STOPS[selected]
		active = false


func _initial(c: ShiftCase01) -> int:
	for i: int in 3:
		if not c.evidence[i + 1]:
			return i
	return 3 if c.signer < 0 and (c.trust[1] or c.trust[2]) else 4


func ready(c: ShiftCase01, i: int) -> bool:
	if i < 3:
		return c.evidence[i + 1]
	if i == 3:
		return c.signer >= 0
	return c.count >= 2 or c.signer >= 0


func face(c: ShiftCase01, i: int) -> int:
	if i == 3:
		return c.signer if c.signer >= 0 else (2 if c.trust[2] and not c.trust[1] else 1)
	return 3 if i == 4 else ShiftQuay01.SPECIALIST[i + 1]


func clue(h: ShiftHUD01, i: int) -> String:
	var c := h.state
	if i < 3:
		return Loc.t(h.scriptbook.NOTES[i]) if ready(c, i) else tr(HINT[i])
	if i == 3:
		return _witness(c)
	if c.leverage():
		return tr(&"SHIFT__CASE_AIR")
	if c.count >= 2:
		return tr(&"SHIFT__CASE_CLOCK")
	if c.signer >= 0:
		return tr(&"SHIFT__CASE_OWE")
	return tr(&"SHIFT__CASE_DON")


func _witness(c: ShiftCase01) -> String:
	if c.signer >= 0:
		return tr(&"SHIFT__CASE_PATCH" if c.signer == 1 else &"SHIFT__CASE_TOW")
	if c.trust[1] and c.trust[2]:
		return tr(&"SHIFT__CASE_DEN_BOTH")
	if c.trust[1] or c.trust[2]:
		return tr(&"SHIFT__ASK_PATCH" if c.trust[1] else &"SHIFT__ASK_TOW")
	return tr(&"SHIFT__CASE_DEN")
