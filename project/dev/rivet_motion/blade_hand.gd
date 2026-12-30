class_name BladeHand
extends InputSource
## n45 blade-swing (dev): a bot that claws, made to swing the blade he holds: its claw press becomes
## fire and it turns the weapon wheel to the blade and no further. No gauntlet bot swings a blade.

const WHEEL: Array[StringName] = [&"weapon_next", &"weapon_prev"]

var base: InputSource
var actions: PlayerActions
var pilot: StagePilot


static func wrap(session: ArenaSession) -> void:
	var loop: SimLoop = session.world.loop()
	var hand: BladeHand = BladeHand.new()
	hand.base = loop._input
	hand.actions = session.actions
	hand.pilot = session.stage.pilot
	loop.set_input(hand)


func sample(tick: int) -> TickInput:
	var inp: TickInput = base.sample(tick)
	var bits: int = inp.buttons
	var claw: int = 1 << actions.bit(&"melee")
	if bits & claw != 0:
		bits = (bits & ~claw) | 1 << actions.bit(&"fire")
	for turn: StringName in WHEEL:
		if actions.bit(turn) >= 0:
			bits &= ~(1 << actions.bit(turn))
	if tick % 8 == 0 and pilot.wheel != null and not pilot.wielding():
		bits |= 1 << actions.bit(WHEEL[0])
	return TickInput.new(bits, inp.move_x, inp.move_y)
