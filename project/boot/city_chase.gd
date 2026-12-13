class_name CityChase
extends RefCounted
## Composition-root glue for night n39's car chase (LAY-05: vehicles never names the city or the
## police): the city's heat also counts a hunting cruiser that has Rivet in sight (so a chase by
## car does not cool while two cruisers sit on his bumper), and a cruiser that stops lets out the
## wanted level's own crew, spawned as the sim's dispatched cars spawn theirs. Both are inert
## without CarsN39.on(): VehicleService.night is null, nobody asks.

const CREW_SIDE_M: float = 2.0
const CREW_STEP_M: float = 1.4
const COP_MPS: float = 3.4
const HULL_CLEAR_M: float = 3.2


## The city's heat, asked each tick whether a cruiser sees Rivet.
static func heat(city: CitySystem, vehicles: VehicleService) -> CityHeat:
	var h: CityHeat = CityHeat.new(city)
	h.also_seen = func() -> bool: return vehicles.night != null and vehicles.night.pursuit.sees
	return h


## The crew of a cruiser stopped at `at` (heading `head`) gets out on the side facing `toward`
## (the far side when that spot is inside the car it has pinned):
## the heat table's crew, or at wanted level 3 (`squad`) its squad in the squad's two looks
## (CitySimPoliceCars.car_unload's rule, through the same spawn). Returns the officers let out.
static func crew_out(
	sim: CitySimBackend, at: Vector2, head: Vector2, toward: Vector2, squad: bool
) -> int:
	var tune: PackedFloat64Array = CityHeatTune.load_table().sim_tune
	var n: int = int(tune[SimConst.PT_SQUAD if squad else SimConst.PT_CREW])
	var side: Vector2 = Vector2(-head.y, head.x)
	if side.dot(toward - at) < 0.0:
		side = -side
	if (at + side * CREW_SIDE_M).distance_to(toward) < HULL_CLEAR_M:
		side = -side  # that side is Rivet's car itself (a pin is hull to hull): the far door
	var fl: int = SimConst.F_PROMOTED | SimConst.F_ENGAGED | SimConst.F_CREW
	var made: int = 0
	for k: int in n:
		var along: float = float(k) * CREW_STEP_M - 0.5 * CREW_STEP_M * float(n - 1)
		var p: Vector2 = at + side * CREW_SIDE_M + head * along
		var look: float = tune[SimConst.PT_SQUAD_V0 + k % 2] if squad else float(SimConst.ART_COP)
		var spec: Array = [SimConst.K_COP, p.x, p.y, side.x, side.y, look, fl, COP_MPS, 0.0, 0.0]
		made += 1 if sim.spawn(PackedFloat64Array(spec)) >= 0 else 0
	return made
