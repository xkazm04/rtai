class_name CloudSalvage03
extends RefCounted
## Each bot has a separate collector. Its partner can tune it three times
## or burn it once. A second deliberate press commits the irreversible route.
const BASE: Array[int] = [225, 145, 263]
const BONUS: Array[int] = [34, 26, 43]
const PUSH: int = 45
const FEED: int = 30
const VANES: Array[int] = [8, 3, 14]
const TITLES: Array[StringName] = [&"CLOUD__RIPPER", &"CLOUD__THIEF", &"CLOUD__GRIND"]
const TRAITS: Array[StringName] = [&"CLOUD__SEVER", &"CLOUD__FEED", &"CLOUD__BREACH"]

var taken: Array[int] = [-1, -1, -1]
var armed: bool


func ruined() -> bool:
	return taken.max() >= 0


func locked(d: CloudBattle03, index: int) -> bool:
	if index == d.Action.LINK:
		return d.energy[d.actor] < d.NEED
	return index == d.Action.SCRAP and (taken[d.actor] >= 0 or d.energy[d.actor] < d.NEED)


func confirm(d: CloudBattle03) -> bool:
	if locked(d, d.cursor):
		d.error = 35
		return false
	if d.cursor == d.Action.SCRAP and not armed and not ruined():
		armed = true
		return false
	armed = false
	return true


func delay(d: CloudBattle03) -> int:
	if d.actor != 0 or locked(d, d.cursor):
		return 0
	if d.cursor == d.Action.SCRAP:
		return PUSH
	return CloudImpact03.PUSH if d.cursor == d.Action.LINK else 0


func damage(d: CloudBattle03, timed: bool) -> int:
	var n: int = BASE[d.actor] + BONUS[d.actor] * int(timed)
	return roundi(n * 1.5) if d.breach else n


func harvest(d: CloudBattle03) -> void:
	taken[d.actor] = d.tick
	match d.actor:
		0:
			d.watch.push(PUSH if not d.perfect else 54)
		1:
			for i: int in 3:
				if d.hp[i]:
					d.energy[i] = mini(100, d.energy[i] + FEED)
		2:
			d.breach = 3
