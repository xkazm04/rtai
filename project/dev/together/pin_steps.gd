class_name PinSteps
extends RefCounted
## Where Torque gives way (TorquePin): how far he goes in each state of the fight, and the runs of
## it, so a film can be started at one. Reads only.

## A run of giving way this long (m) in one state is written down.
const LONG_M: float = 0.35

var metres: Dictionary[String, float] = {}
var runs: Array[String] = []
var _given: int = 0
var _at: Vector2 = Vector2.INF
var _state: String = ""
var _run: float = 0.0
var _since: int = 0


func watch(fight: PinFight) -> void:
	if fight.boss == null:
		return
	var f: BossFight = fight.boss.fight
	var pin: TorquePin = (f.moves as TorqueMoves).pin
	var state: String = BossFight.State.keys()[f.state]
	if f.state in [BossFight.State.WINDUP, BossFight.State.RECOVER]:
		state += " " + String(f.attack.id)
	var gave: bool = pin.given > _given and _at != Vector2.INF
	if not gave or state != _state:
		_close(fight.session.tick())
		_state = state
		_since = fight.session.tick()
	if gave:
		var step: float = f.body.pos.distance_to(_at)
		_run += step
		var id: String = state.get_slice(" ", 0)
		metres[id] = metres.get(id, 0.0) + step
	_given = pin.given
	_at = f.body.pos


func said() -> String:
	var parts: Array[String] = []
	for id: String in metres:
		parts.append("%s %.1f m" % [id, metres[id]])
	return "gives way %s; runs: %s" % [", ".join(parts), ", ".join(runs)]


func _close(tick: int) -> void:
	if _run >= LONG_M:
		runs.append("%d-%d %s %.2f" % [_since, tick, _state, _run])
	_run = 0.0
