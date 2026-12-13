class_name GuardPatternBot
extends GauntletTestPlayer
## n39 rivet: the shipped gauntlet bot with its guard hand on a fixed pattern and its roll taken
## away, to measure that the street's perfect parry (PerfectStreet) cannot be farmed.
##   hold  never lets go                 mash  4 ticks up, 4 down
##   tap   UP ticks up, then the rule's own rearm down: the blind rhythm at the rule's edge
##         (every raise is fresh; it pays only when a round happens to arrive inside it)

const PATTERNS: Array[StringName] = [&"hold", &"mash", &"tap"]

var pattern: StringName = &"mash"
var _guard: int = 0
var _roll: int = 0


func bind(run: GauntletRun, session: ArenaSession) -> void:
	super.bind(run, session)
	_guard = 1 << session.actions.bit(&"guard")
	_roll = 1 << session.actions.bit(&"roll")


func sample(tick: int) -> TickInput:
	var word: TickInput = super.sample(tick)
	var buttons: int = word.buttons & ~_roll
	buttons = buttons | _guard if up_at(pattern, tick) else buttons & ~_guard
	return TickInput.new(buttons, word.move_x, word.move_y)


static func up_at(kind: StringName, tick: int) -> bool:
	var row: Perfect = Perfect.row()
	match kind:
		&"hold":
			return true
		&"tap":
			return tick % (row.parry_ticks + row.rearm_ticks) < row.parry_ticks
	@warning_ignore("integer_division")
	return (tick / 4) % 2 == 0
