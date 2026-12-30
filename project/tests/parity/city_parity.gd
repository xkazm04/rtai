class_name CityParity
extends RefCounted
## NAT-06 parity: the GDScript reference vs the native CitySim on the same chunks, the same
## spawn RNG stream, fixed dt, with the camera sweeping 300 m so actors cross tiers, despawn and
## respawn; traffic, pursuit police, a riot with cops shooting. Every CHECK_EVERY steps the full
## snapshots must be EXACTLY equal. plant_at >= 0 plants a mutation (an ulp-sized nudge to one
## rioter of side b) to prove the gate can fail (TST-05).

const CHECK_EVERY: int = 30
## Every STRIKE_EVERY steps a car hits two people on both sides (the vehicles feature's strike()):
## one lethal, one knockdown, so that write is held to parity too.
const STRIKE_EVERY: int = 97
## Every OBST_EVERY steps the obstacle list (set_obstacles(), the vehicles feature's service cars)
## is re-placed 9 m ahead of the first cars of side a's snapshot, so traffic brakes for it, stands
## longer than CitySimCarPass.PASS_WAIT_S and pulls out into the oncoming lane to pass.
const OBST_EVERY: int = 300
## Every SCARE_EVERY steps a bang 1.5 m off the first live person (scare(), lane human-reactions).
const SCARE_EVERY: int = 61
const SIM_SEED: int = 4242
const SPAWN_SEED: int = 99
const RIOT: Vector2 = Vector2(64.0 * 8 + 12.0, 64.0 * 8 + 12.0)

## n45: 1 = both sides drive the tidy traffic (set_traffic), and halfway the police are called.
var traffic: int = 0
## n45: 1 = both sides under set_free_spot; from halfway six police cars are on their way at heat 3.
var free_spot: int = 0
## n45 swing back: the mode each side (a, b) has; they differ only for a planted fault in that rule.
var swing_back: Vector2i = Vector2i.ZERO
## n45 city spell: the mode each side (a, b) has, as swing_back.
var city_spell: Vector2i = Vector2i.ZERO
## Officers seen getting out of a car (M_OUT) on side a: a run without one proves nothing.
var got_out: int = 0
var result: Dictionary = {}


func run(a: CitySimBackend, b: CitySimBackend, steps: int, plant_at: int) -> bool:
	var gen: CityGen = CityGen.from_tables(
		"res://data/tables/city_district.json", "res://data/tables/city_textures.json"
	)
	var sa: CitySpawner = _side(a, gen, Vector2i(swing_back.x, city_spell.x))
	var sb: CitySpawner = _side(b, gen, Vector2i(swing_back.y, city_spell.y))
	var mismatch: int = -1
	var checks: int = 0
	var us: PackedInt64Array = PackedInt64Array([0, 0])
	var diff: float = 0.0
	var counts: PackedInt32Array = PackedInt32Array([0, 0])  # body knockdowns, car hits
	for st: int in steps:
		var cam: Vector2 = RIOT - Vector2(150, 0) + Vector2(300.0 * st / steps, 0)
		var tg: Vector2 = RIOT + Vector2(cos(st * 0.01), sin(st * 0.01)) * 5.0
		CityParityBody.set_bodies(a, b, st, RIOT)
		var t0: int = Time.get_ticks_usec()
		a.step(SimClock.TICK_DT, cam.x, cam.y, tg.x, tg.y)
		var t1: int = Time.get_ticks_usec()
		b.step(SimClock.TICK_DT, cam.x, cam.y, tg.x, tg.y)
		us[0] += t1 - t0
		us[1] += Time.get_ticks_usec() - t1
		CityParityBody.count(a.body_result(), counts)
		_vehicle_inputs(a, b, st)
		_call_police([a, b], st, steps)
		if st == plant_at:
			_plant(b)
		var made_a: int = sa.tick(cam, false)
		var made_b: int = sb.tick(cam, false)
		if made_a != made_b:
			mismatch = st
			break
		if st % CHECK_EVERY == CHECK_EVERY - 1 or st == steps - 1:
			checks += 1
			diff = _compare(a.snapshot(), b.snapshot())
			diff = maxf(diff, _compare(a.body_result(), b.body_result()))
			if diff != 0.0:
				mismatch = st
				break
	_report(a, b, [steps, checks, mismatch, counts[0], counts[1]], us, diff)
	return mismatch < 0


## modes = its swing back and city spell.
func _side(sim: CitySimBackend, gen: CityGen, modes: Vector2i) -> CitySpawner:
	sim.init(SIM_SEED)
	sim.set_radii(80.0, 160.0, 14.0)
	sim.set_traffic(traffic)
	sim.set_free_spot(free_spot)
	sim.set_swing_back(modes.x)
	sim.set_city_spell(modes.y)
	var res: CityResidency = CityResidency.new(ChunkSource.new(gen), sim, SimConst.CITY_CHUNKS)
	for cy: int in range(2, 9):
		for cx: int in range(2, 9):
			res.adopt(Vector2i(cx, cy), gen.gen_chunk(cx, cy))
	var reg: RngRegistry = RngRegistry.new(SPAWN_SEED)
	var sp: CitySpawner = CitySpawner.new(sim, res, reg.stream(&"city_spawn"))
	sp.targets = CityTargets.street(150, 70, 6)
	sp.set_bikes(0.25, reg.stream(&"city_bikes"))  # d9: a quarter bikes, their branches compared
	@warning_ignore("return_value_discarded")
	sp.tick(RIOT - Vector2(150, 0), true)
	sp.riot_c = RIOT
	for k: int in 80:
		@warning_ignore("return_value_discarded")
		sp.try_riot(RIOT, 0.0, 12.0, false)
	for k: int in 30:
		@warning_ignore("return_value_discarded")
		sp.try_riot(RIOT, 22.0, 34.0, true)
	return sp


## n45: halfway through a tidy run both sides hear heat 2, so idle and dispatched police cars mix.
func _call_police(sims: Array[CitySimBackend], st: int, steps: int) -> void:
	_send_crews(sims, st, steps)
	if traffic == 1 and st == steps >> 1:
		for sim: CitySimBackend in sims:
			sim.set_heat(2, RIOT.x, RIOT.y)


## n45 free spot: from halfway heat 3 stands at the riot and six police cars, one every 40 steps,
## stop 9 m from it: their squads get out one after the other, some under fire.
func _send_crews(sims: Array[CitySimBackend], st: int, steps: int) -> void:
	if free_spot == 0:
		return
	var snap: PackedFloat64Array = sims[0].snapshot()
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		got_out += 1 if int(snap[r + 2]) == SimConst.M_OUT else 0
	var k: int = st - (steps >> 1)
	if k < 0 or k % 40 != 0 or k >= 240:
		return
	var at: Vector2 = RIOT + Vector2(9.0, 0.0).rotated(k / 40.0)
	var fl: int = SimConst.F_PROMOTED | SimConst.F_ENGAGED
	var spec: Array = [SimConst.K_PCAR, at.x, at.y, 1.0, 0.0, CitySpawner.ART_POLICE_CAR, fl]
	for sim: CitySimBackend in sims:
		sim.set_heat(3, RIOT.x, RIOT.y)
		@warning_ignore("return_value_discarded")
		sim.spawn(PackedFloat64Array(spec + [17.0, at.y, 0]))


## The same player body spec on both sides before the step (features/bodies).
## The vehicles feature's writes, the same on both sides: strikes and the obstacle list.
static func _vehicle_inputs(a: CitySimBackend, b: CitySimBackend, st: int) -> void:
	if st % STRIKE_EVERY == 48:
		_strike(a, st)
		_strike(b, st)
	if st % SCARE_EVERY == 20:
		var snap: PackedFloat64Array = a.snapshot()
		if snap.size() >= SimConst.SNAP_STRIDE and snap[0] < SimConst.SNAP_PROJ_BASE:
			a.scare(snap[4] + 1.5, snap[5])
			b.scare(snap[4] + 1.5, snap[5])
	if st % OBST_EVERY == 7:
		var xy: PackedFloat64Array = _obstacles(a.snapshot())
		a.set_obstacles(xy)
		b.set_obstacles(xy)


## The first two live, standing people of the snapshot: the first killed, the second knocked down.
static func _strike(sim: CitySimBackend, st: int) -> void:
	var snap: PackedFloat64Array = sim.snapshot()
	var hit: int = 0
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if int(snap[r]) >= SimConst.SNAP_PROJ_BASE or hit == 2:
			return
		var k: int = int(snap[r + 1])
		if (k == SimConst.K_PED or k == SimConst.K_COP) and int(snap[r + 2]) != SimConst.M_DEAD:
			sim.strike(int(snap[r]), 9.0 + st * 0.001, -3.0, hit == 0)
			hit += 1


## A point 9 m ahead of each of the first OBST_MAX cars in `snap`.
static func _obstacles(snap: PackedFloat64Array) -> PackedFloat64Array:
	var xy: PackedFloat64Array = PackedFloat64Array()
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if int(snap[r]) >= SimConst.SNAP_PROJ_BASE or xy.size() >= SimConst.OBST_MAX * 2:
			break
		if int(snap[r + 1]) == SimConst.K_CAR:
			@warning_ignore("return_value_discarded")
			xy.append_array([snap[r + 4] + snap[r + 6] * 9.0, snap[r + 5] + snap[r + 7] * 9.0])
	return xy


## 0.0 when identical; otherwise the largest absolute difference (INF when sizes differ).
static func _compare(x: PackedFloat64Array, y: PackedFloat64Array) -> float:
	if x.size() != y.size():
		return INF
	var worst: float = 0.0
	for k: int in x.size():
		if x[k] != y[k]:
			worst = maxf(worst, maxf(absf(x[k] - y[k]), 1e-300))
	return worst


## Nudges every live rioter's riot centre by about an ulp: any rioter outside its circle then
## steers a hair differently, which must show up in the next snapshot check.
static func _plant(sim: CitySimBackend) -> void:
	var snap: PackedFloat64Array = sim.snapshot()
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if int(snap[r]) >= SimConst.SNAP_PROJ_BASE:
			return
		if int(snap[r + 2]) == SimConst.M_RIOT:
			sim.set_riot_centre(int(snap[r]), RIOT.x + 1e-9, RIOT.y)


func _report(
	a: CitySimBackend, b: CitySimBackend, n: Array[int], us: PackedInt64Array, diff: float
) -> void:
	var steps: int = n[0]
	result = {
		"backends": [String(a.backend_name()), String(b.backend_name())],
		"steps": steps,
		"checks": n[1],
		"exact": n[2] < 0,
		"first_mismatch_step": n[2],
		"body_knockdowns": n[3],
		"body_car_hits": n[4],
		"max_abs_diff": diff if is_finite(diff) else -1.0,
		"snapshot_floats": a.snapshot().size(),
		"counters_a": Array(a.get_counters()),
		"counters_b": Array(b.get_counters()),
		"step_ms_a": us[0] / 1000.0 / steps,
		"step_ms_b": us[1] / 1000.0 / steps,
		"debug_build": OS.is_debug_build(),
		"final_sha_a": _sha(a.snapshot()),
		"final_sha_b": _sha(b.snapshot()),
	}


## A short digest of the last snapshot, so two builds can show their sims ended in the same state
## (n15 t-4: before/after a sim change) without shipping 1200 steps of floats.
static func _sha(snap: PackedFloat64Array) -> String:
	var h: HashingContext = HashingContext.new()
	@warning_ignore("return_value_discarded")
	h.start(HashingContext.HASH_SHA256)
	@warning_ignore("return_value_discarded")
	h.update(snap.to_byte_array())
	return h.finish().hex_encode().left(16)
