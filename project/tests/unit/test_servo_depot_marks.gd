extends GutTest
## n45 krump-call: Servo in the air is lifted over the props and the van he flies over, on his feet
## he is not; the bay numbers have no layer of their own over the vehicles any more.

const AIR: float = 1.0


func _walls() -> ArenaWalls:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(10.0, 10.0, 2.0, 1.0))
	return walls


func test_in_the_air_he_is_over_the_crate_he_flies_over() -> void:
	assert_eq(ServoOver.dz(Vector2(11.0, 9.0), AIR, _walls()), ServoOver.LIFT_Z)
	var lifted: int = RenderLayers.z(&"actors") + ServoOver.LIFT_Z
	assert_gt(lifted, RenderLayers.z(&"roof_occluders"), "over PropOcclusion's crate")
	assert_gt(lifted, RenderLayers.z(&"vehicles"), "over the van")
	assert_lt(lifted + 10, RenderLayers.z(&"fx"), "under the effects")


func test_on_his_feet_or_far_from_it_nothing_changes() -> void:
	assert_eq(ServoOver.dz(Vector2(11.0, 9.0), 0.0, _walls()), 0, "on his feet")
	assert_eq(ServoOver.dz(Vector2(30.0, 9.0), AIR, _walls()), 0, "nothing under him")
	assert_eq(ServoOver.dz(Vector2(11.0, 9.0), AIR, null), 0)


func test_the_parked_van_counts_at_any_heading() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.moving.add(Vector2(20.0, 20.0), Vector2.DOWN, Vector2(2.6, 1.1), 1)
	assert_eq(ServoOver.dz(Vector2(20.0, 23.0), AIR, walls), ServoOver.LIFT_Z)
	assert_eq(ServoOver.dz(Vector2(30.0, 20.0), AIR, walls), 0)
