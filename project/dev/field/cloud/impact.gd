class_name CloudImpact03
extends RefCounted
## A low and high result for each command. The help panel quotes the exact
## values used at contact, including the remaining durability of a breach.
const STRIKE: Array[int] = [55, 46, 74]
const LINK: Array[int] = [104, 47, 153]
const BOOST: Array[int] = [17, 15, 22]
const PUSH: int = 18


static func amount(id: int, link: bool, timed: bool, breach: int) -> int:
	var value: int = STRIKE[id] + 18 * int(timed)
	if link:
		value = LINK[id] + BOOST[id] * int(timed)
		if id == 1:
			return value
	return roundi(value * 1.5) if breach > 0 else value


static func preview(id: int, link: bool, breach: int) -> Dictionary[String,String]:
	return {
		"low": str(amount(id, link, false, breach)), "high": str(amount(id, link, true, breach))
	}


static func incoming(wave: bool, heat: bool, cover: int, timed: bool) -> int:
	var value: int = 43 if wave else 73
	var cut: float = [1., .39, .21][cover]
	if heat:
		value += 17
	if timed:
		cut *= .54
	return roundi(value * cut)
