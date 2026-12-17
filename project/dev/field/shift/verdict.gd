extends RefCounted
## Declaring a false time leads to a warning. A second false statement locks
## the lift, so even a player who lacks documents can choose to take a risk.

const FOLLOW_UP: Array[int] = [
	ShiftCase01.Page.FINDING,
	ShiftCase01.Page.ENDORSE,
	ShiftCase01.Page.REFUSAL,
	ShiftCase01.Page.FAVOR
]


func answer(c: ShiftCase01) -> void:
	if c.page == ShiftCase01.Page.TESTIFY and c.row == 2 and c.leverage():
		c.talk(ShiftCase01.Page.CROSS)
	elif c.page == ShiftCase01.Page.CROSS:
		_cross(c)
	elif c.page == ShiftCase01.Page.DENIED:
		c.outcome = &"loss"
	elif c.page in [ShiftCase01.Page.BLOWBACK, ShiftCase01.Page.CALL]:
		_recruit(c)
	elif c.page in [ShiftCase01.Page.CLEARED, ShiftCase01.Page.BONDED, ShiftCase01.Page.PAID]:
		c.quay.unlock(c.debt)
		c.leave()
	elif c.row == 2:
		c.leave()
	elif c.page in FOLLOW_UP:
		_follow(c)
	elif c.page == ShiftCase01.Page.WITNESS:
		_witness(c)
	elif c.page == ShiftCase01.Page.CHALLENGE:
		if c.row == 0:
			var ready: bool = c.dossier.supports(ShiftCase01.RECORDS, 2)
			c.talk(ShiftCase01.Page.TESTIFY if ready else ShiftCase01.Page.PROVE)
		else:
			c.talk(ShiftCase01.Page.OWE if c.signer >= 0 else ShiftCase01.Page.FAVOR)
	elif c.page == ShiftCase01.Page.PROVE and c.row == 0:
		c.quay.go_to(ShiftQuay01.Site.SCALE if c.evidence[1] else ShiftQuay01.Site.COLD)
		c.leave()
	elif c.page == ShiftCase01.Page.TESTIFY and c.row == 0:
		c.hire(ShiftCase01.Hire.BRINE)
		c.talk(ShiftCase01.Page.CLEARED)
	elif c.page == ShiftCase01.Page.OWE and c.row == 0:
		c.debt = true
		c.trust[c.signer] = false
		c.hire(ShiftCase01.Hire.BRINE)
		c.talk(ShiftCase01.Page.BONDED)
	elif c.row == 0:
		c.leave()
	else:
		c.talk(ShiftCase01.Page.DENIED if c.warned else ShiftCase01.Page.WARNING)
		c.warned = true


func _recruit(c: ShiftCase01) -> void:
	if c.page == ShiftCase01.Page.BLOWBACK:
		match c.row:
			0:
				c.caller = ShiftCase01.Hire.FUSE
			1:
				c.caller = ShiftCase01.Hire.GILT
			2:
				c.caller = ShiftCase01.Hire.CREW
		c.sound = &"objective_ping"
		c.talk(ShiftCase01.Page.CALL)
	elif c.row == 0:
		c.hire(c.caller)
		c.talk(ShiftCase01.Page.PAID)
	else:
		c.talk(ShiftCase01.Page.BLOWBACK)


func _follow(c: ShiftCase01) -> void:
	if c.row == 1:
		if c.page == ShiftCase01.Page.REFUSAL and c.trust[_mate(c)]:
			c.signer = _mate(c)
			c.talk(ShiftCase01.Page.ENDORSE)
			return
		c.quay.go_to(referral(c))
	c.leave()


func _cross(c: ShiftCase01) -> void:
	if c.row == 0 and c.leverage():
		c.aired = 0
		c.dossier.record(&"broadcast")
		c.sound = &"servo_horn"
		c.talk(ShiftCase01.Page.BLOWBACK)
	elif c.row == 1:
		c.hire(ShiftCase01.Hire.BRINE)
		c.talk(ShiftCase01.Page.CLEARED)
	else:
		c.talk(ShiftCase01.Page.TESTIFY)


static func _mate(c: ShiftCase01) -> int:
	# Crew slot zero belongs to Rivet. Slots one and two work the collar reader and scales.
	return 2 if c.asked == 1 else 1


static func referral(c: ShiftCase01) -> int:
	if c.page == ShiftCase01.Page.FAVOR:
		return ShiftQuay01.Site.CAFE
	if c.page == ShiftCase01.Page.REFUSAL:
		var mate: int = _mate(c)
		if not c.evidence[c.asked]:
			return c.asked
		if not c.evidence[mate]:
			return mate
	return ShiftQuay01.Site.DESK


func _witness(c: ShiftCase01) -> void:
	c.asked = c.row + 1
	if c.trust[c.asked]:
		c.signer = c.asked
		c.talk(ShiftCase01.Page.ENDORSE)
	else:
		c.talk(ShiftCase01.Page.REFUSAL)


func choices(c: ShiftCase01) -> int:
	const P = ShiftCase01.Page
	match c.page:
		P.DENIED, P.CLEARED, P.BONDED, P.PAID:
			return 1
		P.BLOWBACK:
			return 3 if c.copied_key >= 0 else 2
		P.CALL, P.FAVOR, P.REFUSAL, P.ENDORSE, P.FINDING, P.RETRY:
			return 2
	return 3
