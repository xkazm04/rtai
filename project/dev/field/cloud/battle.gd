class_name CloudBattle03
extends RefCounted
## Stand the carrier's ground, or repair all three channels to free the manta.
## Only these fixed ticks can change combat. Menus stop the initiative clock.

enum Stage { CHOOSE, CAST, END }
enum Action { STRIKE, LINK, COVER, SCRAP, DIVE, TIDE, LANCE }
const FOE: int = 3
const MAX_HP: Array[int] = [162, 128, 182, 1750]
const NEED: int = 60
const CONTACT: Array[int] = [47, 52, 34, 56, 55, 63, 45]
const LENGTH: Array[int] = [100, 109, 63, 118, 110, 119, 96]
const COST: Array[int] = [0, 17, -16, 23]

var stage: Stage = Stage.CHOOSE
var kind: int = Action.STRIKE
var actor: int
var cursor: int = Action.LINK
var hp: Array[int] = MAX_HP.duplicate()
var energy: Array[int] = [60, 60, 60]
var tuned: Array[int] = [0, 0, 0]
var change: Array[int] = [0, 0, 0, 0]
var watch := CloudWatch03.new()
var salvage := CloudSalvage03.new()
var flight := CloudFlight03.new()
var tick: int
var age: int
var duration: int
var contact: int
var cover: int
var breach: int
var blocked: bool
var error: int
var strikes: int
var turns: int
var links: int
var guards: int
var on_time: int
var taps: int
var volleys: int
var victim: int
var perfect: bool
var pressed: bool
var angry: bool
var healed: bool
var finisher: StringName
var outcome: StringName


func _init() -> void:
	_offer()


func tell() -> int:
	return flight.next(self)


func target() -> int:
	return flight.target(self)


func _offer() -> void:
	age = 0
	turns += 1
	actor = watch.active(hp)
	cursor = Action.LINK if actor < FOE and energy[actor] >= NEED else Action.STRIKE
	if turns == 1 or (turns == 4 and actor == 0):
		cursor = Action.STRIKE
	_forecast()
	stage = Stage.CHOOSE
	if actor == FOE:
		_start(tell())


func _forecast() -> void:
	watch.forecast(hp, COST[cursor], angry, salvage.delay(self))


func advance(option: int, tap: bool, switch_route: bool = false) -> void:
	tick += 1
	age += 1
	error = maxi(0, error - 1)
	if stage == Stage.END:
		if age >= 151:
			outcome = finisher
	elif stage == Stage.CHOOSE:
		if switch_route and flight.toggle(self):
			salvage.armed = false
			_forecast()
			return
		if option >= 0 and option < COST.size() and cursor != option:
			salvage.armed = false
			cursor = option
			error = 0
			_forecast()
		if tap and salvage.confirm(self):
			_start(cursor)
	else:
		_cast(tap)


func _start(action: int) -> void:
	kind = action
	age = 0
	contact = CONTACT[kind]
	duration = LENGTH[kind]
	stage = Stage.CAST
	pressed = false
	perfect = false
	blocked = actor == FOE and cover > 0
	flight.transfer = 0
	change.fill(0)
	victim = target()
	watch.next_turn(hp, COST[cursor], angry)
	if kind == Action.LINK or kind == Action.SCRAP:
		energy[actor] -= NEED


func _cast(tap: bool) -> void:
	if tap and not pressed and age >= 10 and age <= contact:
		pressed = true
		taps += 1
		perfect = abs(age - (contact - flight.window)) <= flight.window
		on_time += int(perfect)
	if age == contact:
		if actor == FOE:
			_hit()
		else:
			_command()
			angry = flight.active or salvage.ruined() or hp[FOE] <= MAX_HP[FOE] * .53 or links >= 5
		watch.forecast(hp, 0, angry)
		healed = not salvage.ruined() and tuned.min() == 3
		if healed or hp[FOE] == 0:
			finisher = &"win"
		elif hp[0] + hp[1] + hp[2] == 0:
			finisher = &"loss"
	if age == duration:
		if finisher.is_empty():
			_offer()
		else:
			stage = Stage.END
			age = 0


func _command() -> void:
	if kind == Action.SCRAP:
		_damage(salvage.damage(self, perfect))
		salvage.harvest(self)
		return
	if kind == Action.COVER:
		guards += 1
		cover = maxi(cover, 2 if perfect else 1)
		energy[actor] = mini(100, energy[actor] + NEED)
		return
	var value: int = CloudImpact03.amount(actor, kind == Action.LINK, perfect, breach)
	if kind == Action.STRIKE:
		strikes += 1
		energy[actor] = mini(100, energy[actor] + (44 if perfect else 34))
		_damage(value)
		return
	links += 1
	tuned[actor] = mini(3, tuned[actor] + 1)
	match actor:
		0:
			watch.push(27 if perfect else CloudImpact03.PUSH)
			_damage(value)
		1:
			_heal(value)
		2:
			_damage(value)
			breach = 2 if perfect else 1


func _damage(value: int) -> void:
	if breach:
		breach -= 1
	change[FOE] = -mini(hp[FOE], value)
	hp[FOE] += change[FOE]


func _heal(value: int) -> void:
	for i: int in 3:
		if hp[i] == 0:
			watch.revive(i)
		change[i] = mini(MAX_HP[i] - hp[i], value)
		hp[i] += change[i]


func _hit() -> void:
	flight.siphon(self)
	volleys += 1
	var amount: int = CloudImpact03.incoming(kind == Action.TIDE, angry, cover, perfect)
	for i: int in 3:
		if i == victim or kind == Action.TIDE:
			change[i] = -mini(hp[i], amount)
			hp[i] += change[i]
	cover = 0
