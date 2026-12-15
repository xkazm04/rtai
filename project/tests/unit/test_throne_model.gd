extends GutTest
## Match the orthographic film to the original ground and roof, independent of the shared view.


func test_roof_and_mount_follow_the_same_lean_at_both_pitches() -> void:
	for id: String in ["tilt", "tilt70"]:
		var view: ViewMode = ViewMode.of(id)
		for heading: float in [0.0, 0.6, -PI * 0.5, 2.8]:
			for shift: Vector2 in [Vector2.ZERO, Vector2(-36, 4), Vector2(17, 26)]:
				var basis: Basis = ThroneStage.suspension(heading, shift)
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
	assert_gt(box.size.x, KingBodyView.CAR_LEN_M, "proud bumpers")
	assert_gt(box.end.z, absf(KingRigs.RIDERS[2].y))
	assert_lt(box.position.z, -absf(KingRigs.RIDERS[3].y))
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
