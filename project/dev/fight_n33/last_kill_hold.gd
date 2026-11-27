class_name LastKillHold
extends RefCounted
## n33 fight 01d (dev only): how many ticks the pick cards wait so the wave's last death finishes.
## It watches the session's kills like the probe's LastKillNeed and, when the cards are due, answers
## with that death's ticks still owed plus a grace, clamped to [FLOOR_TICKS, CAP_TICKS].

const GRACE_TICKS: int = 10
const FLOOR_TICKS: int = 36
const CAP_TICKS: int = 150

var need: LastKillNeed = null
var _session: GauntletSession = null


static func clamp_hold(owed: int) -> int:
	return clampi(owed + GRACE_TICKS, FLOOR_TICKS, CAP_TICKS)


func attach(session: GauntletSession) -> void:
	_session = session
	var hooks: SignatureKills = session.kills_hook.kills
	need = LastKillNeed.new(hooks.gibs)
	@warning_ignore("return_value_discarded")
	hooks.killed.connect(
		func(v: int, ser: int, row: SignatureKill, _a: Vector2, _d: Vector2) -> void:
			need.on_killed(v, ser, row, _session.tick())
	)
	@warning_ignore("return_value_discarded")
	session.stage.arena.kill_landed.connect(
		func(v: Fighter, w: StringName, _d: Vector2, _a: Vector2, _k: StringName) -> void:
			need.on_landed(v, w, _session.tick())
	)


## Ticks to hold from now (the clear tick).
func ticks() -> int:
	var now: int = _session.tick()
	var last: LastKillRec = need.last_before(now)
	if last == null:
		return FLOOR_TICKS
	if last.serial >= 0:
		need.settle_ahead(last, now, _session.kills_hook.kills.hold)
	return clamp_hold(last.needed() - (now - last.tick))
