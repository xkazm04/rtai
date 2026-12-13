extends GutTest
## n39 --squad-tactics: lines of fire (SquadLanes).


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _pit() -> EnemyPit:
	var pit: EnemyPit = EnemyPit.new(EnemyRoster.shipped(EnemyRoster.TABLE, true), null)
	pit.bounds = Rect2(-30, -30, 60, 60)
	pit.rivet_pos = Vector2.ZERO
	return pit


func test_a_mate_on_the_line_blocks_the_round_and_the_shooter_steps_away() -> void:
	var pit: EnemyPit = _pit()
	var shooter: EnemyAgent = pit.spawn(&"patrol_cop", Vector2(8, 0))
	var mate: EnemyAgent = pit.spawn(&"riot_cop", Vector2(3, 0.2))
	var tactics: SquadTactics = SquadTactics.new()
	assert_eq(SquadLanes.blocker(shooter, pit), mate)
	assert_false(tactics.may_fire(shooter, pit))
	var step: Vector2 = SquadLanes.sidestep(shooter, pit)
	assert_lt(step.y, 0.0, "the mate stands at +y: step to -y")
	assert_almost_eq(step.length(), shooter.arch.strafe_mps, 0.001)


func test_a_mate_beside_or_behind_rivet_blocks_nothing() -> void:
	var pit: EnemyPit = _pit()
	var shooter: EnemyAgent = pit.spawn(&"patrol_cop", Vector2(8, 0))
	var beside: EnemyAgent = pit.spawn(&"riot_cop", Vector2(3, 1.5))
	var behind: EnemyAgent = pit.spawn(&"riot_cop", Vector2(-3, 0))
	assert_not_null(beside)
	assert_not_null(behind)
	assert_null(SquadLanes.blocker(shooter, pit))
	assert_true(SquadTactics.new().may_fire(shooter, pit))
	assert_eq(SquadLanes.sidestep(shooter, pit), Vector2.ZERO)


func test_a_dead_mate_blocks_nothing() -> void:
	var pit: EnemyPit = _pit()
	var shooter: EnemyAgent = pit.spawn(&"patrol_cop", Vector2(8, 0))
	var mate: EnemyAgent = pit.spawn(&"riot_cop", Vector2(3, 0))
	mate.enter(EnemyAgent.State.DEAD)
	assert_null(SquadLanes.blocker(shooter, pit))


func test_the_shield_robot_screens_the_guns_and_blocks_no_line() -> void:
	var pit: EnemyPit = _pit()
	var shooter: EnemyAgent = pit.spawn(&"patrol_cop", Vector2(8, 0))
	var screen: EnemyAgent = pit.spawn(&"shield_robot", Vector2(5, 0))
	assert_not_null(screen)
	assert_null(SquadLanes.blocker(shooter, pit))
	assert_true(SquadTactics.new().may_fire(shooter, pit))
