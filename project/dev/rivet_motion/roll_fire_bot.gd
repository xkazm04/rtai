class_name RollFireBot
extends GauntletTestPlayer
## n45 roll-fire (dev): the average bot with his finger on the trigger: whatever he does, fire is
## held (a gun that wants a press for each round is tapped) and he rolls every ROLL_EVERY ticks.

const ROLL_EVERY: int = 55
const SEE_M: float = 30.0
const KNOCK_EVERY: int = 200

## Off (--rf-roll=off): he never rolls, so he is hit.
static var rolls: bool = true
## Ticks he lies after a car has hit him, every KNOCK_EVERY (--rf-knock=<ticks>); 0: never.
static var knock: int = 0

var _acts: PlayerActions


func bind(run: GauntletRun, session: ArenaSession) -> void:
	super.bind(run, session)
	_acts = session.actions


func sample(tick: int) -> TickInput:
	var was: TickInput = super.sample(tick)
	return TickInput.new() if lies(tick) else finger(was, tick, _stage, _acts)


## As CarKnock does it: while he lies he has no hands and no legs.
static func lies(tick: int) -> bool:
	return tick >= KNOCK_EVERY and tick % KNOCK_EVERY < knock


## `was` with the trigger held at the nearest foe, and a roll every ROLL_EVERY ticks.
static func finger(was: TickInput, tick: int, stage: ArenaStage, acts: PlayerActions) -> TickInput:
	var arena: CombatArena = stage.arena
	var aim: Vector2 = arena.rivet.facing
	var best: float = SEE_M
	for h: Fighter in arena.hostiles:
		var far: float = h.pos.distance_to(arena.rivet.pos)
		if h.alive() and far < best and far > 0.01:
			best = far
			aim = (h.pos - arena.rivet.pos) / far
	var fire: int = 1 << acts.bit(&"fire")
	var roll: int = 1 << acts.bit(&"roll")
	var mask: int = (1 << acts.aim_shift) - 1
	var buttons: int = was.buttons & mask & ~fire & ~roll
	buttons |= PlayerCommand.pack_aim(aim, acts, best)
	if tick % 2 == 0 or (arena.gun != null and arena.gun.trigger.spec.auto):
		buttons |= fire
	if rolls and tick % ROLL_EVERY == 0:
		buttons |= roll
	return TickInput.new(buttons, was.move_x, was.move_y)
