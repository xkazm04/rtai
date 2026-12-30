class_name CityChase
extends RefCounted
## Composition-root glue for night n39's car chase (LAY-05: vehicles never names the city or the
## police): the city's heat also counts a hunting cruiser that has Rivet in sight (so a chase by
## car does not cool while two cruisers sit on his bumper), and a cruiser that stops lets out the
## wanted level's own crew, spawned as the sim's dispatched cars spawn theirs. Both are inert
## without CarsN39.on(): VehicleService.night is null, nobody asks.

const CREW_STEP_M: float = 1.4
## Round 4: surplus traffic is lifted only past this far from Rivet (off screen at the speed
## camera's 26 px/m in a 1920 x 1080 window: 37 x 21 m half-extents), one car a tick.
const THIN_OUT_M: float = 45.0
const COP_MPS: float = 3.4


## The city's heat, asked each tick whether a cruiser sees Rivet.
static func heat(city: CitySystem, vehicles: VehicleService) -> CityHeat:
	var h: CityHeat = CityHeat.new(city)
	h.also_seen = func() -> bool: return vehicles.night != null and vehicles.night.pursuit.sees
	if VehiclePursuitPlan.on():  # n45: the officers at his stopped car aim and wait
		h.hold_fire.asked = func() -> bool:
			var plan: VehiclePursuitPlan = vehicles.night.pursuit.plan if vehicles.night else null
			return plan != null and plan.halt.holding
	if vehicles.night != null and vehicles.night.pursuit.on_foot != null:  # n45: what the street sees
		vehicles.night.pursuit.on_foot.told = func() -> Vector2:
			return h.last_seen if h.seen else Vector2.INF
	return h


## The crew of a stopped cruiser (heading `head`) gets out round `door` (VehiclePursuitCrew.door:
## open ground beside the car), facing `toward`: the heat table's crew, or at wanted level 3
## (`squad`) its squad in the squad's two looks (CitySimPoliceCars.car_unload's counts, looks and
## flags, through the same spawn). Returns the officers let out.
static func crew_out(
	sim: CitySimBackend, door: Vector2, head: Vector2, toward: Vector2, squad: bool
) -> int:
	var tune: PackedFloat64Array = CityHeatTune.load_table().sim_tune
	var n: int = int(tune[SimConst.PT_SQUAD if squad else SimConst.PT_CREW])
	var face: Vector2 = (toward - door).normalized()
	var fl: int = SimConst.F_PROMOTED | SimConst.F_ENGAGED | SimConst.F_CREW
	var made: int = 0
	for k: int in n:
		var along: float = float(k) * CREW_STEP_M - 0.5 * CREW_STEP_M * float(n - 1)
		var p: Vector2 = door + head * along
		var look: float = tune[SimConst.PT_SQUAD_V0 + k % 2] if squad else float(SimConst.ART_COP)
		var spec: Array = [SimConst.K_COP, p.x, p.y, face.x, face.y, look, fl, COP_MPS, 0.0, 0.0]
		made += 1 if sim.spawn(PackedFloat64Array(spec)) >= 0 else 0
	return made


## The sim's rounds in the air within `radius` of `at`, as VehicleWorld.rounds_near records
## (id, x, y): a snapshot's projectile records follow its actors (SimArrays.snapshot).
static func rounds_near(snap: PackedFloat64Array, at: Vector2, radius: float) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	var r: int = 0
	while r < snap.size() and snap[r] < SimConst.SNAP_PROJ_BASE:
		r += SimConst.SNAP_STRIDE
	while r + 2 < snap.size():
		if Vector2(snap[r + 1], snap[r + 2]).distance_squared_to(at) <= radius * radius:
			out.append_array([snap[r], snap[r + 1], snap[r + 2]])
		r += 3
	return out


## The chase's thinned street (VehicleTrafficThin through CityVehicleWorld.thin_traffic): the
## city's car target is `share` of `base` (the target before the thinning; -1 = not thinned yet),
## and while more cars live than that, the nearest one past THIN_OUT_M of `at` leaves. share 1.0
## puts the base back. Returns the base to keep (-1 once restored).
static func thin(city: CitySystem, base: int, share: float, at: Vector2) -> int:
	var t: CityTargets = city.spawner.targets
	if share >= 1.0:
		t.cars = base if base >= 0 else t.cars
		return -1
	base = t.cars if base < 0 else base
	t.cars = roundi(base * share)
	if city.sim.get_counters()[SimConst.CN_CARS] > t.cars:
		var slot: int = nearest_car_past(city.sim.snapshot(), at, THIN_OUT_M)
		if slot >= 0:
			city.sim.kill(slot)
	return base


## The slot of the traffic car (not a police car) nearest `at` past `past` metres, else -1.
static func nearest_car_past(snap: PackedFloat64Array, at: Vector2, past: float) -> int:
	var best: int = -1
	var best_d: float = INF
	var r: int = 0
	while r + SimConst.SNAP_STRIDE <= snap.size() and snap[r] < SimConst.SNAP_PROJ_BASE:
		var d: float = Vector2(snap[r + 4], snap[r + 5]).distance_to(at)
		if int(snap[r + 1]) == SimConst.K_CAR and d > past and d < best_d:
			best_d = d
			best = int(snap[r])
		r += SimConst.SNAP_STRIDE
	return best


## n40: Rivet's body (null: nothing) knocked down at `at`, sliding along `away` as a car hit at
## `mps` throws him (bodies.json car_hit: slide_k, down_s); the blast costs no hp here.
static func fling(body: RivetBody, at: Vector2, away: Vector2, mps: float) -> void:
	if body == null:
		return
	var hit: Vector4 = body.table.car_hit
	body.pos = at
	body.knock_heading = away
	body.knock_speed = mps
	body.knock_vel = away * mps * hit.y
	body.knock_left = hit.z
