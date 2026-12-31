extends GutTest
## wk 04 AI-08 (--cop-fire=stop): an engaged city cop stands aiming PT_TELL_S (M_AIM) before every
## round, holds the aim still for the last PT_LOCK_S, and Rivet's body circle stops the round
## (FS_BODY_STOPS). Native and reference bit for bit over the heat ladder with Rivet's body on.

const CAM: Vector2 = Vector2(290.0, 300.0)
const TELL_S: float = 0.45
const LOCK_S: float = 0.15
## [from tick, level, last-seen x, y, Rivet x, y] (test_city_police_parity's ladder)
const PLAN: Array[Array] = [
	[0, 0, 0.0, 0.0, 320.5, 290.5],
	[60, 1, 288.5, 330.5, 320.5, 290.5],
	[700, 1, 285.5, 300.5, 286.5, 306.5],
	[900, 3, 296.5, 280.5, 296.5, 280.5],
	[1100, 2, 296.5, 280.5, 330.5, 280.5],
	[1300, 0, 296.5, 280.5, 330.5, 280.5],
]
const TICKS: int = 1500


func _tune() -> PackedFloat64Array:
	var t: PackedFloat64Array = SimArrays.f64(SimConst.PT_LEN)
	var base: Array[float] = [0.0, 3.0, 4.0, 6.0, 4.0, 3.0, 1.4]
	for k: int in base.size():
		t[k] = base[k]
	t[SimConst.PT_TELL_S] = TELL_S
	t[SimConst.PT_LOCK_S] = LOCK_S
	t[SimConst.PT_ROUND_HITS] = 1.0
	return t


func _body(at: Vector2) -> PackedFloat64Array:
	var b: PackedFloat64Array = SimArrays.f64(SimConst.BD_LEN)
	b[SimConst.BD_X] = at.x
	b[SimConst.BD_Y] = at.y
	b[SimConst.BD_ON] = 1.0
	b[SimConst.BD_R] = 0.45
	b[SimConst.BD_RP] = 0.3
	b[SimConst.BD_SHARE] = 0.5
	b[SimConst.BD_TACKLE] = 99.0
	return b


func _setup(sim: CitySimBackend) -> void:
	CityWallMap.paint(sim, true)
	sim.set_police(_tune())
	for k: int in 6:
		assert_gte(CityWallMap.spawn_cop(sim, Vector2(262.5 + 6.0 * k, 290.5)), 0)
	for k: int in 6:
		var spec: Array = [SimConst.K_PED, 270.5 + 3.0 * k, 310.5, 1.0, 0.0, 1, 0, 1.3, 0.0, 0]
		assert_gte(sim.spawn(PackedFloat64Array(spec)), 0)


## Runs the ladder on `sims` (all stepped alike); calls `each(snapshots)` after every tick.
func _run(sims: Array[CitySimBackend], each: Callable) -> void:
	var row: int = 0
	for t: int in TICKS:
		var r: PackedFloat64Array = PackedFloat64Array(PLAN[mini(row, PLAN.size() - 1)])
		if row < PLAN.size() and int(r[0]) == t:
			for sim: CitySimBackend in sims:
				sim.set_heat(int(r[1]), r[2], r[3])
			row += 1
		var at: PackedFloat64Array = PackedFloat64Array(PLAN[row - 1])
		for sim: CitySimBackend in sims:
			sim.set_body(_body(Vector2(at[4], at[5])))
			sim.step(SimClock.TICK_DT, CAM.x, CAM.y, at[4], at[5])
		if not each.call(t):
			return


func test_told_rounds_are_bit_exact_native_vs_reference() -> void:
	if not CitySimNative.available():
		pending("no native library in this build")
		return
	var ref: CitySimBackend = CitySimRef.new()
	var nat: CitySimBackend = CitySimNative.new()
	_setup(ref)
	_setup(nat)
	var diverged: Array[int] = []
	_run(
		[ref, nat],
		func(t: int) -> bool:
			var stops: int = ref.flow_stats()[SimConst.FS_BODY_STOPS]
			var same_stops: bool = stops == nat.flow_stats()[SimConst.FS_BODY_STOPS]
			if ref.snapshot() != nat.snapshot() or ref.get_counters() != nat.get_counters():
				diverged.append(t)
				return false
			if not same_stops:
				diverged.append(t)
				return false
			return true
	)
	assert_eq(diverged, [] as Array[int], "native == reference every tick")
	var stops: int = ref.flow_stats()[SimConst.FS_BODY_STOPS]
	gut.p("cop fire parity: %d ticks, %d rounds stopped at Rivet" % [TICKS, stops])
	assert_gt(stops, 0, "some round reached Rivet and stopped there")


func test_every_round_follows_a_full_tell() -> void:
	var ref: CitySimBackend = CitySimRef.new()
	_setup(ref)
	var aiming: Dictionary[int, int] = {}
	var shots: Array[int] = [0]
	var short: Array[String] = []
	var need: int = floori(TELL_S * SimClock.TICK_RATE) - 1
	_run(
		[ref],
		func(t: int) -> bool:
			var snap: PackedFloat64Array = ref.snapshot()
			for k: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
				if snap[k] >= SimConst.SNAP_PROJ_BASE:
					break
				if int(snap[k + 1]) != SimConst.K_COP:
					continue
				var slot: int = int(snap[k])
				if int(snap[k + 2]) == SimConst.M_AIM:
					aiming[slot] = aiming.get(slot, 0) + 1
					continue
				if is_equal_approx(snap[k + 10], 0.25):  # fired this tick
					shots[0] += 1
					if aiming.get(slot, 0) < need:
						short.append("cop %d at tick %d after %d" % [slot, t, aiming.get(slot, 0)])
				aiming[slot] = 0
			return true
	)
	assert_gt(shots[0], 0, "the cops fired")
	assert_eq(short, [] as Array[String], "every round came after %d aiming ticks" % need)


## n45 (--in-picture-n45, set_shown): with a picture of 24 by 24 m nobody begins to aim outside it,
## and both twins hold the same.
func test_nobody_aims_from_outside_the_picture() -> void:
	if not CitySimNative.available():
		pending("no native library in this build")
		return
	var before: Array[int] = _aims(false)
	assert_gt(before[1], 0, "the fault this mends")
	var now: Array[int] = _aims(true)
	assert_gt(now[0], 0, "they still fire")
	assert_eq(now[1], 0, "never from outside")
	assert_eq(now[2], 0, "native == reference every tick")


## Aims begun inside the picture and outside it, and the ticks the twins were apart.
func _aims(rule: bool) -> Array[int]:
	var sims: Array[CitySimBackend] = [CitySimRef.new(), CitySimNative.new()]
	for sim: CitySimBackend in sims:
		_setup(sim)
		if rule:
			sim.set_shown(-12.0, -12.0, 12.0, 12.0)
	var shown: Rect2 = Rect2(-12.2, -12.2, 24.4, 24.4)  # he has moved this tick
	var was: Dictionary[int, bool] = {}
	var out: Array[int] = [0, 0, 0]
	_run(
		sims,
		func(t: int) -> bool:
			var snap: PackedFloat64Array = sims[0].snapshot()
			out[2] += int(snap != sims[1].snapshot())
			var due: Array[Array] = PLAN.filter(func(r: Array) -> bool: return r[0] <= t)
			var at: PackedFloat64Array = PackedFloat64Array(due[-1])
			for k: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
				if snap[k] >= SimConst.SNAP_PROJ_BASE:
					break
				var slot: int = int(snap[k])
				var aim: bool = int(snap[k + 2]) == SimConst.M_AIM
				if aim and not was.get(slot, false):
					var off: Vector2 = Vector2(snap[k + 4], snap[k + 5]) - Vector2(at[4], at[5])
					out[0 if shown.has_point(off) else 1] += 1
				was[slot] = aim
			return true
	)
	gut.p("aims begun inside, outside, ticks apart with rule %s: %s" % [rule, out])
	return out
