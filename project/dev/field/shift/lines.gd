extends RefCounted
## The selected partner speaks for a signed slip. Workbench dialogue follows
## the worker who actually acts and the briefing names the specialist.
const Verdict = preload("res://dev/field/shift/verdict.gd")
const NAMES: Array[StringName] = [
	&"SHIFT__RIVET",
	&"SHIFT__PATCH",
	&"SHIFT__TOW",
	&"SHIFT__FOREMAN",
	&"SHIFT__FUSE",
	&"SHIFT__GILT"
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
	var who: int = 3
	match c.page:
		ShiftCase01.Page.JOB:
			who = ShiftQuay01.SPECIALIST[c.site]
		ShiftCase01.Page.RETRY, ShiftCase01.Page.FINDING:
			who = c.leader
		ShiftCase01.Page.WITNESS, ShiftCase01.Page.BLOWBACK:
			who = 0
		ShiftCase01.Page.REFUSAL:
			who = c.asked
		ShiftCase01.Page.CALL:
			match c.caller:
				ShiftCase01.Hire.FUSE:
					who = 4
				ShiftCase01.Hire.GILT:
					who = 5
				_:
					who = c.signer
		ShiftCase01.Page.CROSS, ShiftCase01.Page.ENDORSE, ShiftCase01.Page.PAID:
			who = c.signer
	return who


func speech(c: ShiftCase01) -> Array[StringName]:
	var words: Array[StringName]
	match c.page:
		ShiftCase01.Page.CHALLENGE:
			if c.count >= 2:
				words = [&"SHIFT__RETURNED", &"SHIFT__PROVE", &"SHIFT__FAVOR", &"SHIFT__WALK"]
			else:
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
			var pledge: StringName = &"SHIFT__SIGNED" if c.signer == 1 else &"SHIFT__TOW_SIGNS"
			words = [pledge, &"SHIFT__NEXT", &"SHIFT__HOME"]
		ShiftCase01.Page.OWE:
			var offer: StringName = &"SHIFT__OWE" if c.signer == 1 else &"SHIFT__OWE_TOW"
			words = [offer, &"SHIFT__ACCEPT", &"SHIFT__BLUFF", &"SHIFT__WALK"]
		ShiftCase01.Page.TESTIFY:
			words = _testify(c)
		ShiftCase01.Page.CROSS:
			words = [&"SHIFT__CROSS", &"SHIFT__LIVE", &"SHIFT__DEAL", &"SHIFT__BACK"]
		ShiftCase01.Page.WARNING:
			words = [&"SHIFT__WARN", &"SHIFT__RETRACT", &"SHIFT__INSIST", &"SHIFT__WALK"]
		ShiftCase01.Page.JOB:
			words = _brief(c.site)
		ShiftCase01.Page.FINDING:
			words = [NOTES[c.site - 1], &"SHIFT__NEXT", &"SHIFT__HOME"]
		_:
			words = _closing(c)
	return words


func _closing(c: ShiftCase01) -> Array[StringName]:
	match c.page:
		ShiftCase01.Page.DENIED:
			return [&"SHIFT__FAILED", &"SHIFT__END"]
		ShiftCase01.Page.CLEARED:
			return [&"SHIFT__CLEAR", &"SHIFT__UNLOCK"]
		ShiftCase01.Page.BONDED:
			return [&"SHIFT__BONDED", &"SHIFT__UNLOCK"]
		ShiftCase01.Page.BLOWBACK:
			return [&"SHIFT__DEAD", &"SHIFT__DIAL_FUSE", &"SHIFT__DIAL_GILT", &"SHIFT__DIAL_CREW"]
		ShiftCase01.Page.CALL:
			return _pitch(c)
	var line: StringName = &"SHIFT__CREW_JOB"
	if c.employer == ShiftCase01.Hire.GILT:
		line = &"SHIFT__GILT_JOB"
	if c.employer == ShiftCase01.Hire.FUSE:
		line = &"SHIFT__FUSE_JOB"
	return [line, &"SHIFT__UNLOCK"]


func _pitch(c: ShiftCase01) -> Array[StringName]:
	match c.caller:
		ShiftCase01.Hire.FUSE:
			return [&"SHIFT__FUSE_PITCH", &"SHIFT__BUY", &"SHIFT__OTHER"]
		ShiftCase01.Hire.GILT:
			return [&"SHIFT__GILT_PITCH", &"SHIFT__SELL", &"SHIFT__OTHER"]
	return [&"SHIFT__CREW_PITCH", &"SHIFT__STEAL", &"SHIFT__OTHER"]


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
	if c.leverage():
		return tr(&"SHIFT__WIRETAP")
	if c.count >= 2:
		if not c.trust[1] and not c.trust[2]:
			return tr(&"SHIFT__TWO_SOLO")
		return tr(&"SHIFT__RETURN" if c.signer < 0 else &"SHIFT__LAST")
	if c.signer >= 0:
		return tr(&"SHIFT__SIGNED_GOAL")
	return tr(&"SHIFT__GOAL")


func _testify(c: ShiftCase01) -> Array[StringName]:
	var last: StringName = &"SHIFT__LEVER" if c.leverage() else &"SHIFT__WALK"
	return [&"SHIFT__QUESTION", &"SHIFT__TRUE", &"SHIFT__FALSE", last]
