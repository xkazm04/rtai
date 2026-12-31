class_name HoldFire
extends RefCounted
## n45 (--chase-bites-n45, sim, free roam only): while the police have Rivet's stopped car in their
## sights (VehiclePursuitHalt) an officer aims for AIM_S before a round instead of the table's time,
## so no round comes before he had his moment to drive out; and who stands in his way then leaps
## aside (CrewLeap).

const AIM_S: float = 3.0

## True while they hold it (boot wires it; unset = never).
var asked: Callable = Callable()
var leap: CrewLeap = CrewLeap.new()
var _held: bool = false


## `rivet`: where he is (INF: nobody leaps).
func step(
	sim: CitySimBackend, tune: CityHeatTune, men: BlockMen, rivet: Vector2 = Vector2.INF
) -> void:
	if not asked.is_valid():
		return
	var hold: bool = asked.call()
	if hold:
		var t: PackedFloat64Array = tune.sim_tune.duplicate()
		t[SimConst.PT_TELL_S] = AIM_S
		t[SimConst.PT_LOCK_S] = tune.aim_s.y
		sim.set_police(t)
	elif _held:
		sim.set_police(men.tune_now() if men != null else tune.sim_tune)
	_held = hold
	if rivet != Vector2.INF:
		leap.step(sim, hold, rivet, men)
