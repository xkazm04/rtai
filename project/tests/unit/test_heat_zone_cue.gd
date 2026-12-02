extends GutTest
## HeatZoneCue (02 CL-16 x 06): the search zone becomes a ring in world px whose line thickens
## with the heat level; an empty zone draws nothing.


func test_ring_from_a_zone() -> void:
	var d: Dictionary = HeatZoneCue.ring({"centre": Vector2(2, 3), "radius_m": 10.0, "level": 2})
	var at: Vector2 = d["at"]
	assert_eq(at, Vector2(2, 3) * SimConst.PX_PER_M)
	assert_almost_eq(float(str(d["r"])), 10.0 * SimConst.PX_PER_M, 0.01)
	assert_almost_eq(float(str(d["w"])), HeatZoneCue.BASE_W + 2 * HeatZoneCue.PER_LEVEL_W, 0.01)


func test_no_zone_no_ring() -> void:
	assert_true(HeatZoneCue.ring({}).is_empty())
