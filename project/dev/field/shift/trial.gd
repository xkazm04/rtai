class_name ShiftTrial01
extends RefCounted
## Three jobs, three different operations. Filled lights persist until a reset.
## An explicit guarantee lets Patch erase a miss or Tow widen the target.
const SLOTS: Array[float] = [.66, .24, .8, .42, .71, .31, .52, .79, .27]
var station: int
var count: int
var errors: int
var age: int
var cursor: float
var width: float
var pulse: int
var target: float
var sound: StringName
var insured: bool
var saved: bool
var solo: bool
var _speed: float
var _grip: bool


func start(id: int, expert: bool, trusted: bool, witness: int = -1) -> void:
	station = id
	insured = witness == 1
	saved = false
	solo = not expert
	count = 0
	errors = 0
	age = 0
	cursor = 0.
	pulse = 0
	_grip = false
	_speed = 0.
	width = .126 if expert else .089
	if witness == 2:
		width += .045
	if trusted:
		width += .023
	target = SLOTS[(station - 1) * 3]


func advance(cmd: ShiftCommand01) -> int:
	age += 1
	pulse = pulse - signi(pulse)
	sound = &""
	if station == ShiftQuay01.Site.COLD:
		cursor = (1. - cos(age * .034)) * .5
		if cmd.press:
			_read()
	elif station == ShiftQuay01.Site.SCALE:
		_winch(cmd)
	else:
		_signal(cmd)
	if errors >= 3:
		return -1
	return 1 if count >= 3 else 0


func _read() -> void:
	saved = false
	if absf(cursor - target) <= width:
		count += 1
		pulse = 18
		sound = &"cash_ding"
		if count < 3:
			target = SLOTS[(station - 1) * 3 + count]
	elif insured:
		insured = false
		saved = true
		pulse = -18
		sound = &"servo"
	else:
		errors += 1
		pulse = -18
		sound = &"ui_back"


func _winch(cmd: ShiftCommand01) -> void:
	if cmd.hold or cmd.press:
		_grip = true
		cursor = minf(1., cursor + .009)
	elif _grip:
		_grip = false
		_read()
		cursor = 0.


func _signal(cmd: ShiftCommand01) -> void:
	_speed = move_toward(_speed, cmd.motion.x * .011, .0012)
	cursor = clampf(cursor + _speed, 0., 1.)
	if cmd.destination.is_finite():
		cursor = clampf(cmd.destination.x, 0., 1.)
		_speed = 0.
	if cmd.press:
		_read()
