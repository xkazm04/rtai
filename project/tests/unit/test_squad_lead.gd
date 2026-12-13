extends GutTest
## n39 --squad-tactics, round 4: a turret's sweep skips the round a mate will walk into on its
## way, not only the one a mate stands in on the fire tick (SquadLanes.on_ray with a speed).


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _pit() -> EnemyPit:
	var pit: EnemyPit = EnemyPit.new(EnemyRoster.shipped(EnemyRoster.TABLE, true), null)
	pit.bounds = Rect2(-30, -30, 60, 60)
	pit.rivet_pos = Vector2.ZERO
	return pit


func test_a_sweep_skips_the_round_a_mate_walks_into() -> void:
	var pit: EnemyPit = _pit()
	var turret: EnemyAgent = pit.spawn(&"sentry_turret", Vector2(10, 0))
	var cop: EnemyAgent = pit.spawn(&"patrol_cop", Vector2(4, 2.0))
	var speed: float = turret.arch.weapon.speed_mps
	assert_false(SquadLanes.on_ray(turret, pit, Vector2.LEFT, 18.0, speed))
	cop.vel = Vector2(0, -2.0 * speed / 6.0)
	assert_true(SquadLanes.on_ray(turret, pit, Vector2.LEFT, 18.0, speed), "into the barrel's line")
	assert_false(SquadLanes.on_ray(turret, pit, Vector2.LEFT, 18.0), "without a speed: as before")
