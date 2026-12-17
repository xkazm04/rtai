class_name RewireClock09
extends RewireTable09
## All control methods, including the pilot, advance one tick at a time.
enum Stage { HAND, PLAY, REPLY, DRAFT, TAKE, DRAW, END, STEP }
const END_TURN: int = 5
const WINDOW: int = 7
const IMPACT: int = 49
const PLAY_TIME: int = 84
const COUNTER: int = 61
const AGAIN: int = 14
const TRANSFER: int = 47
const DEAL: int = 36
const FINALE: int = 109

var pledge := RewirePledge09.new()
var stage: int = Stage.HAND
var tick: int
var age: int
var contact: int
var pick: int = 2
var slot: int
var previous: int
var card: int
var error: int
var range_error: bool
var skips: int
var plays: int
var returns: int
var taps: int
var boosts: int
var precise: bool
var tapped: bool
var final: StringName
var outcome: StringName


func cards() -> Array[int]:
	return shoe.offers if stage in [Stage.DRAFT, Stage.TAKE] else shoe.hand


func duration() -> int:
	if stage == Stage.REPLY:
		return COUNTER + 44 + AGAIN * (HITS[index()] - 1)
	return PLAY_TIME


func first_choice() -> bool:
	return turn == 1 and plays == 0 and not grid.walked and stage == Stage.HAND


func tolerance() -> int:
	return 5 if shoe.night else WINDOW


func advance(option: int, tap: bool, switch: bool = false) -> void:
	tick += 1
	age += 1
	error = maxi(0, error - 1)
	if switch and first_choice():
		shoe.rematch()
		age = 0  # Reopen the planning tick under the new rules.
		grid.zones = index() % 4
		pick = 2
		error = 0
		return
	match stage:
		Stage.HAND, Stage.DRAFT:
			_choose(option, tap)
		Stage.STEP:
			if age >= (grid.track.size() - 1) * grid.STRIDE:
				_change(Stage.HAND)
		Stage.PLAY, Stage.REPLY:
			_perform(tap)
		Stage.DRAW:
			if age >= DEAL:
				_change(Stage.HAND)
		Stage.TAKE:
			if age >= TRANSFER:
				shoe.offers.clear()
				_draw()
		Stage.END:
			if age >= FINALE:
				outcome = final


func _choose(option: int, tap: bool) -> void:
	if stage == Stage.HAND and option >= grid.STEP:
		if tap and grid.go(option):
			error = 0
			_change(Stage.STEP)
		return
	if stage == Stage.DRAFT and option == RewirePledge09.OPTION:
		pledge.toggle(hp)
		return
	if (option >= 0 and option < cards().size()) or (stage == Stage.HAND and option == END_TURN):
		if pick != option:
			pick = option
			error = 0
	if not tap:
		return
	slot = pick
	previous = cards().size()
	if stage == Stage.DRAFT:
		pledge.settle(self, tick)
		card = shoe.take(pick)
		_change(Stage.TAKE)
	elif pick == END_TURN:
		_reply()
	elif COST[shoe.hand[pick]] > energy or not grid.legal(shoe.hand[pick], grid.hero):
		range_error = COST[shoe.hand[pick]] <= energy
		error = 34
	else:
		card = shoe.use(pick)
		energy -= COST[card]
		plays += 1
		contact = IMPACT
		pick = mini(pick, shoe.hand.size() - 1)
		_change(Stage.PLAY)


func _reply() -> void:
	skips += int(not grid.exposed(grid.hero))
	contact = COUNTER
	shoe.discard()
	returns += 1
	pick = -1
	_change(Stage.REPLY)


func _perform(tap: bool) -> void:
	var live: bool = stage == Stage.PLAY or not flipped
	if live and tap and age >= 10 and age <= contact and not tapped:
		tapped = true
		taps += 1
		precise = abs(age - (contact - tolerance())) <= tolerance()
		boosts += int(precise)
	if age == contact:
		if stage == Stage.PLAY:
			cast(card, precise)
		else:
			reply(precise, true)
	elif stage == Stage.REPLY and age > contact and (age - contact) % AGAIN == 0:
		if age - contact < AGAIN * HITS[index()]:
			clear()
			if hp > 0 and dealer > 0 and vault < 3:
				reply(false, false)
	if age == duration():
		_finish()


func _finish() -> void:
	if hp <= 0 or dealer <= 0 or vault >= 3:
		final = &"win" if hp > 0 else &"loss"
		_change(Stage.END)
	elif stage == Stage.REPLY:
		reset()
		if turn in [3, 5, 7, 9]:
			shoe.offer()
			pledge.offer(shoe.tray)
			pick = 1
			_change(Stage.DRAFT)
		else:
			_draw()
	elif shoe.legal(energy) < 0 and not grid.left:
		_reply()
	else:
		pick = shoe.legal(energy)
		if pick < 0:
			pick = END_TURN
		_change(Stage.HAND)


func _draw() -> void:
	shoe.deal()
	pick = 0
	_change(Stage.DRAW)


func _change(next: int) -> void:
	age = 0
	stage = next
	precise = false
	tapped = false
	clear()
