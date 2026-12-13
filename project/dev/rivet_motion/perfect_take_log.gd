class_name PerfectTakeLog
extends ArenaHook
## n39 rivet, read-only: counts what Rivet's guard did in a run. One `perfect-take:` line per
## street opening a perfect parry paid, and a running total every EVERY ticks and at each wave's
## end: contacts turned, perfect ones, openings paid, hp lost, guard breaks, kills.

const EVERY: int = 600

var _paid: int = 0
var _hp: float = -1.0
var _lost: float = 0.0


func step(stage: ArenaStage, tick: int) -> void:
	var guard: PlayerGuard = stage.pilot.guard
	var rivet: Fighter = stage.arena.rivet
	if _hp >= 0.0 and rivet.hp < _hp:
		_lost += _hp - rivet.hp
	_hp = rivet.hp
	if guard == null:
		return
	if guard.perfect.paid != _paid:
		_paid = guard.perfect.paid
		Log.info("perfect-take", "tick=%d opened foe=%d" % [tick, guard.perfect.foe_id])
	if tick % EVERY == 0:
		Log.info(
			"perfect-take",
			(
				"tick=%d total turned=%d perfect=%d paid=%d hp_lost=%.0f breaks=%d kills=%d"
				% [
					tick,
					guard.turned(),
					guard.perfect.landed,
					guard.perfect.paid,
					_lost,
					guard.breaks,
					stage.arena.kills
				]
			)
		)
