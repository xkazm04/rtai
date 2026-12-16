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


func test_run_contacts_share_a_ground_point_across_held_cells_in_either_direction() -> void:
	var grid: RivetGridStride = RivetGridStride.shared()
	for art: String in ["p55", "p70"]:
		for row: int in [1, 2, 5, 6]:
			_support(art, row, true, grid.bare_run[art][row])
			if row == 2 or row == 6:
				_support(art, row, false, grid.bare_walk[art][row])


func test_anchors_and_limits_survive_the_second_step_and_the_unmeasured_facings() -> void:
	var right: Vector3 = RivetPlant.contact(Vector2i(0, 2), true, 0.0, Vector2(90, 0), "p70")
	assert_eq(right.z, 34.5)
	assert_almost_eq(Vector2(right.x, right.y).length(), RivetPlant.RUN_REACH, 0.001)
	var left: Vector3 = RivetPlant.contact(Vector2i(6, 6), true, 0.8, Vector2(-30, 0), "p55")
	assert_eq(left.z, -47.0)
	for cell: Vector2i in [Vector2i(3, 1), Vector2i(7, 6), Vector2i(0, 3), Vector2i(2, 7)]:
		var step: Vector3 = RivetPlant.contact(cell, true, cell.x / 8.0, Vector2(40, 0), "p70")
		assert_eq(step, Vector3.ZERO)


func test_repeated_poses_leave_one_draw_observer_and_preserve_the_guard_alpha() -> void:
	var card: Sprite2D = Sprite2D.new()
	add_child_autofree(card)
	card.texture = GradientTexture2D.new()
	card.hframes = 8
	card.vframes = 8
	card.frame_coords = Vector2i(2, 2)
	card.self_modulate.a = 0.0
	var before: int = card.draw.get_connections().size()
	var ink: RivetSoleSheet = RivetSoleSheet.new()
	for i: int in 8:
		ink.pose(card, Vector2(i, 0), -66.0, true)
		ink.release(card)
	assert_eq(card.draw.get_connections().size(), before + 1)
	assert_eq(card.self_modulate.a, 0.0)
	assert_eq(card.offset, Vector2.ZERO)
	assert_eq(card.frame_coords, Vector2i(2, 2))


## Check each boot separately. The fourth run drawing is airborne.
func _support(art: String, row: int, running: bool, cycles: Vector2) -> void:
	var x: float = -1.0 if row > 4 else 1.0
	var facing: Vector2 = Vector2(x, 1.0 if row % 4 == 1 else 0.0).normalized()
	var count: int = 3 if running else 4
	for foot: int in 2:
		var step: Vector2 = facing * cycles[foot] * RivetWalk.RES / 8.0
		var goal: Vector2 = Vector2.INF
		for i: int in count:
			var cell: Vector2i = Vector2i(foot * 4 + i, row)
			for fraction: float in [0.25, 0.75]:
				var ph: float = (cell.x + fraction) / 8.0
				var ink: Vector3 = RivetPlant.contact(cell, running, ph, step, art)
				var sole: Vector2 = Vector2(x * ink.z + ink.x, ink.y)
				var planted: Vector2 = sole + step * (i + fraction)
				if goal == Vector2.INF:
					goal = planted
				assert_almost_eq(planted, goal, Vector2.ONE * 0.001)
