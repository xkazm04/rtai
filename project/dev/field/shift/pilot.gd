extends RefCounted
## Same destination orders, dialogue keys and calibration inputs as a live driver.
## Talk at a reading pace, help every member, take the signed witness slip,
## then present the evidence instead of leaving a crewmate on the hook.
var _hold: bool = false
var _rest: int = 0


func read(c: ShiftCase01) -> ShiftCommand01:
	var cmd := ShiftCommand01.new()
	match c.mode:
		ShiftCase01.Mode.TALK:
			_answer(c, cmd)
		ShiftCase01.Mode.WALK:
			_walk(c, cmd)
		ShiftCase01.Mode.WORK:
			_work(c, cmd)
	return cmd


func _answer(c: ShiftCase01, cmd: ShiftCommand01) -> void:
	var reading: int = 132
	if c.page in [ShiftCase01.Page.FINDING, ShiftCase01.Page.PROVE, ShiftCase01.Page.TESTIFY]:
		reading = 177
	var choice: int = 0
	if c.page == ShiftCase01.Page.WITNESS:
		choice = 1
	if c.page == ShiftCase01.Page.FINDING and c.count == 3:
		choice = 1
	if c.page == ShiftCase01.Page.TESTIFY and c.leverage():
		choice = 2
	if (
		c.page
		in [
			ShiftCase01.Page.CROSS,
			ShiftCase01.Page.BLOWBACK,
			ShiftCase01.Page.CALL,
			ShiftCase01.Page.PAID
		]
	):
		reading = 203
	if c.age >= reading - 39 and c.row != choice:
		cmd.step = 1
	cmd.press = c.age >= reading
	_hold = false
	_rest = 0


func _walk(c: ShiftCase01, cmd: ShiftCommand01) -> void:
	if not c.quay.steps.is_empty() or c.age < 37:
		return
	if c.quay.open:
		cmd.site = c.quay.gate
	elif not c.evidence[1]:
		cmd.site = ShiftQuay01.Site.COLD
	elif not c.evidence[2]:
		cmd.site = ShiftQuay01.Site.SCALE
	elif c.signer < 0:
		cmd.site = ShiftQuay01.Site.CAFE
	elif not c.evidence[3]:
		cmd.site = ShiftQuay01.Site.TRAM
	else:
		cmd.site = ShiftQuay01.Site.DESK


func _work(c: ShiftCase01, cmd: ShiftCommand01) -> void:
	var t := c.trades
	if c.age < 48:
		return
	if _rest > 0:
		_rest -= 1
		return
	var diff: float = t.target - t.cursor
	if c.site == ShiftQuay01.Site.COLD:
		cmd.press = absf(diff) < .052
	elif c.site == ShiftQuay01.Site.SCALE:
		cmd.hold = diff > .023
		if _hold and not cmd.hold:
			_rest = 29
		_hold = cmd.hold
	else:
		cmd.motion.x = signf(diff)
		cmd.press = absf(diff) < .03
	if cmd.press:
		_rest = 32
