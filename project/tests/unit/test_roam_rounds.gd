extends GutTest
## Night n40 roam: a street cop's round (a city sim projectile) that reaches Rivet on foot, still
## flying at him, becomes an arena enemy pistol round at the same spot and speed (once per round),
## at the squad's own pistol damage; a round flying away, a round seen for the first time and a
## round outside REACH_M are not handed over.

const AT: Vector2 = Vector2(100.0, 100.0)


## A snapshot of one actor (a cop far off) and the rounds `rounds` (id, x, y each).
func _snap(rounds: Array[Vector3]) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	@warning_ignore("return_value_discarded")
	out.resize(SimConst.SNAP_STRIDE)
	out[0] = 4
	out[1] = SimConst.K_COP
	out[4] = 20.0
	out[5] = 20.0
	for r: Vector3 in rounds:
		out.append_array([SimConst.SNAP_PROJ_BASE + r.x, r.y, r.z])
	return out


func test_a_round_reaching_him_becomes_an_arena_round_once() -> void:
	var rr: RoamRounds = RoamRounds.new()
	rr.damage = 1.2
	assert_eq(rr.take(_snap([Vector3(1, 97.0, 100.0)]), AT).size(), 0, "first sight: no speed yet")
	var got: Array[Shot] = rr.take(_snap([Vector3(1, 98.0, 100.0)]), AT)
	assert_eq(got.size(), 1)
	var s: Shot = got[0]
	assert_false(s.from_rivet)
	assert_eq(s.weapon, &"pistol")
	assert_almost_eq(s.damage, 1.2, 0.0001)
	assert_almost_eq(s.vel.x, 1.0 / SimClock.TICK_DT, 0.01, "the sim round's own speed")
	assert_eq(s.pos, Vector2(98.0, 100.0))
	assert_ne(s.shooter_id, 0, "never Rivet's id")
	assert_eq(rr.take(_snap([Vector3(1, 99.0, 100.0)]), AT).size(), 0, "the same round once")
	assert_eq(rr.handed, 1)


func test_a_round_flying_away_or_far_off_is_left_to_the_sim() -> void:
	var rr: RoamRounds = RoamRounds.new()
	@warning_ignore("return_value_discarded")
	rr.take(_snap([Vector3(1, 99.0, 100.0), Vector3(2, 90.0, 100.0)]), AT)
	var got: Array[Shot] = rr.take(_snap([Vector3(1, 98.0, 100.0), Vector3(2, 91.0, 100.0)]), AT)
	assert_eq(got.size(), 0, "1 flies away from him, 2 is still 9 m out")


func test_the_damage_is_the_squads_own_pistol() -> void:
	var rr: RoamRounds = RoamRounds.new()
	rr.setup(null, null)
	var want: float = EnemyRoster.shipped(EnemyRoster.TABLE, true).own_damage[&"pistol"]
	assert_almost_eq(rr.damage, want, 0.0001)


func test_a_sim_car_is_solid_to_a_body_on_foot() -> void:
	var car: Vector4 = Vector4(10.0, 10.0, 1.0, 0.0)  # at (10, 10), nose east
	var out: Vector2 = RoamCars.push_out([car] as Array[Vector4], Vector2(10.5, 10.2), 0.45)
	var half: Vector2 = VehicleBody.PARKED_HALF
	assert_gte(absf(out.y - 10.0), half.y + 0.45 - 0.001, "pushed out past the car's side")
	var clear: Vector2 = Vector2(10.0, 10.0 + half.y + 2.0)
	assert_eq(
		RoamCars.push_out([car] as Array[Vector4], clear, 0.45), clear, "beside it: untouched"
	)


## n43 hunt: who has no body in the sim is not carried by a driving car either.
func test_an_officer_steps_out_of_a_driving_cars_way() -> void:
	var rec: PackedFloat64Array = PackedFloat64Array()
	@warning_ignore("return_value_discarded")
	rec.resize(SimConst.SNAP_STRIDE)
	rec[1] = SimConst.K_CAR
	rec[6] = 1.0
	rec[8] = 17.0
	var drives: Vector2 = Vector2(RoamCars.REST_MPS, INF)
	var cars: Array[Vector4] = RoamCars.near(rec, Vector2.ZERO, 30.0, drives)
	assert_eq(cars.size(), 1)
	assert_eq(RoamCars.near(rec, Vector2.ZERO, 30.0, Vector2(0.0, RoamCars.REST_MPS)).size(), 0)
	var man: Vector2 = Vector2(3.0, 0.4)
	var out: Vector2 = RoamCars.aside(cars, man, 0.45)
	assert_almost_eq(out.x, man.x, 0.001, "not one step along the road")
	assert_almost_eq(out.y, VehicleBody.PARKED_HALF.y + 0.45, 0.001, "out by its side")
	assert_eq(RoamCars.aside(cars, out, 0.45), out, "and stands there")


func test_the_stage_takes_only_cars_near_him() -> void:
	var snap: PackedFloat64Array = PackedFloat64Array()
	for row: Array in [
		[1, SimConst.K_PCAR, 5.0, 0.0],
		[2, SimConst.K_CAR, 100.0, 0.0],
		[3, SimConst.K_COP, 1.0, 1.0]
	]:
		var rec: PackedFloat64Array = PackedFloat64Array()
		@warning_ignore("return_value_discarded")
		rec.resize(SimConst.SNAP_STRIDE)
		rec[0] = row[0]
		rec[1] = row[1]
		rec[4] = row[2]
		rec[5] = row[3]
		rec[6] = 1.0
		snap.append_array(rec)
	assert_eq(
		RoamCars.near(snap, Vector2.ZERO).size(),
		1,
		"the police car at 5 m; not the far car or the cop"
	)
