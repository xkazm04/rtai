extends GutTest


func test_diagonal_boot_stays_down_through_a_held_cell() -> void:
	for dir: Vector2 in [Vector2(1, 1).normalized(), Vector2(-1, 1).normalized()]:
		var start: Vector2 = RivetPlant.offset(0.0, false, 64.0, dir)
		var end: Vector2 = RivetPlant.offset(0.09375, false, 64.0, dir)
		assert_almost_eq(end + dir * 6.0, start, Vector2.ONE * 0.001)


func test_flight_and_bounds() -> void:
	for phase: float in [0.39, 0.9]:
		assert_eq(RivetPlant.offset(phase, true, 280.0, Vector2.RIGHT), Vector2.ZERO)
	assert_eq(RivetPlant.offset(0.5, true, 280.0, Vector2.LEFT).length(), RivetPlant.LIMIT_PX)
	assert_eq(RivetPlant.offset(0.0625, false, 64.0, Vector2.RIGHT), Vector2.ZERO)


func test_braking_leans_once_and_clears_after_a_gap() -> void:
	var plant: RivetPlant = RivetPlant.new()
	var dt: float = SimClock.TICK_DT
	assert_eq(plant.lean(0.0, 300.0), 0.0)
	var turn: float = plant.lean(dt, -300.0)
	assert_gt(turn, 0.0)
	assert_eq(plant.lean(dt, -300.0), turn)
	assert_lt(plant.lean(dt * 6.0, -300.0), turn)
	assert_eq(plant.lean(dt * 20.0, 0.0), 0.0)
	assert_eq(plant.lean(0.0, -250.0), 0.0)
