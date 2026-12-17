class_name RewirePilot09
extends RefCounted
## Reads only the face-up cards and intent. Every click goes through advance.
const CARD = RewireShoe09.Card
const STAGE = RewireClock09.Stage
var tap: bool
var option: int
var aim: int
var sell_on: int = 5
var unlock: bool = false
var hover := RewireGrid09.EMPTY
var _moved: int


func read(d: RewireClock09) -> void:
	tap = false
	option = -1
	if d.stage in [STAGE.DRAFT, STAGE.HAND]:
		_choose(d)
	elif d.stage in [STAGE.PLAY, STAGE.REPLY]:
		var lead: int = 17 if (d.plays * 13 + d.turn * 5 + d.returns * 3) % 8 == 0 else 6
		tap = d.age + 1 == d.contact - lead and (d.stage == STAGE.PLAY or not d.flipped)


func _choose(d: RewireClock09) -> void:
	var draft: bool = d.stage == STAGE.DRAFT
	var hesitation: int = 36 if draft else 18
	if not draft and d.turn > _moved:
		if _move(d):
			return
	if draft and d.turn == sell_on and d.age == 62 and d.pledge.available(d.hp):
		option = RewirePledge09.OPTION
		return
	if d.age == 0:
		aim = _draft(d) if draft else _plan(d)
	if d.age >= hesitation:
		var step: int = signi(aim - d.pick)
		if d.age % 10 == 0 and step:
			option = aim if aim == d.END_TURN or d.pick == d.END_TURN else d.pick + step
	var delay: int = 139 if draft else 71 + (d.turn + d.plays * 3) % 13
	tap = d.pick == aim and d.age >= delay


func _draft(d: RewireClock09) -> int:
	if unlock:
		for id: int in [CARD.KEY, CARD.PRISM, CARD.REWIRE]:
			if d.shoe.offers.has(id):
				return d.shoe.offers.find(id)
	match d.turn:
		3:
			return 0
		5:
			return 1
		7:
			return 0
	return 2


func _plan(d: RewireClock09) -> int:
	var index: int = d.END_TURN
	var best: int = -1
	for i: int in d.shoe.hand.size():
		var card: int = d.shoe.hand[i]
		if d.COST[card] > d.energy or not d.grid.legal(card, d.grid.hero):
			continue
		var rank: int = _rank(d, card)
		if rank > best:
			index = i
			best = rank
	return index


func _rank(d: RewireClock09, card: int) -> int:
	if unlock and card == CARD.KEY:
		return 201
	if unlock and d.vault > 0 and not d.thorn and not d.flipped:
		if card in [CARD.REWIRE, CARD.GUARD, CARD.PRISM]:
			return 188
	var rank: int = 1
	var risk: int = d.total() - d.block
	var vulnerable: bool = risk >= d.hp
	match card:
		CARD.REWIRE:
			rank = 68 + int(risk > 7) * 7 + int(d.turn == 1) * 100
		CARD.GUARD:
			rank = 24 + int(risk >= 9) * 43 + int(vulnerable) * 65 + int(d.turn == 4) * 54
		CARD.PRISM:
			rank = 74 + int(vulnerable) * 65
		CARD.MAGNET:
			rank = 76 + int(d.armor > 0) * 45
		CARD.CELL:
			rank = 120
		CARD.TURBO:
			rank = 95 * int(d.energy > 1)
		CARD.DASH:
			rank = 46 + int(d.boost == 0 and d.energy > 1) * 29
		CARD.REPAIR:
			rank = 33 + int(d.hp < 12) * 37 + int(vulnerable) * 40
		CARD.PUNCH:
			rank = 51 + int(d.boost > 0) * 16
		CARD.ROLL:
			rank = 80
		CARD.BREAKER:
			rank = 73 + int(d.armor > 0) * 1 + int(d.multiply == 2) * 6
	if RewireShoe09.attacks(card) and d.preview(card) >= d.dealer + d.armor:
		rank = 160
	return rank


# Look for a firing lane that permits an attack instead of chasing
# the closest cell. No direct writes into the game state.
func _move(d: RewireClock09) -> bool:
	var g: RewireGrid09 = d.grid
	if not d.age:
		var best: int = _place(d, g.hero)
		for p: Vector2i in g.costs:
			var value: int = _place(d, p)
			if value > best:
				best = value
				hover = p
	if hover == g.EMPTY:
		_moved = d.turn
		return false
	if d.age >= 34:
		option = g.order(hover)
		tap = true
		_moved = d.turn
		hover = g.EMPTY
	return true


func _place(d: RewireClock09, at: Vector2i) -> int:
	var g: RewireGrid09 = d.grid
	var gap: int = g.distance(at, g.house)
	var aimed: bool = g.exposed(at)
	var score: int = 0 if aimed else 11
	if g.PORTS.has(at):
		score += 5
	score -= g.costs[at]
	var v: Vector2i = at - g.house
	if absi(v.x * 2 + v.y) < 2:
		score -= 9
	if gap == 2:
		score += 2
	for id: int in d.shoe.hand:
		if id == CARD.BREAKER and gap == 1:
			score += 34
		if id == CARD.ROLL and g.legal(id, at):
			score += 25 + mini(4, gap) * 7 + 16 * int(gap >= 3)
		if id == CARD.PUNCH and gap <= 2:
			score += 7 if gap == 2 else 13
	return score
