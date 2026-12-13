extends "res://features/gauntlet/bot/gauntlet_bot.gd"
## n39 squad gauge, `--turtle`: the gauntlet bot, except that it plays a turtle part of the time:
## it stands, holds the guard up and turns to the nearest foe (a late turn: every TURN_TICKS).
## `--turtle=cycle` (the default): every other PERIOD of a live fight, wherever the fight is.
## `--turtle=stand`: from the tick a wave is first seen (a foe inside SEEN_M) for STAND ticks,
## so the wave walks up to a Rivet who never moved. The gauge tallies the turtle ticks on their
## own: "does the wave wrap a standing, guarding Rivet" has a number.

const PERIOD: int = 10 * SimClock.TICK_RATE
const TURN_TICKS: int = 24
const NEAR_M: float = 14.0
const MIN_FOES: int = 3
const SEEN_M: float = 30.0
const STAND: int = 20 * SimClock.TICK_RATE

var turtling: bool = false
var stand: bool = false
var _stand_from: int = -1
var _actions: PlayerActions
var _aim: Vector2 = Vector2.RIGHT


func bind(run: GauntletRun, session: ArenaSession) -> void:
	super.bind(run, session)
	_actions = session.actions


func sample(tick: int) -> TickInput:
	var input: TickInput = super.sample(tick)
	var rivet: Fighter = _stage.arena.rivet
	var near: int = 0
	var seen: int = 0
	var nearest: Fighter = null
	for foe: Fighter in _stage.arena.hostiles:
		if not foe.alive() or foe.pos.distance_to(rivet.pos) > SEEN_M:
			continue
		seen += 1
		if nearest == null or foe.pos.distance_to(rivet.pos) < nearest.pos.distance_to(rivet.pos):
			nearest = foe
		near += int(foe.pos.distance_to(rivet.pos) <= NEAR_M)
	if seen == 0:
		_stand_from = -1
	elif _stand_from < 0:
		_stand_from = tick
	@warning_ignore("integer_division")
	turtling = rivet.alive() and near >= MIN_FOES and (tick / PERIOD) % 2 == 1
	if stand:
		turtling = rivet.alive() and seen >= MIN_FOES and tick - _stand_from < STAND
	if not turtling:
		return input
	if tick % TURN_TICKS == 0:
		_aim = rivet.pos.direction_to(nearest.pos)
	var bit: int = _actions.bit(&"guard")
	return TickInput.new((1 << bit if bit >= 0 else 0) | PlayerCommand.pack_aim(_aim, _actions))
