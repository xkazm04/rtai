class_name CrewFade
extends RefCounted
## n45 (--free-spot-n45, view only): an officer getting out of his car (SimConst.M_OUT) fades in
## while he is still inside its body, as Rivet does at his own door (VehicleDoorView). The crowd's
## far drawing has no fade: it stays undrawn until he is clear of the car. An officer who stood in
## the street a tick ago gets out of no car: he leaps aside (BlockMen) or runs to Rivet's door
## (VehiclePursuitHalt), and is drawn as he was.

## From where he starts (SimConst.CREW_SEAT_M) to the car's side.
const CLEAR_M: float = 0.45

var _from: Dictionary[int, Vector2] = {}
var _rigs: Dictionary[int, CutRig] = {}
var _stood: Dictionary[int, bool] = {}
var _leaps: bool = BlockMen.on() or VehiclePursuitPlan.on()


## After the rigs of this tick are chosen. Returns the slots no crowd drawing may show.
func show(snap: PackedFloat64Array, rigs: CharacterRigs) -> Array[int]:
	var inside: Array[int] = []
	var out: Dictionary[int, bool] = {}
	var stand: Dictionary[int, bool] = {}
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var slot: int = int(snap[r])
		var leaps: bool = _leaps and _stood.has(slot)
		if int(snap[r + 2]) != SimConst.M_OUT or leaps:
			if _leaps and int(snap[r + 1]) == SimConst.K_COP:
				stand[slot] = true
			continue
		var at: Vector2 = Vector2(snap[r + 4], snap[r + 5])
		rigs.meet(_from.has(slot))
		var from: Vector2 = _from.get_or_add(slot, at)
		var seen: float = clampf(at.distance_to(from) / CLEAR_M, 0.0, 1.0)
		out[slot] = true
		if seen < 1.0:
			inside.append(slot)
		_tint(slot, rigs.rig_for(slot), seen)
	_stood = stand
	rigs.wanted = out
	for slot: int in _from.keys():
		if not out.has(slot):
			_tint(slot, null, 1.0)
			@warning_ignore("return_value_discarded")
			_from.erase(slot)
	return inside


## The rig goes back to the pool as it came.
func _tint(slot: int, rig: CutRig, seen: float) -> void:
	var had: CutRig = _rigs.get(slot)
	if had != null and had != rig:
		had.modulate.a = 1.0
		@warning_ignore("return_value_discarded")
		_rigs.erase(slot)
	if rig != null:
		rig.modulate.a = seen
		_rigs[slot] = rig
