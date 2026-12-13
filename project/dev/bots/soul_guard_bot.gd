class_name SoulGuardBot
extends GauntletTestPlayer
## n39 ghosts: the shipped gauntlet bot with its guard hand replaced by a fixed pattern and its
## roll taken away, to measure that the soul answer (SoulAnswer) cannot be farmed: `mash` taps
## the guard 4 ticks up, 4 down for the whole run; `hold` never lets go of it. `timed` (round
## 2) is the other end: the shipped bot whole, but it raises the guard TIMED_LEAD ticks before
## a round lands instead of its profile's 5 to 18, a player who parries on purpose.

const TIMED_LEAD: int = 3

var pattern: StringName = &"mash"
var _guard: int = 0
var _roll: int = 0


func bind(run: GauntletRun, session: ArenaSession) -> void:
	if pattern == &"timed":
		_skill.guard_lead_ticks = TIMED_LEAD
	super.bind(run, session)
	_guard = 1 << session.actions.bit(&"guard")
	_roll = 1 << session.actions.bit(&"roll")


func sample(tick: int) -> TickInput:
	var word: TickInput = super.sample(tick)
	if pattern == &"timed":
		return word
	@warning_ignore("integer_division")
	var up: bool = pattern == &"hold" or (tick / 4) % 2 == 0
	var buttons: int = word.buttons & ~_roll
	buttons = buttons | _guard if up else buttons & ~_guard
	return TickInput.new(buttons, word.move_x, word.move_y)
