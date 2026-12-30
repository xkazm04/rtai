class_name PinFight
extends RefCounted
## One fight against Torque, stepped by a script: the street's boss wave with the hunt's random
## player, or his own arena with the bot that reads like a person. From tick `cut` on, Rivet's
## hands can be given to a fixed `plan` instead (PinEscape): the same fight up to there.

var session: ArenaSession
var boss: BossHook = null
var street: bool
var _run: WavePlay = null
var _owned: Array[Node] = []


class Hands:
	extends InputSource
	## A bot until `cut`, then the plan.
	var bot: InputSource
	var plan: PinEscape

	func sample(tick: int) -> TickInput:
		return plan.sample(tick) if tick >= plan.cut else bot.sample(tick)


class StreetHands:
	extends FuzzMutant
	var plan: PinEscape = null

	func sample(tick: int) -> TickInput:
		return plan.sample(tick) if plan != null and tick >= plan.cut else super.sample(tick)


static func on_street(seed_value: int, plan: PinEscape = null) -> PinFight:
	var out: PinFight = PinFight.new()
	RunMemory.restore({})  # what a boss learned in the fight before
	out.street = true
	var case: WaveCase = WaveCase.new()
	case.seed = seed_value
	case.mode = &"gauntlet"
	case.start_wave = 5
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var pilot: StreetHands = StreetHands.new()
	pilot.plan = plan
	pilot.configure(&"average", &"random", seed_value)
	out._run = case.open(bus, data, pilot)
	out._run.owned = [bus, data]
	out.session = out._run.session
	if plan != null:
		plan.actions = out.session.actions
	return out


## Needs --boss=torque on the command line (BossHook reads it).
static func in_arena(seed_value: int, plan: PinEscape = null) -> PinFight:
	var out: PinFight = PinFight.new()
	RunMemory.restore({})  # what a boss learned in the fight before
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	out._owned = [bus, data]
	out.session = ArenaSession.open(bus, data, seed_value)
	var hands: InputSource = BossBot.new(out.session.stage, out.session.actions)
	if plan != null:
		plan.actions = out.session.actions
		var both: Hands = Hands.new()
		both.bot = hands
		both.plan = plan
		hands = both
	out.session.world.loop().set_input(hands)
	return out


func step() -> void:
	session.step()
	if boss == null:
		for h: ArenaHook in session.stage.hooks:
			if h is BossHook and (h as BossHook).fight != null:
				boss = h


func over() -> bool:
	return _run.over() if street else boss != null and boss.defeated_tick >= 0


func close() -> void:
	if street:
		_run.close()
		return
	session.close()
	for node: Node in _owned:
		node.free()
