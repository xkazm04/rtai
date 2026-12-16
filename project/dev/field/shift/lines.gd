extends RefCounted
## The selected partner speaks for a signed slip. Workbench dialogue follows
## the worker who actually acts and the briefing names the specialist.
const Verdict = preload("res://dev/field/shift/verdict.gd")
const NAMES: Array[StringName] = [
	&"SHIFT__RIVET", &"SHIFT__PATCH", &"SHIFT__TOW", &"SHIFT__FOREMAN"
]
const SITES: Array[StringName] = [
	&"SHIFT__DESK",
	&"SHIFT__COLD",
	&"SHIFT__SCALE",
	&"SHIFT__TRAM",
	&"SHIFT__CAFE",
	&"SHIFT__EXIT",
	&"SHIFT__SERVICE"
]
const NOTES: Array[StringName] = [&"SHIFT__E1", &"SHIFT__E2", &"SHIFT__E3"]
const JOBS: Array[StringName] = [&"SHIFT__COOL", &"SHIFT__WEIGH", &"SHIFT__TUNE"]
const TIPS: Array[StringName] = [&"SHIFT__HIT", &"SHIFT__LIFT", &"SHIFT__HOLD"]


func speaker(c: ShiftCase01) -> int:
	match c.page:
		ShiftCase01.Page.JOB:
			return ShiftQuay01.SPECIALIST[c.site]
		ShiftCase01.Page.RETRY, ShiftCase01.Page.FINDING:
			return c.leader
		ShiftCase01.Page.WITNESS, ShiftCase01.Page.BLOWBACK:
			return 0
		ShiftCase01.Page.REFUSAL:
			return c.asked
		ShiftCase01.Page.CROSS, ShiftCase01.Page.ENDORSE:
			return c.signer
	return 3


func speech(c: ShiftCase01) -> Array[StringName]:
	var words: Array[StringName]
	match c.page:
		ShiftCase01.Page.CHALLENGE:
			words = [&"SHIFT__OPENING", &"SHIFT__SEAL", &"SHIFT__FAVOR", &"SHIFT__WALK"]
		ShiftCase01.Page.PROVE:
			words = [&"SHIFT__PASS", &"SHIFT__TRACE", &"SHIFT__BLUFF", &"SHIFT__WALK"]
		ShiftCase01.Page.FAVOR:
			words = [&"SHIFT__CREDIT", &"SHIFT__SEARCH", &"SHIFT__TO_CAFE"]
		ShiftCase01.Page.RETRY:
			words = [&"SHIFT__RETRY", &"SHIFT__AGAIN", &"SHIFT__WALK"]
		ShiftCase01.Page.WITNESS:
			words = [&"SHIFT__WITNESS", &"SHIFT__SIGN_PATCH", &"SHIFT__SIGN_TOW", &"SHIFT__WALK"]
		ShiftCase01.Page.REFUSAL:
			words = _refusal(c)
		ShiftCase01.Page.ENDORSE:
			words = [&"SHIFT__SIGNED", &"SHIFT__NEXT", &"SHIFT__HOME"]
		ShiftCase01.Page.OWE:
			var offer: StringName = &"SHIFT__OWE" if c.signer == 1 else &"SHIFT__OWE_TOW"
			words = [offer, &"SHIFT__ACCEPT", &"SHIFT__BLUFF", &"SHIFT__WALK"]
		ShiftCase01.Page.TESTIFY:
			words = _testify(c)
		ShiftCase01.Page.CROSS:
			words = [&"SHIFT__CROSS", &"SHIFT__LIVE", &"SHIFT__DEAL", &"SHIFT__BACK"]
		ShiftCase01.Page.BLOWBACK:
			words = [&"SHIFT__DEAD", &"SHIFT__UNLOCK"]
		ShiftCase01.Page.WARNING:
			words = [&"SHIFT__WARN", &"SHIFT__RETRACT", &"SHIFT__INSIST", &"SHIFT__WALK"]
		ShiftCase01.Page.DENIED:
			words = [&"SHIFT__FAILED", &"SHIFT__END"]
		ShiftCase01.Page.CLEARED:
			words = [&"SHIFT__CLEAR", &"SHIFT__UNLOCK"]
		ShiftCase01.Page.BONDED:
			words = [&"SHIFT__BONDED", &"SHIFT__UNLOCK"]
		ShiftCase01.Page.FINDING:
			words = [NOTES[c.site - 1], &"SHIFT__NEXT", &"SHIFT__HOME"]
		_:
			words = _brief(c.site)
	return words


func _refusal(c: ShiftCase01) -> Array[StringName]:
	if c.trust[1]:
		return [&"SHIFT__ASK_PATCH", &"SHIFT__SEARCH", &"SHIFT__SIGN_PATCH"]
	if c.trust[2]:
		return [&"SHIFT__ASK_TOW", &"SHIFT__SEARCH", &"SHIFT__SIGN_TOW"]
	match Verdict.referral(c):
		ShiftQuay01.Site.COLD:
			return [&"SHIFT__DECLINE", &"SHIFT__SEARCH", &"SHIFT__TO_COLD"]
		ShiftQuay01.Site.SCALE:
			return [&"SHIFT__DECLINE", &"SHIFT__SEARCH", &"SHIFT__TO_SCALE"]
	return [&"SHIFT__PROVEN", &"SHIFT__SEARCH", &"SHIFT__HOME"]


func _brief(site: int) -> Array[StringName]:
	if site == 1:
		return [&"SHIFT__FROST", &"SHIFT__PATCH_SKILL", &"SHIFT__SOLO", &"SHIFT__WALK"]
	if site == 2:
		return [&"SHIFT__WEIGHT", &"SHIFT__TOW_SKILL", &"SHIFT__SOLO", &"SHIFT__WALK"]
	return [&"SHIFT__CLOCK", &"SHIFT__RIVET_SKILL", &"SHIFT__SOLO", &"SHIFT__WALK"]


func goal(c: ShiftCase01) -> String:
	if c.quay.open:
		return tr(&"SHIFT__WEST" if c.debt else &"SHIFT__LEAVE")
	if c.count >= 2:
		return tr(&"SHIFT__RETURN")
	if c.signer >= 0:
		return tr(&"SHIFT__SIGNED_GOAL")
	return tr(&"SHIFT__GOAL")


func _testify(c: ShiftCase01) -> Array[StringName]:
	var last: StringName = &"SHIFT__LEVER" if c.leverage() else &"SHIFT__WALK"
	return [&"SHIFT__QUESTION", &"SHIFT__TRUE", &"SHIFT__FALSE", last]
