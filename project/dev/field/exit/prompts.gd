extends RefCounted
## Input hints follow the current device. Brief milestone messages yield to route warnings.
var _meter_cue: int = 0
var _hint: String = ""
var _pad: bool = false


func sync(chase: ExitChase04) -> void:
	if chase.collected == ExitChase04.PACKETS and chase.caught == 32:
		_meter_cue = 148
	else:
		_meter_cue = maxi(0, _meter_cue - 1)
	if InputDevice.shared().pad != _pad:
		bind_actions()


func message(chase: ExitChase04) -> String:
	var label: String = ""
	if chase.tick < 220:
		label = _hint
	elif chase.tick < 440:
		label = tr(&"EXIT04__TASK").format({"n": ExitChase04.PACKETS})
	elif chase.s > ExitRoad04.FORK - 185. and chase.s < ExitRoad04.FORK:
		label = tr(&"EXIT04__FORK")
	elif _meter_cue > 0:
		label = tr(&"EXIT04__GOT")
	elif chase.truck - chase.s > 78. and chase.collected < ExitChase04.PACKETS:
		label = tr(&"EXIT04__LOSING")
	elif chase.s > 2480. and chase.s < 2650.:
		label = tr(&"EXIT04__FINAL")
	elif chase.drifting and chase.charge > .45 and chase.tick < 1020:
		label = ActionLabels.with_keys(tr(&"EXIT04__CHARGE"), _pad)
	return label


func bind_actions() -> void:
	_pad = InputDevice.shared().pad
	var key: StringName = &"EXIT04__STICK" if _pad else &"EXIT04__KEYS"
	_hint = ActionLabels.with_keys(tr(key), _pad)
