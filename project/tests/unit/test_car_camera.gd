extends GutTest
## CarCamera (w07 VC-09): road-ahead seconds, the speed camera's zoom target and its eased,
## rate-capped approach. The figures are PLAN section 2.2's derived ones at 1920 x 1080, 70 degrees.

const VIEW: Vector2 = Vector2(1920, 1080)
const PITCH: float = 70.0


func test_todays_car_camera_sees_under_a_second_ahead() -> void:
	var ew: float = CarCamera.road_ahead_s(48.0, 7.0, VIEW, PITCH, 28.0, Vector2.RIGHT)
	var ns: float = CarCamera.road_ahead_s(48.0, 7.0, VIEW, PITCH, 28.0, Vector2.UP)
	assert_almost_eq(ew, 27.0 / 28.0, 1e-4, "960 px / 48 = 20 m + 7 m lead")
	assert_almost_eq(ns, (11.25 / sin(deg_to_rad(70.0)) + 7.0) / 28.0, 1e-4)
	assert_almost_eq(ns, 0.68, 0.01, "PLAN 2.2: 0.68 s north-south")


func test_the_speed_settings_reach_the_bar() -> void:
	var ew: float = CarCamera.road_ahead_s(26.0, 10.0, VIEW, PITCH, 28.0, Vector2.LEFT)
	var ns: float = CarCamera.road_ahead_s(26.0, 10.0, VIEW, PITCH, 28.0, Vector2.DOWN)
	assert_gte(ew, 1.6, "bar: east-west at least 1.6 s")
	assert_gte(ns, 1.1, "bar: north-south at least 1.1 s")


func test_a_diagonal_meets_the_nearer_edge() -> void:
	var d: Vector2 = Vector2(1, 1).normalized()
	var m: float = CarCamera.road_ahead_m(32.0, 0.0, VIEW, 90.0, d)
	assert_almost_eq(m, 540.0 / 32.0 / d.y, 1e-4, "the top/bottom edge comes first")


func test_no_tilt_and_rest() -> void:
	assert_almost_eq(CarCamera.road_ahead_m(32.0, 0.0, VIEW, 90.0, Vector2.DOWN), 16.875, 1e-4)
	assert_eq(CarCamera.road_ahead_s(32.0, 0.0, VIEW, 90.0, 0.0, Vector2.DOWN), 0.0)


func test_target_ppm_blends_by_speed() -> void:
	assert_eq(CarCamera.target_ppm(36.0, 26.0, 28.0, 0.0), 36.0)
	assert_eq(CarCamera.target_ppm(36.0, 26.0, 28.0, 14.0), 31.0)
	assert_eq(CarCamera.target_ppm(36.0, 26.0, 28.0, 40.0), 26.0, "capped at top speed")


func test_approach_is_eased_and_rate_capped() -> void:
	var dt: float = 1.0 / 60.0
	assert_almost_eq(CarCamera.approach(36.0, 35.0, 0.05, 6.0, dt), 35.95, 1e-5, "5 % of the gap")
	assert_almost_eq(CarCamera.approach(36.0, 26.0, 0.05, 6.0, dt), 35.9, 1e-5, "6 px/m/s cap")
	assert_almost_eq(CarCamera.approach(26.0, 36.0, 1.0, 6.0, dt), 26.1, 1e-5)


func test_lead_is_capped() -> void:
	assert_almost_eq(CarCamera.lead_at(0.35, 7.0, 10.0), 3.5, 1e-6)
	assert_eq(CarCamera.lead_at(0.35, 7.0, 28.0), 7.0)


func test_the_speed_zoom_follows_speed_without_pumping() -> void:
	var cam: CarCamera = CarCamera.new()
	var block: Dictionary = {
		"ppm_rest": 36.0, "ppm_top": 26.0, "top_mps": 28.0, "zoom_follow": 0.05, "max_rate": 6.0
	}
	var was: float = cam.follow(block, 0.0, 1, 48.0)
	for t: int in 600:
		var now: float = cam.follow(block, 28.0, 1, 0.0)
		assert_lte(absf(now - was), 6.0 / 60.0 + 1e-6, "never over 6 px/m a second")
		was = now
	assert_almost_eq(was, 26.0, 0.05, "at top speed: 26 px/m")


func test_the_rig_uses_the_speed_block_only_with_the_flag() -> void:
	var rig: CameraRig = CameraRig.new()
	rig.snap(&"car")
	assert_eq(rig.ppm(), 48.0, "fixed: the before")
	var sped: CameraRig = CameraRig.new()
	sped._car_cam = CarCamera.new()
	sped._car_cam.block_name = "speed"
	sped.snap(&"car")
	assert_eq(sped.ppm(), 36.0, "speed: rests at ppm_rest")
	for t: int in range(1, 1200):
		sped.step(t, Vector2(28.0, 0.0))
	assert_almost_eq(sped.ppm(), 26.0, 0.1)


func test_the_wide_block_is_the_on_foot_scale() -> void:
	var wide: CameraRig = CameraRig.new()
	wide._car_cam = CarCamera.new()
	wide._car_cam.block_name = "wide"
	wide.snap(&"car")
	for t: int in range(1, 200):
		wide.step(t, Vector2(28.0, 0.0))
	assert_almost_eq(wide.ppm(), 32.0, 1e-4)
