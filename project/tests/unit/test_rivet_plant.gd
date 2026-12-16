extends GutTest


func test_diagonal_walk_reserves_the_whole_held_stride_for_either_boot() -> void:
	for art: String in ["p55", "p70"]:
		for row: int in [1, 5]:
			var facing: Vector2 = Vector2(1 if row == 1 else -1, 1).normalized()
			for stride: float in [7.0, 11.0, 15.0]:
				for i: int in 8:
					_check_walk(Vector2i(i, row), facing * stride, art)


func test_diagonal_rear_heel_switch_and_mismatched_facing() -> void:
	var cell: Vector2i = Vector2i(4, 1)
	var step: Vector2 = Vector2(8, 8)
	var rear: Vector3 = RivetPlant.contact(cell, false, 0.5, step, "p70")
	assert_eq(rear.z, -36.5)
	assert_gt(rear.x, 23.0)
	var strafe: Vector3 = RivetPlant.contact(cell, false, 0.5, -step, "p70")
	assert_eq(Vector2(strafe.x, strafe.y), -step * 0.5)
	var leap: Vector3 = RivetPlant.contact(cell, false, 0.5, step * 9.0, "p70")
	assert_almost_eq(Vector2(leap.x, leap.y).length(), RivetPlant.TURN_REACH, 0.001)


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


func test_full_stride_corners_keep_their_winding_through_push_and_brake() -> void:
	var card: Sprite2D = Sprite2D.new()
	add_child_autofree(card)
	card.texture = GradientTexture2D.new()
	card.hframes = 8
	card.vframes = 8
	var sheet: RivetSoleSheet = RivetSoleSheet.new()
	for run: bool in [true, false]:
		for art: String in ["p55", "p70"]:
			var min_area: float = INF
			for row: int in [1, 2, 5, 6]:
				for column: int in 8:
					card.frame_coords = Vector2i(column, row)
					min_area = minf(min_area, _sweep(card, sheet, art, run))
			assert_gt(min_area, 0.0, "%s run=%s" % [art, run])


## Use actual cell dimensions and the support from both ends of a held cell.
func _sweep(card: Sprite2D, sheet: RivetSoleSheet, art: String, run: bool) -> float:
	var size: Vector2 = Vector2(209, 199) if run else Vector2(149, 185)
	if art == "p70":
		size = Vector2(194, 197) if run else Vector2(158, 191)
	var rect: Rect2 = Rect2(-size * 0.5, size)
	var cell: Vector2i = card.frame_coords
	var facing: Vector2 = Vector2(-1 if cell.y > 4 else 1, 1 if cell.y % 4 == 1 else 0)
	var smallest: float = INF
	for angle: float in [0.0, -0.5, 0.5, PI]:
		var step: Vector2 = facing.normalized().rotated(angle) * (37.0 if run else 15.0)
		for edge: float in [0.0, 0.999]:
			var ink: Vector3 = RivetPlant.contact(cell, run, (cell.x + edge) / 8.0, step, art)
			var shift: Vector2 = Vector2(ink.x, ink.y)
			sheet.pose(card, shift, ink.z, run)
			sheet._layout(rect, shift)
			smallest = minf(smallest, _min_area(sheet._corners, sheet._quads))
	# The retained ankle can lie in any direction when a turn begins.
	var radius: float = RivetPlant.RUN_REACH if run else RivetPlant.WALK_REACH
	if not run and cell.y % 4 == 1:
		radius = RivetPlant.TURN_REACH
	for i: int in 24:
		var delta: Vector2 = Vector2.RIGHT.rotated(i * TAU / 24.0) * radius
		sheet._layout(rect, delta)
		smallest = minf(smallest, _min_area(sheet._corners, sheet._quads))
	sheet.release(card)
	return smallest


func _min_area(corners: PackedVector2Array, indices: PackedInt32Array) -> float:
	var smallest: float = INF
	for i: int in range(0, indices.size(), 3):
		var a: Vector2 = corners[indices[i]]
		var b: Vector2 = corners[indices[i + 1]]
		var c: Vector2 = corners[indices[i + 2]]
		smallest = minf(smallest, (b - a).cross(c - a))
	return smallest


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


func _check_walk(cell: Vector2i, step: Vector2, art: String) -> void:
	var ph: float = cell.x / 8.0
	var a: Vector3 = RivetPlant.contact(cell, false, ph, step, art)
	var b: Vector3 = RivetPlant.contact(cell, false, ph + 0.09375, step, art)
	assert_almost_eq(Vector2(a.x - b.x, a.y - b.y), step * 0.75, Vector2.ONE * 0.001)
	assert_lte(Vector2(a.x, a.y).length(), RivetPlant.TURN_REACH + 0.001)


func test_swinging_the_velocity_across_a_held_cell_keeps_the_contact() -> void:
	var plant: RivetPlant = RivetPlant.new()
	var card: Sprite2D = Sprite2D.new()
	add_child_autofree(card)
	card.texture = GradientTexture2D.new()
	card.hframes = 8
	card.vframes = 8
	card.frame_coords = Vector2i(0, 2)
	var dt: float = SimClock.TICK_DT
	var start: Vector2 = plant._follow(card, Vector2(6, 2), 20.0, 0.0, 15.0)
	assert_eq(start, Vector2(6, 2))
	card.global_position = Vector2(4, -2)
	var held: Vector2 = plant._follow(card, Vector2.ZERO, 20.0, dt, 15.0)
	assert_eq(held, Vector2(2, 4))
	assert_eq(plant._follow(card, Vector2.LEFT, 20.0, dt, 15.0), held)
	card.frame_coords = Vector2i(1, 2)
	var changed: Vector2 = plant._follow(card, Vector2.ZERO, 20.0, dt * 2, 2.0)
	assert_eq(changed, Vector2(15, 4))
	card.frame_coords = Vector2i(4, 2)
	assert_eq(plant._follow(card, Vector2.RIGHT, 20.0, dt * 3, 2.0), Vector2.RIGHT)
	assert_eq(plant._follow(card, Vector2.LEFT, 20.0, dt * 8, 2.0), Vector2.LEFT)
	card.global_position = Vector2(300, 50)
	assert_eq(plant._follow(card, Vector2.ONE, 20.0, dt * 9, 2.0), Vector2.ONE)


func test_heel_starts_long_and_tucks_up_as_the_front_leg_takes_weight() -> void:
	var sheet: RivetSoleSheet = RivetSoleSheet.new()
	for side: int in [1, -1]:
		sheet._cell = Vector2i(0, 2 if side == 1 else 6)
		assert_eq(sheet._tuck(20.0 * side), Vector2.ZERO)
		var end: Vector2 = sheet._tuck(-17.0 * side)
		assert_gt(end.x * side, 8.0)
		assert_lt(end.y, -3.0)
		assert_gt(end.length(), sheet._tuck(0.0).length())
