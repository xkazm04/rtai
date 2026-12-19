class_name OhmRelay
extends RefCounted
## One spent circuit in the gauntlet. The actual press segment has to cross the
## contact. Kerf's generous first-target snap cannot steer a missed press into it.

var enabled: bool = LaunchArgs.on("--relay-n41")
var at: Vector2 = Vector2.ZERO
var direction: Vector2 = Vector2.ZERO
var left: int = 0
var reserved: bool = false
## Last cursor sample for the idle preview only.
var view_input: PlayerCommand


func discharge(ghost: GhostDeploy, from: Vector2, to: Vector2) -> void:
	if not enabled or from == to or not ghost.dump.stage_now.arena is GauntletCombat:
		return
	var forms: GhostForms = ghost.dump.stage_now.pilot.ghosts.forms
	for id: StringName in [KerfStage.GHOST, OhmStage.GHOST]:
		if not forms.locks.allows(forms.table, id):
			return
	var tuning: SoulsN39 = ghost.dump.kerf.chain.tuning
	left = tuning.relay_ticks
	at = from
	direction = from.direction_to(to)


func step(ghost: GhostDeploy) -> void:
	if left <= 0:
		return
	if not ghost.dump.stage_now.arena.rivet.alive():
		left = 0
		reserved = false
	elif not reserved:
		left -= 1


func crosses(from: Vector2, cursor: Vector2) -> bool:
	if left <= 0 or from == cursor or (at - from).dot(cursor - from) <= 0:
		return false
	var near: Vector2 = Geometry2D.get_closest_point_to_segment(at, from, cursor)
	return near.distance_to(at) <= SoulsN39.shipped().circuit_half_m


## Reserve through the wind-up on a hit. An accepted straight cast spends it too.
func claim(from: Vector2, cursor: Vector2) -> void:
	reserved = crosses(from, cursor)
	if not reserved:
		left = 0


func release() -> void:
	if reserved:
		reserved = false
		left = 0


func write_state(out: StreamPeerBuffer) -> void:
	if left <= 0:
		return
	out.put_utf8_string("ohm_relay")
	out.put_32(left)
	out.put_8(int(reserved))
	for v: Vector2 in [at, direction]:
		out.put_float(v.x)
		out.put_float(v.y)
