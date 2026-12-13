extends GutTest
## n39 --squad-tactics, round 2: the squad scatters from the line of a car Rivet drives (SquadCar).


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _pit() -> EnemyPit:
	var pit: EnemyPit = EnemyPit.new(EnemyRoster.shipped(EnemyRoster.TABLE, true), null)
	pit.bounds = Rect2(-40, -30, 80, 60)
	pit.rivet_pos = Vector2.ZERO
	pit.rivet_vel = Vector2(10, 0)
	return pit


func _car(seated: bool) -> SquadCar:
	var car: SquadCar = SquadCar.new()
	car.seated = seated
	return car


func test_on_foot_nobody_scatters() -> void:
	var pit: EnemyPit = _pit()
	var e: EnemyAgent = pit.spawn(&"patrol_cop", Vector2(6, 0.3))
	assert_eq(_car(false).scatter(e, pit), Vector2.INF)


func test_a_member_in_the_car_s_lane_runs_out_of_it_by_the_nearer_side() -> void:
	var pit: EnemyPit = _pit()
	var car: SquadCar = _car(true)
	var left: EnemyAgent = pit.spawn(&"patrol_cop", Vector2(6, -0.4))
	var right: EnemyAgent = pit.spawn(&"riot_cop", Vector2(8, 0.4))
	var v: Vector2 = car.scatter(left, pit)
	assert_lt(v.y, 0.0, "the side it stands on")
	assert_almost_eq(v.x, 0.0, 0.001, "straight out of the lane")
	assert_gt(v.length(), left.arch.speed_mps, "at a run")
	assert_gt(car.scatter(right, pit).y, 0.0, "a baton gets out of the way too")
	assert_eq(car.scatter_ticks, 2)


func test_beside_behind_or_far_ahead_of_the_car_nobody_moves() -> void:
	var pit: EnemyPit = _pit()
	var car: SquadCar = _car(true)
	assert_eq(car.scatter(pit.spawn(&"patrol_cop", Vector2(6, 4)), pit), Vector2.INF, "beside")
	assert_eq(car.scatter(pit.spawn(&"patrol_cop", Vector2(-3, 0)), pit), Vector2.INF, "behind")
	assert_eq(car.scatter(pit.spawn(&"patrol_cop", Vector2(30, 0)), pit), Vector2.INF, "far ahead")


func test_a_parked_car_and_a_mounted_gun_change_nothing() -> void:
	var pit: EnemyPit = _pit()
	var car: SquadCar = _car(true)
	var turret: EnemyAgent = pit.spawn(&"sentry_turret", Vector2(6, 0))
	assert_eq(car.scatter(turret, pit), Vector2.INF, "a turret cannot step")
	pit.rivet_vel = Vector2(0.5, 0)
	assert_eq(car.scatter(pit.spawn(&"patrol_cop", Vector2(4, 0)), pit), Vector2.INF, "he idles")
