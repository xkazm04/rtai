extends GutTest
## VehicleTuning (w07 VC-10): `shipped` is exactly the old VehicleBody constants, the presets load,
## an unknown preset falls back to shipped, and a car steps identically under shipped and no flag.


func after_each() -> void:
	VehicleTuning.override = ""


func test_shipped_equals_the_old_constants() -> void:
	var t: VehicleTuning = VehicleTuning.load_preset(VehicleProfile.TABLE, "shipped")
	assert_eq(t.grip_yaw, 0.85)
	assert_eq(t.steer_full_v, 6.0)
	assert_eq(t.steer_high_fade, 0.35)
	assert_eq(t.restore, 2.2)
	assert_eq(t.handbrake_yaw, 1.35)
	assert_eq(t.handbrake_decel, 6.0)
	assert_false(t.kerb_bump)


func test_tight_and_loose_differ_and_unknown_is_shipped() -> void:
	var tight: VehicleTuning = VehicleTuning.load_preset(VehicleProfile.TABLE, "tight")
	var loose: VehicleTuning = VehicleTuning.load_preset(VehicleProfile.TABLE, "loose")
	assert_gt(tight.grip_yaw, 0.85)
	assert_true(tight.kerb_bump)
	assert_lt(loose.grip_yaw, 0.85)
	assert_eq(VehicleTuning.load_preset(VehicleProfile.TABLE, "nope").grip_yaw, 0.85)


func test_the_active_preset_follows_the_override() -> void:
	assert_eq(VehicleTuning.active().id, "shipped", "no flag in the test run")
	VehicleTuning.override = "tight"
	assert_eq(VehicleTuning.active().id, "tight")


func _drive(preset: String) -> Vector2:
	VehicleTuning.override = preset
	var b: VehicleBody = VehicleBody.new(
		1, VehicleProfile.load_all()[&"sedan"], Vector2.ZERO, Vector2.RIGHT
	)
	for t: int in 240:
		b.step(SimClock.TICK_DT, 1.0, 1.0 if t > 120 else 0.0, t > 200)
	return b.pos


func test_a_tighter_car_turns_harder_and_shipped_is_unchanged() -> void:
	var shipped: Vector2 = _drive("shipped")
	VehicleTuning.override = ""
	var none: Vector2 = _drive("")
	assert_eq(shipped, none, "bit-identical without the flag")
	assert_ne(_drive("tight"), shipped)
