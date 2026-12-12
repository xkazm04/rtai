class_name SparPressure
extends InputSource
## Two deliberately bad habits. Pursue at claw reach and buffer every swing. Optionally press
## roll as soon as possible too. Neither version reads a tell, a guard or a combo opening.

var _rivet: Fighter
var _other: Fighter
var _actions: PlayerActions
var _roll: bool


func _init(session: ArenaSession, hook: BossHook, roll: bool) -> void:
	_rivet = session.stage.arena.rivet
	_other = hook.fight.body
	_actions = session.actions
	_roll = roll


func sample(tick: int) -> TickInput:
	var offset: Vector2 = _other.pos - _rivet.pos
	var dir: Vector2 = offset.normalized()
	var bits: int = PlayerCommand.pack_aim(dir, _actions) | _actions.draw_sidearm(tick)
	var gap: float = offset.length() - _other.radius_m - _rivet.radius_m - BossBotDuel.SKIN_M
	if tick % BossBotDuel.SWING_EVERY == 0:
		bits |= 1 << _actions.bit(&"melee")
	if _roll and tick % 2 == 1:
		bits |= 1 << _actions.bit(&"roll")
	var move: Vector2 = dir * clampf(gap, 0.0, 1.0) * TickInput.AXIS_MAX
	return TickInput.new(bits, roundi(move.x), roundi(move.y))
