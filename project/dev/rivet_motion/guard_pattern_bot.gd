class_name GuardPatternBot
extends GauntletTestPlayer
## n39 rivet: the shipped gauntlet bot with its guard hand replaced and its roll taken away, to
## measure that the street's perfect parry (PerfectStreet) cannot be farmed and that a person's
## timing still earns some.
##   hold   never lets go                 mash   4 ticks up, 4 down
##   tap    blind rhythm at the rule's edge: parry_ticks up, rearm_ticks down, so every raise is
##          fresh and pays whenever a round happens to arrive inside it
##   slow   the same blind tap at the whiff rule's edge: parry_ticks up, whiff_max_ticks down
##   late   a person: the shipped bot's own read of an incoming round (it raises BASE_LEAD ticks
##          ahead, to be safe), pressed LATE_LEAD ticks ahead instead, off by up to LATE_MISS
##          either way (a negative lead is a press after the round arrived: he takes it)
##   sharp  the same read, SHARP_LEAD ahead, off by up to SHARP_MISS

const PATTERNS: Array[StringName] = [&"hold", &"mash", &"tap", &"slow", &"late", &"sharp"]
## The `average` profile's guard_lead_ticks (test_player.json): run these with --bot=average.
const BASE_LEAD: int = 10
const LATE_LEAD: int = 3
const LATE_MISS: int = 5
const SHARP_LEAD: int = 2
const SHARP_MISS: int = 2

var pattern: StringName = &"mash"
var _guard: int = 0
var _roll: int = 0
var _wanted: int = -1
var _delay: int = 0
## A fixed sequence for the press errors (a dev bot: no sim stream is spent on it).
var _dice: int = 39


func bind(run: GauntletRun, session: ArenaSession) -> void:
	super.bind(run, session)
	_guard = 1 << session.actions.bit(&"guard")
	_roll = 1 << session.actions.bit(&"roll")


func sample(tick: int) -> TickInput:
	var word: TickInput = super.sample(tick)
	var buttons: int = word.buttons & ~_roll
	var up: bool = up_at(pattern, tick)
	if pattern in [&"late", &"sharp"]:
		up = _read(word.buttons & _guard != 0)
	buttons = buttons | _guard if up else buttons & ~_guard
	return TickInput.new(buttons, word.move_x, word.move_y)


## The shipped bot wants its guard up (`want`): the person's press comes later than that.
func _read(want: bool) -> bool:
	if not want:
		_wanted = -1
		return false
	_wanted += 1
	if _wanted == 0:
		var lead: int = LATE_LEAD + _off(LATE_MISS)
		if pattern == &"sharp":
			lead = SHARP_LEAD + _off(SHARP_MISS)
		_delay = BASE_LEAD - lead
	return _wanted >= _delay


## The next press error, -miss..miss.
func _off(miss: int) -> int:
	_dice = (_dice * 1103515245 + 12345) & 0x7fffffff
	return (_dice >> 8) % (2 * miss + 1) - miss


static func up_at(kind: StringName, tick: int) -> bool:
	var row: Perfect = Perfect.row()
	match kind:
		&"hold":
			return true
		&"tap":
			return tick % (row.parry_ticks + row.rearm_ticks) < row.parry_ticks
		&"slow":
			return tick % (row.parry_ticks + row.whiff_max_ticks) < row.parry_ticks
	@warning_ignore("integer_division")
	return (tick / 4) % 2 == 0
