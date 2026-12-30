extends GutTest
## n45 together: Rivet goes over a wreck Dent has thrown as over a parked car, however it lies
## (VaultHulls), so three of them with Torque in the gap do not hold him.

const R: float = 0.42
const FAST: float = 6.0
const AT: Vector2 = Vector2(15.0, 0.0)


func _probe(angles: Array[float], spots: Array[Vector2]) -> VaultProbe:
	var probe: VaultProbe = PlayerMotion.shipped().vault.probe
	probe.boxes.clear()
	probe.hulls = VaultHulls.new()
	for i: int in angles.size():
		var frame: Transform2D = Transform2D(angles[i], spots[i])
		var pieces: Array[Rect2] = StreetCarSolids.pieces(frame)
		probe.hulls.lay(frame, pieces)
		for box: Rect2 in pieces:
			probe.boxes[box] = ""
	return probe


func _across(probe: VaultProbe, angle: float) -> VaultProbe.Hit:
	var way: Vector2 = Vector2.DOWN.rotated(angle)
	var from: Vector2 = AT - way * (VehicleCover.HALF.y + R)
	return probe.find(from, R, way * FAST, way)


func test_he_goes_across_a_wreck_at_any_angle() -> void:
	for angle: float in [0.0, 0.35, 0.8, 1.6, -0.6]:
		var probe: VaultProbe = _probe([angle], [AT])
		var hit: VaultProbe.Hit = _across(probe, angle)
		assert_eq(hit.reason, &"ok", "turned by %.2f" % angle)
		assert_true(probe.clear_at(hit.landing, R), "he lands beside it, not in it")
		assert_eq(probe.contacts(AT, R, hit), VaultProbe.Contact.TARGET, "in flight over it")


func test_without_the_hull_the_same_wreck_stops_him() -> void:
	var probe: VaultProbe = _probe([0.35], [AT])
	probe.hulls = null
	assert_ne(_across(probe, 0.35).reason, &"ok")


func test_he_does_not_go_along_it() -> void:
	var probe: VaultProbe = _probe([0.0], [AT])
	var from: Vector2 = AT - Vector2(VehicleCover.HALF.x + R, 0.0)
	assert_eq(probe.find(from, R, Vector2.RIGHT * FAST, Vector2.RIGHT).reason, &"too_deep")


func test_a_second_wreck_behind_it_blocks_the_landing() -> void:
	var probe: VaultProbe = _probe([0.0, 0.3], [AT, AT + Vector2(0.0, 2.4)])
	assert_eq(_across(probe, 0.0).reason, &"landing_blocked")
