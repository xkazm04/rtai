extends RefCounted
## Declaring a false time leads to a warning. A second false statement locks
## the yard, so even a player who lacks documents can choose to take a risk.

const FOLLOW_UP: Array[int] = [
	ShiftCase01.Page.FINDING,
	ShiftCase01.Page.ENDORSE,
	ShiftCase01.Page.REFUSAL,
	ShiftCase01.Page.FAVOR
]


func answer(c: ShiftCase01) -> void:
	if c.page == ShiftCase01.Page.DENIED:
		c.outcome = &"loss"
	elif c.page in [ShiftCase01.Page.CLEARED, ShiftCase01.Page.BONDED]:
		c.quay.unlock(c.debt)
		c.leave()
	elif c.row == 2:
		c.leave()
	elif c.page in FOLLOW_UP:
		_follow(c)
	elif c.page == ShiftCase01.Page.WITNESS:
		c.asked = c.row + 1
		if c.trust[c.asked]:
			c.signer = c.asked
			c.talk(ShiftCase01.Page.ENDORSE)
		else:
			c.talk(ShiftCase01.Page.REFUSAL)
	elif c.page == ShiftCase01.Page.CHALLENGE:
		if c.row == 0:
			c.talk(ShiftCase01.Page.TESTIFY if c.count >= 2 else ShiftCase01.Page.PROVE)
		else:
			c.talk(ShiftCase01.Page.OWE if c.signer >= 0 else ShiftCase01.Page.FAVOR)
	elif c.page == ShiftCase01.Page.PROVE and c.row == 0:
		c.quay.go_to(ShiftQuay01.Site.SCALE if c.evidence[1] else ShiftQuay01.Site.COLD)
		c.leave()
	elif c.page == ShiftCase01.Page.TESTIFY and c.row == 0:
		c.talk(ShiftCase01.Page.CLEARED)
	elif c.page == ShiftCase01.Page.OWE and c.row == 0:
		c.debt = true
		c.trust[c.signer] = false
		c.talk(ShiftCase01.Page.BONDED)
	elif c.row == 0:
		c.leave()
	else:
		c.talk(ShiftCase01.Page.DENIED if c.warned else ShiftCase01.Page.WARNING)
		c.warned = true


func _follow(c: ShiftCase01) -> void:
	if c.row == 1:
		if c.page == ShiftCase01.Page.REFUSAL and c.trust[c.other_partner()]:
			c.signer = c.other_partner()
			c.talk(ShiftCase01.Page.ENDORSE)
			return
		c.quay.go_to(c.referral())
	c.leave()
