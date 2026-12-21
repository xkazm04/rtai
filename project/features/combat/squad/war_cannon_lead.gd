class_name WarCannonLead
extends RefCounted
## wk03 CB-03: `--war-lead=on`, the war machine's cannon leads a moving Rivet. Through the tell
## the landing point is RocketLead.orbit about the machine (bearing and range extrapolated over the
## lock plus the shell's flight, at the cannon row's `aim_lead`), and it locks for the squad's
## last `aim_lock_ticks` of the tell, like the rocket trooper's aim, so a steady walk is hit and a
## change of course after the lock is not. `off` (the default) is the before: the landing is where
## Rivet stands every tick of the tell.

const FLAG: String = "--war-lead"

## Tests and dev trials: &"on" / &"off" overrides the launch flag; &"" reads it.
static var mode: StringName = &""

var _seen_tick: int = -2
var _seen: Vector2 = Vector2.ZERO
var _point: Vector2 = Vector2.INF


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return _flag() == "on"


## The cannon's landing point this tell tick (`h` the machine, `w` its cannon).
func landing(h: Fighter, arena: CombatArena, w: EnemyWeapon) -> Vector2:
	var target: Vector2 = SquadMemory.target(arena)
	if not on() or w.aim_lead <= 0.0:
		return target
	var lock: int = arena.squad_ai.pit.roster.aim_lock_ticks
	if _point.is_finite() and h.tell_left <= lock:
		return _point
	var consecutive: bool = arena.tick == _seen_tick + 1
	var previous: Vector2 = _seen if consecutive else target
	_seen_tick = arena.tick
	_seen = target
	var flight: float = h.pos.distance_to(target) / maxf(1.0, w.speed_mps)
	var seconds: float = lock * SimClock.TICK_DT + flight
	_point = RocketLead.orbit(h.pos, previous, target, seconds, w.aim_lead)
	return _point


## A new tell starts: forget the last lock.
func reset() -> void:
	_point = Vector2.INF
	_seen_tick = -2


static func _flag() -> String:
	return LaunchArgs.value(FLAG)
