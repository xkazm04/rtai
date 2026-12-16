extends GutTest
## Match the orthographic film to the original ground and roof, independent of the shared view.


func test_roof_and_mount_follow_the_same_lean_at_both_pitches() -> void:
	for id: String in ["tilt", "tilt70"]:
		var view: ViewMode = ViewMode.of(id)
		for heading: float in [0.0, 0.6, -PI * 0.5, 2.8]:
			for shift: Vector2 in [Vector2.ZERO, Vector2(-36, 4), Vector2(17, 26)]:
				var basis: Transform3D = ThroneStage.carriage(heading, shift)
				var mount: float = KingCarWalls.ART_MOUNT_K * KingBodyView.CAR_LEN_M
				for x: float in [KingRigs.THRONE_M, mount]:
					var anchor: Vector3 = basis * Vector3(x, KingCarStack.ROOF_M, 0)
					var screen: Vector2 = _film(anchor, view)
					var wall: Vector2 = Vector2.from_angle(heading) * x * Ink.PX_PER_M
					wall += view.lift_px(KingCarStack.ROOF_M) + shift
					assert_lt(screen.distance_to(wall), 0.001, id)


func _film(point: Vector3, view: ViewMode) -> Vector2:
	var eye: Vector3 = ThroneStage.camera_pose(view).inverse() * point
	return Vector2(eye.x, -eye.y) * ThroneStage.film_size(view) / ThroneStage.SPAN_M


func test_wheels_stay_on_the_four_tyre_marks_as_the_car_turns() -> void:
	for heading: float in [0.0, 0.7, -PI * 0.5, PI]:
		for i: int in 4:
			var wheel: Transform3D = ThroneStage.axle(i, heading, 2.1)
			var mark: Vector2 = KingCarSway.wheel(Vector2.ZERO, Vector2.from_angle(heading), i)
			var foot: Vector3 = (
				wheel.origin - Vector3.UP * KingCarStack.TYRE_M.x * ThroneStage.ELEVATION
			)
			assert_almost_eq(foot, Vector3(mark.x, 0, mark.y), Vector3.ONE * 0.001)
			assert_almost_eq(wheel.basis.determinant(), ThroneStage.ELEVATION.y, 0.001)


func test_full_height_geometry_includes_both_boards_and_real_tyres() -> void:
	var coach: ArrayMesh = ThroneModel.coach()
	var wheel: ArrayMesh = ThroneModel.wheel()
	var box: AABB = coach.get_aabb()
	assert_almost_eq(box.end.y, KingCarStack.ROOF_M, 0.001)
	assert_gt(ThroneModel.chassis().get_aabb().size.x, KingBodyView.CAR_LEN_M, "proud bumpers")
	var steps: AABB = ThroneModel.boards().mesh().get_aabb()
	assert_gt(steps.end.z, absf(KingRigs.RIDERS[2].y))
	assert_lt(steps.position.z, -absf(KingRigs.RIDERS[3].y))
	assert_gt(steps.position.y, 0.0)
	assert_lt(steps.end.y, KingCarStack.TYRE_M.x * 0.5)
	assert_almost_eq(wheel.get_aabb().size.y, KingCarStack.TYRE_M.x * 2.0, 0.001)
	assert_eq(coach.get_surface_count(), 1)
	assert_eq(wheel.get_surface_count(), 1)


func test_regular_king_has_no_shell_override() -> void:
	var king: KingBodyView = KingBodyView.new()
	assert_false(king.car_shell.is_valid())
	king.free()


func test_mesh_reuses_the_four_painted_panels() -> void:
	var material: ShaderMaterial = ThroneModel.finish()
	assert_not_null(material.shader)
	for id: String in ["roof", "front", "rear", "side"]:
		var cut: Texture2D = load(KingCarWalls.DIR % [55, "car_" + id]) as Texture2D
		assert_not_null(cut)
		assert_true(is_same(material.get_shader_parameter(id), cut), id)


func test_both_riders_stand_over_a_real_step_in_every_quarter_turn() -> void:
	var mesh: ArrayMesh = ThroneModel.boards().mesh()
	for id: String in ["tilt", "tilt70"]:
		var view: ViewMode = ViewMode.of(id)
		for index: int in 8:
			var heading: float = index * TAU / 8.0
			var nose: Vector2 = Vector2.from_angle(heading)
			var frame: Basis = ThroneStage.suspension(heading, Vector2.ZERO)
			for i: int in [2, 3]:
				var seat: Vector2 = KingRigs.RIDERS[i]
				var root: Vector2 = nose * seat.x + nose.orthogonal() * seat.y
				for dx: float in [-0.24, 0.24]:
					var sole: Vector2 = root + nose * dx
					assert_true(_on_step(mesh, frame, view, sole * Ink.PX_PER_M), id)


func _on_step(mesh: ArrayMesh, frame: Basis, view: ViewMode, sole: Vector2) -> bool:
	var points: PackedVector3Array = mesh.get_faces()
	for i: int in range(0, points.size(), 3):
		if points[i].y < 0.15 or points[i].y != points[i + 1].y or points[i].y != points[i + 2].y:
			continue
		var a: Vector2 = _film(frame * points[i], view)
		var b: Vector2 = _film(frame * points[i + 1], view)
		var c: Vector2 = _film(frame * points[i + 2], view)
		if Geometry2D.point_is_inside_triangle(sole, a, b, c):
			return true
	return false


func test_slide_follows_only_the_visible_rider_on_its_side() -> void:
	var origin: Vector2 = Vector2(719, -248)
	for a: float in [0.0, 0.7, -1.5, 2.8]:
		var marks: Array[Vector3] = []
		for place: Vector2 in [Vector2(-2.8, -2.5), Vector2(0.7, 1.6), Vector2(0.7, -2.05)]:
			var point: Vector2 = origin + place.rotated(a) * Ink.PX_PER_M
			marks.append(Vector3(point.x, point.y, 0.0))
		var slide: Vector2 = ThroneStage.reach(origin, a, marks)
		assert_almost_eq(slide, Vector2(0.0, 0.435), Vector2.ONE * 0.001)
		marks.remove_at(2)
		assert_eq(ThroneStage.reach(origin, a, marks), Vector2.ZERO)


func test_extended_step_keeps_a_footprint_under_the_outside_boot() -> void:
	var mesh: ArrayMesh = ThroneModel.slide()
	var box: AABB = mesh.get_aabb()
	assert_lte(box.end.y, 0.16)
	assert_gt(box.position.y, 0.0)
	assert_lt(box.position.z + KingRiderTells.LEAN_OUT_M, 1.93, "still on the runner")
	assert_gt(box.end.z + 0.41, 2.19, "door-side reach during the swat")
	var mark: Vector3 = Vector3(0.7, 2.5, 0) * Ink.PX_PER_M
	var slide: Vector2 = ThroneStage.reach(Vector2.ZERO, 0.0, [mark])
	assert_gt(box.end.z + slide.x, 2.81, "outside toe in the full spin")


func test_inboard_bracket_under_the_leading_heel_in_a_swat() -> void:
	var mesh: ArrayMesh = ThroneModel.boards().mesh()
	var frame: Basis = ThroneStage.suspension(0.0, Vector2.ZERO)
	var view: ViewMode = ViewMode.of("tilt")
	for side: float in [-1.0, 1.0]:
		var heel: Vector2 = _film(frame * Vector3(1.24, 0.23, 1.04 * side), view)
		assert_true(_on_step(mesh, frame, view, heel))


func test_sill_stays_on_the_chassis_with_the_roof_at_full_travel() -> void:
	for heading: float in [0.0, 0.7, PI, 4.7]:
		var at_rest: Transform3D = ThroneStage.carriage(heading, Vector2.ZERO)
		var leaned: Transform3D = ThroneStage.carriage(heading, Vector2(32, -24))
		for point: Vector3 in ThronePanels.ring(Vector3.UP * ThroneModel.SILL_M, 3.3, 1.25, 0.21):
			assert_almost_eq(leaned * point, at_rest * point, Vector3.ONE * 0.0001)


func test_ground_ink_reaches_the_open_step_only_on_its_own_side() -> void:
	var closed: PackedVector2Array = ThroneShadow.contact(Vector2.ZERO)
	var open: PackedVector2Array = ThroneShadow.contact(Vector2(0.5, 0.0))
	var sole: Vector2 = Vector2(KingRigs.RIDERS[2].x, 2.30) * Ink.PX_PER_M
	assert_false(Geometry2D.is_point_in_polygon(sole, closed))
	assert_true(Geometry2D.is_point_in_polygon(sole, open))
	assert_false(Geometry2D.is_point_in_polygon(Vector2(sole.x, -sole.y), open))
	for wheel: int in 4:
		var hub: Vector2 = KingCarSway.wheel(Vector2.ZERO, Vector2.RIGHT, wheel)
		assert_true(Geometry2D.is_point_in_polygon(hub * Ink.PX_PER_M, closed))


func test_shadow_uses_the_moving_roof_and_the_fixed_ground_in_every_direction() -> void:
	var road: PackedVector2Array = ThroneShadow.contact(Vector2.ZERO)
	var ahead: Vector2 = Vector2(2.60, 0.84) * Ink.PX_PER_M
	for i: int in 16:
		var cast: Vector2 = Vector2.from_angle(float(i) * TAU / 16.0) * 1.2 * Ink.PX_PER_M
		for sway: Vector2 in [Vector2.ZERO, Vector2(25, 26), Vector2(-30, 12)]:
			var points: PackedVector2Array = ThroneShadow.projection(road, cast, sway)
			var roof: Vector2 = ahead + cast * KingCarStack.ROOF_M + sway
			assert_true(Geometry2D.is_point_in_polygon(roof, points))
			assert_true(Geometry2D.is_point_in_polygon(-ahead, points))
			assert_true(Geometry2D.triangulate_polygon(points).size() > 0)


func test_throne_comparison_entry_uses_the_standard_arena_and_shipped_shader() -> void:
	var scene: PackedScene = load("res://dev/throne_study/throne_arena.tscn")
	var arena: ArenaGame = scene.instantiate()
	assert_not_null(arena)
	assert_true(ThroneModel.FINISH.begins_with("res://features/bosses/king/"))
	assert_true(ResourceLoader.exists(ThroneModel.FINISH))
	arena.free()
