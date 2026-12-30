extends GutTest
## n45 (--block-men-n45): the officers of a roadblock set against Rivet's car wait in its cruisers,
## get out before he is there, aim, fire, and leap out of his way (BlockMen). Map:
## CityRoadMap.paint_cross (a road on y 320..327 crossing one on x 288..295); the block stands
## across the first at x 302, and Rivet comes from the west.

const AT: Vector2 = Vector2(302.0, 324.0)
const TUNE: PackedFloat64Array = [
	0.0, 3.0, 4.0, 6.0, 10.0, 3.0, 1.4, 2.0, 12.0, 4.0, 4.0, 6.0, 8.0, 0.0, 0.0, 0.0
]
const AIM: Vector2 = Vector2(0.45, 0.15)

var _sim: CitySimRef
var _men: BlockMen
var _rivet: Vector2


func before_each() -> void:
	LaunchArgs.parse([])
	_sim = CitySimRef.new()
	CityRoadMap.paint_cross(_sim)
	_sim.set_police(TUNE)
	_sim.set_heat(3, 262.0, 324.0)
	_men = BlockMen.new(TUNE, AIM)
	_rivet = Vector2(262.0, 324.0)


func after_each() -> void:
	LaunchArgs.parse()


func test_off_unless_the_switch_or_the_night_names_it() -> void:
	assert_false(BlockMen.on())
	LaunchArgs.parse(["--n45=on"])
	assert_true(BlockMen.on())
	LaunchArgs.parse(["--n45=on", "--block-men-n45=off"])
	assert_false(BlockMen.on())


func test_a_block_against_his_car_posts_nobody_and_one_against_a_man_does() -> void:
	var cordon: CityCordon = CityCordon.new()
	cordon.men = _men
	cordon.seated = true
	assert_eq(_cruisers().size(), 2)
	assert_eq(cordon.stood(_sim, AT, 0), 0, "he drives: they wait in their cars")
	assert_eq(_officers().size(), 0)
	cordon.seated = false
	assert_eq(cordon.stood(_sim, AT, 0), 2, "he walks: one on each pavement, as before")
	assert_eq(cordon.blocks, 2)


func test_they_get_out_behind_the_cruisers_aim_and_then_fire() -> void:
	assert_eq(_cruisers().size(), 2)
	_men.wait_in(_sim, AT)
	var aimed: int = -1
	var fired: int = -1
	for t: int in 150:
		_drive(15.0 if _rivet.x < 292.0 else 0.0)
		for r: PackedFloat64Array in _officers():
			if int(r[2]) == SimConst.M_OUT:
				assert_gt(r[4], AT.x, "on the side away from him")
			aimed = t if aimed < 0 and int(r[2]) == SimConst.M_AIM else aimed
			fired = t if fired < 0 and r[10] > 0.0 else fired
	assert_eq(_men.out, 2, "one from each cruiser")
	assert_gt(aimed, 0, "the pistol comes up")
	assert_gte(fired - aimed, 26, "the round leaves 0.45 s later")


func test_nobody_gets_out_while_he_is_far_or_when_the_cruiser_has_gone() -> void:
	var cars: Array[int] = _cruisers()
	_men.wait_in(_sim, AT)
	for t: int in 60:
		_drive(0.0)
	assert_eq(_men.out, 0, "40 m off and standing")
	_sim.kill(cars[0])
	_rivet.x = 292.0
	_drive(0.0)
	_drive(0.0)
	assert_eq(_men.out, 1, "the cruiser that is left")


func test_an_officer_in_the_cars_way_leaps_aside_and_one_beside_it_stays() -> void:
	var snap: PackedFloat64Array = _sim.snapshot()
	var car: Vector2 = Vector2(270.0, 324.0)
	var vel: Vector2 = Vector2(15.0, 0.0)
	var to: Vector2 = BlockSteps.way_out(
		_sim, snap, [Vector2(280.0, 324.6), car, vel, Vector2.ZERO]
	)
	assert_almost_eq(to.y, 326.0, 0.01, "to his nearer side, clear of the car")
	assert_almost_eq(to.x, 280.0, 0.01, "straight across its way")
	for safe: Vector2 in [Vector2(280.0, 326.5), Vector2(262.0, 324.0), Vector2(300.0, 324.0)]:
		assert_eq(
			BlockSteps.way_out(_sim, snap, [safe, car, vel, Vector2.ZERO]), Vector2.INF, str(safe)
		)
	var slow: Array[Vector2] = [Vector2(275.0, 324.0), car, vel * 0.1, Vector2.ZERO]
	assert_eq(BlockSteps.way_out(_sim, snap, slow), Vector2.INF, "it creeps")
	var on: Array[Vector2] = [Vector2(280.0, 324.6), car, vel, Vector2(0.0, -1.0)]
	assert_almost_eq(BlockSteps.way_out(_sim, snap, on).y, 322.0, 0.01, "he ends the leap he began")


func test_they_run_after_him_once_he_is_past() -> void:
	assert_eq(_cruisers().size(), 2)
	_men.wait_in(_sim, AT)
	_rivet = Vector2(292.0, 329.5)
	_drive(12.0)
	assert_eq(_men.out, 2)
	for t: int in 150:
		_men.step(_sim, 3, _rivet)
		_sim.step(SimClock.TICK_DT, AT.x, AT.y, _rivet.x, _rivet.y)
		_rivet.x += 12.0 * SimClock.TICK_DT  # the city's last sight of him stays at the block
	for r: PackedFloat64Array in _officers():
		assert_gt(r[4], AT.x + BlockMen.PLACE_M + 1.0, "on down the road behind him")


func test_the_aim_is_the_blocks_alone_and_ends_with_the_chase() -> void:
	assert_eq(_cruisers().size(), 2)
	_men.wait_in(_sim, AT)
	_rivet.x = 290.0
	_drive(0.0)
	assert_eq(_men.men().size(), 2)
	assert_eq(_sim._police.tune[SimConst.PT_TELL_S], AIM.x)
	_men.step(_sim, 0, _rivet)
	assert_eq(_men.men().size(), 0)
	assert_eq(_sim._police.tune[SimConst.PT_TELL_S], 0.0, "the city's rule as it was")


## The block's two cruisers, nose across the road.
func _cruisers() -> Array[int]:
	var out: Array[int] = []
	var fl: int = SimConst.F_PROMOTED | SimConst.F_PARKED
	for y: float in [321.5, 326.5]:
		var spec: Array = [SimConst.K_PCAR, AT.x, y, 0.0, 1.0, 8, fl, 17.0, AT.x, 1]
		out.append(_sim.spawn(PackedFloat64Array(spec)))
	return out


## One tick with Rivet going east at `mps`.
func _drive(mps: float) -> void:
	_rivet.x += mps * SimClock.TICK_DT
	_sim.set_heat(3, _rivet.x, _rivet.y)
	_men.step(_sim, 3, _rivet)
	_sim.step(SimClock.TICK_DT, AT.x, AT.y, _rivet.x, _rivet.y)


func _officers() -> Array[PackedFloat64Array]:
	var out: Array[PackedFloat64Array] = []
	var snap: PackedFloat64Array = _sim.snapshot()
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		if int(snap[r + 1]) == SimConst.K_COP:
			out.append(snap.slice(r, r + SimConst.SNAP_STRIDE))
	return out
