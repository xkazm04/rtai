extends RefCounted
## Announce the switch to a race-only finish on missing too many crowns.
var horn_key: String
var _display: String
var _meter_cue: int = 0
var _changed: int = 0
var _pursuit: int = -1
var _hint: String = ""
var _gas: String = ""
var _release: String = ""
var _pad: bool = false


func sync(chase: ExitChase04) -> void:
	if chase.collected == ExitChase04.PACKETS and chase.caught == 32:
		_meter_cue = 148
	else:
		_meter_cue = maxi(0, _meter_cue - 1)
	if _pursuit < 0 and _last_chance(chase):
		_pursuit = chase.tick
	_changed = maxi(0, _changed - 1)
	if InputDevice.shared().pad != _pad:
		bind_actions()
		_changed = 142


func message(chase: ExitChase04) -> String:
	var label: String = ""
	if chase.tick < 220:
		label = _hint
	elif chase.truck - chase.s > 78. and chase.collected < ExitChase04.PACKETS:
		label = _gas
	elif chase.tick < 440:
		label = tr(&"EXIT04__TASK").format({"n": ExitChase04.PACKETS})
	elif chase.tick < 652:
		label = _display
	elif chase.s > ExitRoad04.FORK - 185. and chase.s < ExitRoad04.FORK:
		label = tr(&"EXIT04__FORK")
	elif _meter_cue > 0:
		label = tr(&"EXIT04__GOT")
	elif _changed > 0:
		label = _hint
	elif _pursuit >= 0 and (chase.tick < _pursuit + 210 or chase.s > 2460.):
		label = tr(&"EXIT04__TAIL")
	elif chase.s > 2480. and chase.s < 2650.:
		label = tr(&"EXIT04__FINAL")
	elif chase.drifting and chase.charged() and chase.tick < 1020:
		label = _release
	return label


func bind_actions() -> void:
	_pad = InputDevice.shared().pad
	var key: StringName = &"EXIT04__STICK" if _pad else &"EXIT04__KEYS"
	horn_key = ActionLabels.name_of(&"car", _pad)
	_display = ActionLabels.with_keys(tr(&"EXIT04__HORN"), _pad)
	_hint = ActionLabels.with_keys(tr(key), _pad)
	_release = ActionLabels.with_keys(tr(&"EXIT04__CHARGE"), _pad)
	var throttle: String = ActionLabels.name_of(&"fire" if _pad else &"move_up", _pad)
	_gas = tr(&"EXIT04__LOSING").format({"key": throttle})


func _last_chance(chase: ExitChase04) -> bool:
	if chase.s < ExitRoad04.JOIN or chase.collected >= ExitChase04.PACKETS:
		return false
	var potential: int = chase.collected
	var schedule: ExitFreight04 = chase.freight
	for i: int in range(schedule.next, schedule.items.size()):
		if schedule.items[i].kind == ExitFreight04.Kind.PARCEL:
			potential += 1
	return potential < ExitChase04.PACKETS
