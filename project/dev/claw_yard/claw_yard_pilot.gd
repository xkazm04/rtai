class_name ClawYardPilot
extends GauntletPilot
## The yard's Rivet: he aims along `aim`, walks along `move` and presses melee (and guard) only on
## the ticks the yard asks for.

var aim: Vector2 = Vector2.RIGHT
var move: Vector2 = Vector2.ZERO
var melee: bool = false
var guard: bool = false
var _actions: PlayerActions


func bind(_run: GauntletRun, session: ArenaSession) -> void:
	_actions = session.actions


func sample(_tick: int) -> TickInput:
	if _actions == null:
		return TickInput.new()
	var buttons: int = PlayerCommand.pack_aim(aim, _actions, 1.5)
	if melee:
		buttons |= 1 << _actions.bit(&"melee")
	if guard:
		buttons |= 1 << _actions.bit(&"guard")
	return TickInput.new(
		buttons, roundi(move.x * TickInput.AXIS_MAX), roundi(move.y * TickInput.AXIS_MAX)
	)
