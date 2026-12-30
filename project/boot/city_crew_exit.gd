class_name CityCrewExit
extends VehicleCrewExit
## n45 (--free-spot-n45): the crew of a cruiser that hunts a driven car, let into the city's sim one
## by one (SimConst.M_OUT). The places are CityChase.crew_out's.

## An officer who fetches Rivet comes from no further than this, and clears cars by this much.
const FETCH_M: float = 9.0
const FETCH_R: float = 0.25

var _city: CitySystem = null


func _init(city: CitySystem) -> void:
	_city = city


func size(squad: bool) -> int:
	return int(CityHeatTune.load_table().sim_tune[SimConst.PT_SQUAD if squad else SimConst.PT_CREW])


func out(b: VehicleBody, door: Vector2, to: Vector2, squad: bool, k: int) -> bool:
	return into(_city.sim, [b.pos, b.head, door, to], squad, k)


## He starts under the car's roof at the front or the rear door (behind the car when `door` is
## there) and walks to his place. car: its place and heading, `door`, and what he faces.
func into(sim: CitySimBackend, car: Array[Vector2], squad: bool, k: int) -> bool:
	var tune: PackedFloat64Array = CityHeatTune.load_table().sim_tune
	var head: Vector2 = car[1]
	var way: Vector2 = car[2] - car[0]
	var behind: bool = absf(way.dot(head)) > absf(way.dot(head.orthogonal()))
	var seat: float = SimConst.CREW_FRONT_M if k % 2 == 0 else SimConst.CREW_REAR_M
	var from: Vector2 = car[0] + way.normalized() * SimConst.CREW_SEAT_M + head * seat
	if behind:
		from = car[0] + way.normalized() * (VehicleBody.PARKED_HALF.x - 0.5)
	@warning_ignore("integer_division")
	var along: float = (0.5 * (size(squad) - 1) - k / 2) * CityChase.CREW_STEP_M * (1 - 2 * (k % 2))
	var to: Vector2 = car[2] + (head.orthogonal() if behind else head) * along
	var face: Vector2 = (car[3] - from).normalized()
	var look: float = tune[SimConst.PT_SQUAD_V0 + k % 2] if squad else float(SimConst.ART_COP)
	var fl: int = SimConst.F_PROMOTED | SimConst.F_ENGAGED | SimConst.F_CREW
	var spec: Array = [
		SimConst.K_COP, from.x, from.y, face.x, face.y, look, fl, CityChase.COP_MPS, 0.0, 0.0
	]
	var slot: int = sim.spawn(PackedFloat64Array(spec))
	sim.get_out(slot, to.x, to.y, k * SimConst.CREW_GAP_S)
	return slot >= 0


func fetch(svc: VehicleService, spot: Vector2) -> bool:
	var snap: PackedFloat64Array = _city.sim.snapshot()
	var best: int = -1
	var best_m: float = FETCH_M
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var stands: bool = int(snap[r + 2]) in [SimConst.M_WALK, SimConst.M_AIM]
		if int(snap[r + 1]) != SimConst.K_COP or not stands:
			continue
		var at: Vector2 = Vector2(snap[r + 4], snap[r + 5])
		if at.distance_to(spot) < best_m and VehicleDoorPath.clear(svc, at, spot, FETCH_R):
			best_m = at.distance_to(spot)
			best = int(snap[r])
	if best >= 0:
		_city.sim.get_out(best, spot.x, spot.y, 0.0)
	return best >= 0
