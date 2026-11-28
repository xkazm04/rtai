extends "res://dev/foes_n31/waiting_probe.gd"
## Use the stock gauntlet, enrollment and waiting windows with the idle-tick classifier.

const IdleTally = preload("res://dev/foes_n33/idle_tally.gd")
const PANIC_FLAG: String = "--foe-ranged-panic"

var _panic_scale: float = -1.0


static func read_scale(args: ArenaArgs) -> float:
	var value: String = args.text(PANIC_FLAG)
	var scale: float = value.to_float()
	if not value.is_valid_float() or not is_finite(scale) or scale < 0.0 or scale > 1.0:
		return -1.0
	@warning_ignore("return_value_discarded")
	args.values.erase(PANIC_FLAG)
	return scale


func _invalid_arg(args: ArenaArgs) -> String:
	if args.has(PANIC_FLAG):
		_panic_scale = read_scale(args)
		if _panic_scale < 0.0:
			return "%s=%s" % [PANIC_FLAG, args.text(PANIC_FLAG)]
	return super._invalid_arg(args)


func _make_tally() -> Tally:
	if _panic_scale >= 0.0:
		session.stage.arena.squad_ai.pit.roster.ranged_panic_scale = _panic_scale
	return IdleTally.new(run)


func _before_step() -> void:
	(_tally as IdleTally).before_tick(session.stage)
