extends GutTest
## Validate actual indexed meshes against the camera and fully banked wing
## corridor, including transformed alternate placements later in the mission.

const Casting := preload("res://dev/field/mail/casting.gd")
const Depot := preload("res://dev/field/mail/depot.gd")
const Haul := preload("res://dev/field/mail/haul.gd")
const Galleria := preload("res://dev/field/mail/galleria.gd")
const Lido := preload("res://dev/field/mail/lido.gd")
const Liner := preload("res://dev/field/mail/liner.gd")
const Palace := preload("res://dev/field/mail/palace.gd")
const Tide := preload("res://dev/field/mail/tide.gd")
const CLEAR_X := MailChart.BOUNDS.end.x + 8.5
const CEILING := MailChart.BOUNDS.end.y + 9.5
const FLOOR_Y := MailChart.BOUNDS.position.y - 6.5


func test_suspension_cables_end_behind_both_anchor_plates() -> void:
	for side: int in [-1, 1]:
		for i: int in [-19, 59]:
			var end := MailBridge.cable(i, side)
			var extent: float = absf(end.z + MailBridge.LENGTH * .5)
			assert_almost_eq(end.y, -17., .13)
			assert_almost_eq(end.x, MailBridge.PIER * side, .02)
			assert_almost_eq(extent, MailBridge.LENGTH * .5 + 222., .5)


func test_slab_conveyor_stays_below_the_road_deck() -> void:
	var model := Haul.new().rollers(MailMetal.iron())
	assert_eq(model.get_surface_count(), 2)
	assert_lt(model.get_aabb().end.y + Haul.FLOOR, MailCourse.Y - 1.)


func test_suspended_clocks_have_room_to_pass_on_either_bank() -> void:
	var shape := Depot.new().station(MailMetal.iron(), Galleria.material())
	for side: int in [-1, 1]:
		var turn := Basis(Vector3.UP, -side * Depot.YAW)
		var pose := Transform3D(turn, Vector3.RIGHT * side * Depot.OFFSET)
		assert_eq(_intrusions(shape, pose), 0)
		assert_gt(absf((pose * Depot.DIAL).x) - 8., CLEAR_X)


func test_lido_arch_and_upper_railway_keep_the_camera_corridor_open() -> void:
	var shape := Lido.new().arcade(MailMetal.iron(), MailMetal.windows(), Galleria.material())
	assert_eq(_intrusions(shape, Transform3D.IDENTITY), 0)
	var rails := Lido.railway(MailMetal.iron())
	assert_eq(_intrusions(rails, Transform3D(Basis.IDENTITY, Vector3.UP * Lido.TRACK)), 0)
	var car := MailCourse.express().get_aabb()
	assert_gt(car.position.y + Lido.TRACK + .64, CEILING)


func test_balconies_are_clear_on_both_sides_of_the_route() -> void:
	var hotel := Palace.new().build(MailMetal.windows(), MailMetal.iron(), Galleria.material())
	var shell := hotel.get_aabb()
	var near := maxf(-shell.position.x, shell.end.x)
	assert_gt(Palace.OFFSET - near, CLEAR_X)
	assert_eq(hotel.get_surface_count(), 3)


func test_both_steamer_headings_clear_the_flight_corridor() -> void:
	var vessel := Liner.new().vessel(MailMetal.iron(), MailMetal.windows(), Galleria.material())
	var initial := Transform3D(Basis(Vector3.UP, Liner.HEADING), Liner.ROUTE)
	var reverse := Transform3D(Basis(Vector3.UP, Liner.RETURN), Liner.WEST)
	assert_eq(_intrusions(vessel, initial), 0)
	assert_eq(_intrusions(vessel, reverse), 0)


func test_landings_and_rotating_beacons_remain_outboard() -> void:
	var landing := Tide.new().landing(MailMetal.iron(), MailMetal.windows(), Galleria.material())
	var east := Transform3D(Basis(Vector3.UP, Tide.YAW), Tide.QUAY)
	var small := Basis(Vector3.UP, Tide.TURN).scaled(Vector3.ONE * Tide.RATIO)
	var west := Transform3D(small, Tide.WEST)
	for pose: Transform3D in [east, west]:
		assert_gt(absf((pose * Tide.LIGHT).x) - 5., CLEAR_X)
		assert_eq(_intrusions(landing, pose), 0)


func test_rotating_searchlight_housing_clears_the_wingtips_at_every_angle() -> void:
	var barrel := MailProjector.new()._barrel()
	var points: PackedVector3Array = barrel.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var radius := 0.
	for point: Vector3 in points:
		radius = maxf(radius, Vector2(point.x, point.y).length())
	assert_gt(radius, 3.)
	assert_gt(MailProjector.MAST_X - radius, CLEAR_X)


func test_crane_trolley_only_travels_between_the_hold_and_the_outer_quay() -> void:
	var crane := MailBerth.new()
	var trolley := crane._trolley().get_aabb()
	assert_lt(trolley.end.x + MailBerth.QUAY_X, -24.)
	assert_gt(trolley.position.x + MailBerth.SHIP_X, -65.5)
	var cargo := crane._box_mesh().get_aabb()
	assert_gt(cargo.position.x + MailBerth.QUAY_X, -37.)
	assert_lt(cargo.end.x + MailBerth.QUAY_X, -24.)
	assert_lt(cargo.end.x + MailBerth.SHIP_X, -44.)


func test_casting_floors_and_turning_wheels_clear_both_wings() -> void:
	var model := Casting.new().building(MailMetal.iron(), MailMetal.windows())
	for i: int in Casting.NUMBERS.size():
		var pose := Casting.position(i)
		assert_eq(_intrusions(model, pose), 0)
		assert_gt(absf((pose * Casting.AXIS).x) - 11., CLEAR_X)


func _intrusions(model: ArrayMesh, pose: Transform3D) -> int:
	var contacts := 0
	for k: int in model.get_surface_count():
		var arrays := model.surface_get_arrays(k)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for i: int in range(0, indices.size(), 3):
			var a := pose * points[indices[i]]
			var b := pose * points[indices[i + 1]]
			var c := pose * points[indices[i + 2]]
			var low := a.min(b).min(c)
			var high := a.max(b).max(c)
			if low.x > CLEAR_X or high.x < -CLEAR_X:
				continue
			if high.y >= FLOOR_Y and low.y <= CEILING:
				contacts += 1
	return contacts
