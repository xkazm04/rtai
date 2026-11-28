extends "res://dev/foes_n31/waiting_probe.gd"
## Use the stock gauntlet, enrollment and waiting windows with the idle-tick classifier.

const IdleTally = preload("res://dev/foes_n33/idle_tally.gd")


func _make_tally() -> Tally:
	return IdleTally.new(run)


func _before_step() -> void:
	(_tally as IdleTally).before_tick(session.stage)
