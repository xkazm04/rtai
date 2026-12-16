class_name CloudFlight03
extends RefCounted
## The optional Flare run is selected on the first command. Siphon targets
## the fullest capacitor. The forecast assumes an untimed action until tapped.

const ASK: int = 90
const TAKE: int = 24
const RETURN: int = 18
const STANDARD: int = 8
const STORM: int = 5
const TARGETS: Array[int] = [0, 1, 2, 1, 2, 0, 2, 0]

var active: bool
var window: int = STANDARD
var transfer: int
var stolen: int
var reclaimed: int
var siphons: int


func unlocked(d: CloudBattle03) -> bool:
	return d.turns == 1 and d.stage == d.Stage.CHOOSE and d.age >= ASK


func toggle(d: CloudBattle03) -> bool:
	if not unlocked(d):
		return false
	active = not active
	window = STORM if active else STANDARD
	d.angry = active
	return true


func next(d: CloudBattle03) -> int:
	if active:
		var cycle: Array[int] = [
			d.Action.LANCE,
			d.Action.DIVE,
			d.Action.TIDE,
			d.Action.LANCE,
			d.Action.TIDE,
			d.Action.DIVE
		]
		return cycle[d.volleys % cycle.size()]
	if d.volleys % 3 == 2:
		return d.Action.TIDE
	return d.Action.LANCE if d.volleys % 3 == 1 else d.Action.DIVE


func target(d: CloudBattle03) -> int:
	var first: int = TARGETS[d.volleys % TARGETS.size()]
	var best: int = 0
	var high: int = -1
	var thirsty: bool = active and next(d) == d.Action.LANCE
	for offset: int in 3:
		var i: int = (first + offset) % 3
		if d.hp[i] <= 0:
			continue
		if not thirsty:
			return i
		var amount: int = _projected(d, i)
		if amount > high:
			best = i
			high = amount
	return best


func _projected(d: CloudBattle03, i: int) -> int:
	var amount: int = d.energy[i]
	if d.stage == d.Stage.CAST and d.age >= d.contact:
		return amount
	var choose: bool = d.stage == d.Stage.CHOOSE
	var move: int = d.cursor if choose else d.kind
	if move == d.Action.SCRAP and d.actor == 1 and not (choose and d.salvage.locked(d, move)):
		amount += d.salvage.FEED
	if i != d.actor:
		return mini(100, amount)
	match move:
		d.Action.SCRAP:
			if d.salvage.taken[i] < 0:
				if choose and amount >= d.NEED:
					amount -= d.NEED
		d.Action.LINK:
			if choose and amount >= d.NEED:
				amount -= d.NEED
		d.Action.COVER:
			amount += d.NEED
		d.Action.STRIKE:
			amount += 44 if not choose and d.perfect else 34
	return mini(100, amount)


func siphon(d: CloudBattle03) -> void:
	if not active or d.kind != d.Action.LANCE:
		return
	siphons += 1
	var charge: int = d.energy[d.victim]
	if d.perfect:
		transfer = mini(RETURN, 100 - charge)
		reclaimed += transfer
	elif not d.blocked:
		transfer = -mini(TAKE, charge)
		stolen -= transfer
	d.energy[d.victim] += transfer
