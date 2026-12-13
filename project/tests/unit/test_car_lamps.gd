extends GutTest
## n39 gfx round 2: the car Rivet drives carries headlight cones at dusk.


func after_each() -> void:
	LookN39.forced = -1


func _lamps(layer: LightLayer) -> CarLamps:
	var c: CarLamps = autofree(CarLamps.new())
	c.lights = layer
	var table: CityHeadlights = CityHeadlights.new(layer)
	c.lamps = table.lamps
	c.grades = table.grades
	return c


func test_nothing_is_attached_with_the_look_off() -> void:
	LookN39.forced = 0
	var layer: LightLayer = autofree(LightLayer.new())
	var parent: Node = autofree(Node.new())
	assert_null(CarLamps.attach(parent, null, layer))
	assert_eq(parent.get_child_count(), 0)


func test_the_driven_car_is_dark_by_day_and_lit_at_dusk() -> void:
	var layer: LightLayer = autofree(LightLayer.new())
	var c: CarLamps = _lamps(layer)
	var car: VehicleBody = VehicleBody.new(
		1, VehicleProfile.new(), Vector2(10.0, 4.0), Vector2.DOWN
	)
	c.follow(car)
	assert_eq(c.held.size(), 0, "day")
	layer.set_grade(&"dusk")
	c.follow(car)
	assert_eq(c.held.size(), c.lamps.size())
	var first: Transform2D = layer._pool.xf[c.held[0]]
	var want: Vector2 = (Transform2D(PI * 0.5, car.pos) * c.lamps[0]) * SimConst.PX_PER_M
	assert_almost_eq(first.origin, want, Vector2(0.01, 0.01), "at the nose corner, in px")
	assert_almost_eq(first.get_rotation(), PI * 0.5, 0.001, "pointing where the car points")


func test_the_lamps_follow_the_car_and_go_out_when_he_leaves_or_it_wrecks() -> void:
	var layer: LightLayer = autofree(LightLayer.new())
	layer.set_grade(&"dusk")
	var c: CarLamps = _lamps(layer)
	var car: VehicleBody = VehicleBody.new(1, VehicleProfile.new(), Vector2.ZERO, Vector2.RIGHT)
	c.follow(car)
	var h: int = c.held[0]
	car.pos = Vector2(30.0, 0.0)
	c.follow(car)
	assert_eq(c.held[0], h, "moved, not re-made")
	assert_gt(layer._pool.xf[h].origin.x, 30.0 * SimConst.PX_PER_M)
	c.follow(null)
	assert_eq(c.held.size(), 0, "he got out")
	c.follow(car)
	car.state = VehicleBody.State.WRECK
	c.follow(car)
	assert_eq(c.held.size(), 0, "a wreck has no lamps")
