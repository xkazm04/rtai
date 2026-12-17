extends GutTest

const Lens = preload("res://dev/field/lens.gd")


func test_pixel_budget_uses_the_physical_window() -> void:
	assert_eq(Lens.scale_for(Vector2i(1280, 800)), 2.0)
	assert_eq(Lens.scale_for(Vector2i(2560, 1600)), 1.0)
	assert_eq(Lens.scale_for(Vector2i(3840, 2160)), 1.0)
	assert_eq(Lens.scale_for(Vector2i.ZERO), 1.0)
	var hd := Vector2i(1920, 1080)
	var ratio := Lens.scale_for(hd)
	assert_between(ratio, 1.4, 1.41)
	assert_almost_eq(hd.x * hd.y * ratio * ratio, Lens.MAX_PIXELS, 1.0)


func test_retry_and_leave_restore_the_window() -> void:
	var lens := Lens.new()
	var screen := Window.new()
	screen.size = Vector2i(1280, 800)
	screen.msaa_2d = Viewport.MSAA_4X
	for retry: int in 2:
		lens.mount(screen)
		lens.mount(screen)
		if not DeviceProfile.shared().is_handheld():
			assert_eq(screen.scaling_3d_scale, 2.0)
			assert_eq(screen.msaa_3d, Viewport.MSAA_2X)
		lens.release()
		assert_eq(screen.scaling_3d_scale, 1.0)
		assert_eq(screen.msaa_3d, Viewport.MSAA_DISABLED)
		assert_eq(screen.msaa_2d, Viewport.MSAA_4X)
		assert_true(screen.size_changed.get_connections().is_empty())
	screen.free()


func test_preserve_callers_quality_settings() -> void:
	var lens := Lens.new()
	var screen := Window.new()
	screen.scaling_3d_scale = 0.75
	screen.msaa_3d = Viewport.MSAA_4X
	lens.mount(screen)
	assert_eq(screen.scaling_3d_scale, 0.75)
	assert_eq(screen.msaa_3d, Viewport.MSAA_4X)
	lens.release()
	assert_eq(screen.scaling_3d_scale, 0.75)
	screen.free()


func test_scene_pixel_targets_only_limit_extra_samples() -> void:
	var size := Vector2i(1280, 800)
	assert_eq(Lens.scale_for(size, 1280. * 800.), 1.)
	assert_eq(Lens.scale_for(size, 1600. * 1000.), 1.25)
	assert_eq(Lens.scale_for(Vector2i(1920, 1080), 1600. * 1000.), 1.)
	assert_eq(Lens.scale_for(Vector2i(600, 300), 1280. * 800.), 2.)
	assert_eq(Lens.scale_for(size, 0.), 1.)


func test_switching_missions_does_not_carry_over_a_smaller_target() -> void:
	if DeviceProfile.shared().is_handheld():
		return
	var screen := Window.new()
	screen.size = Vector2i(1280, 800)
	var lens := Lens.new()
	lens.mount(screen, 1600. * 1000.)
	assert_eq(screen.scaling_3d_scale, 1.25)
	lens.release()
	lens.mount(screen)
	assert_eq(screen.scaling_3d_scale, 2.)
	lens.release()
	assert_eq(screen.scaling_3d_scale, 1.)
	screen.free()
