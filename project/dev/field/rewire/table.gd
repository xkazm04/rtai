class_name RewireTable09
extends RefCounted
## Resolution and preview use the same numbers. Guard reflects only absorbed damage.
const CARD = RewireShoe09.Card
const MAX_HP: int = 24
const DEALER_HP: int = 108
const COST = RewireShoe09.COST
const OVERTIME: Array[int] = [2, 1, 0, 4, 3, 7, 5, 6]
const STRIKE: Array[int] = [9, 5, 3, 6, 12, 4, 8, 7]
const HITS: Array[int] = [1, 1, 3, 1, 1, 3, 1, 2]
const FORTIFY: Array[int] = [0, 6, 0, 0, 0, 0, 4, 0]
const MEND: Array[int] = [0, 0, 0, 5, 0, 0, 0, 0]
const INTENT: Array[StringName] = [
	&"REWIRE__BOLT",
	&"REWIRE__PLATE",
	&"REWIRE__TRIO",
	&"REWIRE__MEND",
	&"REWIRE__SURGE",
	&"REWIRE__TRIO",
	&"REWIRE__PLATE",
	&"REWIRE__PAIR"
]
var grid := RewireGrid09.new()
var shoe := RewireShoe09.new()
var turn: int = 1
var hp: int = MAX_HP
var dealer: int = DEALER_HP
var block: int
var armor: int
var energy: int = 3
var attacks: int
var boost: int
var multiply: int = 1
var flipped: bool
var thorn: bool
var vault: int
var stolen: bool
var reflection: int
var absorbed: int
var mark: int
var change: int
var backfire: int
var gain: int


func index() -> int:
	var i: int = (turn - 1) % STRIKE.size()
	return OVERTIME[i] if shoe.night else i


func stakes() -> int:
	@warning_ignore("integer_division")
	return maxi(0, (turn - 4) / 3)


func intent() -> int:
	var charged: int = grid.POWER if grid.PORTS.has(grid.house) else 0
	return STRIKE[index()] + int(shoe.night) + stakes() + charged


func total() -> int:
	return intent() * HITS[index()]


func preview(card: int, precise: bool = false, from: Vector2i = RewireGrid09.EMPTY) -> int:
	var skill: int = int(precise) * 2
	var port: int = grid.bonus(card, grid.hero if from == grid.EMPTY else from)
	var value: int = 0
	match card:
		CARD.PUNCH:
			value = (4 + port + attacks + boost + skill) * multiply
		CARD.BREAKER:
			value = (11 + port + boost + skill) * multiply
		CARD.ROLL:
			value = ((10 if precise else 5) + boost + port) * multiply
		CARD.GUARD:
			value = 5 + skill
		CARD.DASH, CARD.REPAIR:
			value = 3 + skill
		CARD.MAGNET:
			value = armor + 4 + skill
		CARD.PRISM:
			value = 9 + skill
		CARD.REWIRE:
			value = total() + skill
		CARD.TURBO:
			value = 2
		CARD.CELL:
			value = 1
		CARD.KEY:
			value = 6 + skill
	return value


func cast(card: int, precise: bool) -> void:
	var amount: int = preview(card, precise)
	if RewireShoe09.attacks(card):
		damage(amount, card == CARD.BREAKER)
		grid.slugs += int(card == CARD.ROLL)
		grid.blows += int(card != CARD.ROLL)
		multiply = 1
		boost = 0
		attacks += 1
	elif card == CARD.REWIRE:
		flipped = true
		reflection = amount - total()
	elif card == CARD.CELL:
		shoe.draw()
		energy += 1
		block += int(precise) * 2
	elif card == CARD.TURBO:
		multiply = 2
		boost += int(precise) * 2
	else:
		_guard(card, amount)
	grid.impact(card)


func _guard(card: int, amount: int) -> void:
	block += amount
	match card:
		CARD.GUARD, CARD.PRISM:
			thorn = true
		CARD.DASH:
			boost += 3
			grid.charge()
		CARD.REPAIR:
			restore(amount)
		CARD.MAGNET:
			armor = 0
		CARD.KEY:
			vault = mini(3, vault + 1)


func restore(amount: int) -> void:
	gain = mini(amount, MAX_HP - hp)
	hp += gain


func damage(amount: int, pierce: bool = false) -> void:
	var spent: int = 0 if pierce else mini(armor, amount)
	armor -= spent
	change = mini(dealer, amount - spent)
	dealer -= change
	mark = spent


func reply(precise: bool, first: bool) -> void:
	if first:
		if flipped:
			restore(MEND[index()])
			block += FORTIFY[index()]
		else:
			dealer = mini(DEALER_HP, dealer + MEND[index()])
			armor += FORTIFY[index()]
	var hit: int = intent()
	if flipped:
		damage(hit + int(first) * reflection)
		backfire = hit
	else:
		var cover: int = grid.COVER if first and not grid.exposed(grid.hero) else 0
		var net: int = maxi(0, hit - cover - 2 * int(first and precise))
		absorbed = mini(block, net)
		block -= absorbed
		change = mini(hp, net - absorbed)
		hp -= change
		if thorn:
			var backlash: int = mini(absorbed, armor + dealer)
			var spent: int = mini(armor, backlash)
			armor -= spent
			backfire = backlash - spent
			dealer -= backfire
	if (flipped or (thorn and absorbed > 0)) and vault and not stolen:
		vault = mini(3, vault + 1)
		stolen = true


func clear() -> void:
	absorbed = 0
	mark = 0
	change = 0
	backfire = 0
	gain = 0


func reset() -> void:
	turn += 1
	grid.next(turn, index())
	energy = 3 + int(turn >= 5)
	block = 0
	attacks = 0
	boost = 0
	multiply = 1
	flipped = false
	thorn = false
	stolen = false
	reflection = 0
	clear()
