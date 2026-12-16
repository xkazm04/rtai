class_name RewireShoe09
extends RefCounted
## Physical draw and discard piles. The dealer gives the discard a perfect riffle,
## so the order in which you play cards affects the next pass through the deck.
enum Card { PUNCH, GUARD, REWIRE, REPAIR, DASH, BREAKER, PRISM, CELL, MAGNET, ROLL, TURBO, KEY }

const COST: Array[int] = [1, 2, 3, 2, 1, 2, 2, 0, 1, 1, 1, 2]
const NAME: Array[StringName] = [
	&"REWIRE__PUNCH",
	&"REWIRE__GUARD",
	&"REWIRE__REWIRE",
	&"REWIRE__REPAIR",
	&"REWIRE__DASH",
	&"REWIRE__BREAKER",
	&"REWIRE__PRISM",
	&"REWIRE__CELL",
	&"REWIRE__MAGNET",
	&"REWIRE__ROLL",
	&"REWIRE__TURBO",
	&"REWIRE__KEY"
]
const HELP: Array[StringName] = [
	&"REWIRE__PUNCH_TIP",
	&"REWIRE__GUARD_TIP",
	&"REWIRE__REWIRE_TIP",
	&"REWIRE__REPAIR_TIP",
	&"REWIRE__DASH_TIP",
	&"REWIRE__BREAKER_TIP",
	&"REWIRE__PRISM_TIP",
	&"REWIRE__CELL_TIP",
	&"REWIRE__MAGNET_TIP",
	&"REWIRE__ROLL_TIP",
	&"REWIRE__TURBO_TIP",
	&"REWIRE__KEY_TIP"
]
const STOCK: Array[int] = [
	Card.PUNCH,
	Card.GUARD,
	Card.REWIRE,
	Card.REPAIR,
	Card.DASH,
	Card.PUNCH,
	Card.PUNCH,
	Card.DASH,
	Card.GUARD,
	Card.REPAIR
]

const NIGHT: Array[int] = [
	Card.DASH,
	Card.GUARD,
	Card.ROLL,
	Card.PUNCH,
	Card.REPAIR,
	Card.CELL,
	Card.PUNCH,
	Card.REWIRE,
	Card.GUARD,
	Card.PUNCH
]

var carried: int = -1
var night: bool
var hand: Array[int] = []
var pile: Array[int] = STOCK.duplicate()
var tray: Array[int] = []
var additions: Array[int] = []
var offers: Array[int] = []
var reshuffles: int


func _init() -> void:
	deal()


func rematch() -> void:
	night = not night
	pile = NIGHT.duplicate() if night else STOCK.duplicate()
	hand.clear()
	deal()


func deal() -> void:
	if carried >= 0:
		hand.append(carried)
		carried = -1
	while hand.size() < 5:
		draw()


func draw() -> void:
	if pile.is_empty():
		# Interleave the two halves. Odd piles leave an extra card in the lower half.
		var half: int = tray.size() >> 1
		for i: int in half:
			pile.append(tray[i])
			pile.append(tray[half + i])
		if tray.size() % 2:
			pile.append(tray.back())
		reshuffles += 1
		tray.clear()
	hand.append(pile.pop_front())


func discard() -> void:
	if night and not hand.is_empty():
		carried = hand.pop_front()
	tray.append_array(hand)
	hand.clear()


func use(index: int) -> int:
	var card: int = hand[index]
	tray.append(card)
	hand.remove_at(index)
	return card


func offer() -> void:
	match additions.size():
		0:
			offers = [Card.BREAKER, Card.CELL, Card.KEY]
		1:
			offers = [Card.PRISM, Card.TURBO, Card.ROLL]
		2:
			offers = [Card.MAGNET, Card.REWIRE, Card.BREAKER]
		_:
			offers = [Card.CELL, Card.PRISM, Card.ROLL]


func take(index: int) -> int:
	var id: int = offers[index]
	additions.append(id)
	pile.push_front(id)
	return id


func legal(energy: int) -> int:
	for i: int in hand.size():
		if COST[hand[i]] <= energy:
			return i
	return -1


static func attacks(id: int) -> bool:
	return id in [Card.PUNCH, Card.BREAKER, Card.ROLL]
