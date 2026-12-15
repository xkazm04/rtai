extends GutTest
## n41: possession is a view on the existing car choice and throw clock.

var ghost: GhostDeploy
var fling: DentCarFling
var car: VehicleBody
var other: VehicleBody


func before_each() -> void:
	LaunchArgs.parse(["--n40=on"])
	var pilot: StagePilot = StagePilot.new(PlayerActions.shipped(false))
	ghost = pilot.ghosts.deploy
	fling = ghost.dump.fling
	car = VehicleBody.new(1, VehicleProfile.new(), Vector2(3.0, -6.0), Vector2.RIGHT)
	other = VehicleBody.new(2, VehicleProfile.new(), Vector2(6.0, 0.0), Vector2.LEFT)
	fling.from = car.pos
	fling.to = Vector2(8, 0)
	fling.head0 = car.head
	fling.start_tick = 100
	fling.land_tick = 115


func after_each() -> void:
	LaunchArgs.parse()


func test_n40_has_no_driver_until_the_new_flag_is_set() -> void:
	var before: DentReadyCarView = DentReadyCarView.new()
	before.process_mode = Node.PROCESS_MODE_DISABLED
	add_child_autofree(before)
	assert_null(before._driver)
	LaunchArgs.parse(["--n40=on", "--dent-n41=on"])
	var after: DentReadyCarView = DentReadyCarView.new()
	after.process_mode = Node.PROCESS_MODE_DISABLED
	add_child_autofree(after)
	assert_not_null(after._driver)


func test_the_driver_retargets_immediately_and_leaves_on_lost_lock() -> void:
	var driver: DentCabView = DentCabView.new()
	add_child_autofree(driver)
	driver.follow(car, ghost, 50, false)
	assert_true(driver.visible)
	var first: Vector2 = driver.position
	driver.follow(other, ghost, 70, false)
	assert_eq(driver.position - first, (other.pos - car.pos) * SimConst.PX_PER_M)
	assert_eq(driver._since, 70)
	driver.follow(null, ghost, 71, false)
	assert_false(driver.visible)
	driver.follow(car, ghost, 72, false)
	assert_true(driver.visible)
	car.state = VehicleBody.State.WRECK
	driver.follow(car, ghost, 73, false)
	assert_false(driver.visible)


func test_the_held_car_overrides_an_on_lane_preview_and_cannot_move_a_neighbour() -> void:
	ghost.origin = Vector2.ZERO
	ghost.spot = fling.to
	ghost.dump.dread.enabled = true
	var candidates: Array[VehicleBody] = [car, other]
	assert_eq(DentAimView.ram_target(ghost, candidates), other)
	fling.car = car
	assert_eq(DentAimView.ram_target(ghost, candidates), car)
	assert_eq(DentCabView.body_at(other, fling, 108), other.pos)
	assert_eq(DentCabView.body_at(car, fling, 100), car.pos)
	assert_eq(DentCabView.body_at(car, fling, 115), car.pos)
	LaunchArgs.parse(["--n40=on", "--dent-n41=on", "--reduced-motion"])
	assert_eq(DentCabView.body_at(car, fling, 108), car.pos)
	assert_eq(car.pos, fling.from, "visual sampling never changes the body")


func test_the_driver_leaves_as_the_deployed_apparition_becomes_visible() -> void:
	var driver: DentCabView = DentCabView.new()
	add_child_autofree(driver)
	ghost.start_tick = 100
	ghost.form = DentStage.GHOST
	ghost.dump.ticks_left = 15
	driver.follow(car, ghost, 100, false)
	assert_true(driver._driver.visible)
	driver.follow(car, ghost, 103, false)
	assert_between(driver._driver.modulate.a, 0.1, 0.9)
	driver.follow(car, ghost, 100 + GhostDeployBody.APPEAR_TICKS, false)
	assert_false(driver._driver.visible)
	assert_true(driver.visible, "the lights stay on the car")
	ghost.dump.ticks_left = 0
	driver.follow(other, ghost, 200, false)
	assert_true(driver._driver.visible)


func test_the_suspension_loads_before_lifting_and_settles_at_contact() -> void:
	assert_eq(DentCabView.suspension(0.0), 0.0)
	assert_gt(DentCabView.suspension(0.16), 0.0)
	assert_lt(DentCabView.suspension(0.50), 0.0)
	assert_eq(DentCabView.suspension(1.0), 0.0)


func test_the_print_survives_landing_then_fades_without_a_car_reference() -> void:
	var bay: DentBayView = DentBayView.new()
	add_child_autofree(bay)
	bay.follow(fling, 99, false)
	assert_false(bay.visible)
	fling.car = car
	fling.step(108)
	bay.follow(fling, 108, false)
	assert_eq(bay.position, fling.from * SimConst.PX_PER_M)
	assert_eq(fling.land(), car)
	bay.follow(fling, 120, false)
	assert_true(bay.visible)
	assert_eq(bay.position, fling.from * SimConst.PX_PER_M)
	bay.follow(fling, 215, false)
	assert_between(bay.modulate.a, 0.01, 0.99)
	bay.follow(fling, 100 + DentBayView.HANG + DentBayView.FADE, false)
	assert_false(bay.visible)
	fling.start_tick = -1
	bay.follow(fling, 6, false)
	assert_false(bay.visible, "no throw yet")


func test_the_two_curbs_mirror_the_caps_roll_and_it_comes_to_rest() -> void:
	for age: int in [0, 12, 24, 50, 80]:
		var north: Vector2 = DentBayView.roll(age, -PI / 2.0)
		var south: Vector2 = DentBayView.roll(age, PI / 2.0)
		assert_eq(north, Vector2(south.x, -south.y))
	assert_gt(DentBayView.bounce(11), 0.5)
	assert_eq(DentBayView.bounce(60), 0.0)
	assert_eq(DentBayView.roll(100, 1.0), DentBayView.roll(DentBayView.STOP, 1.0))
