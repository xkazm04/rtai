extends GutTest


func _card() -> Sprite2D:
	var card: Sprite2D = Sprite2D.new()
	add_child_autofree(card)
	card.texture = GradientTexture2D.new()
	card.hframes = 8
	card.vframes = 8
	return card


func test_swinging_the_velocity_across_a_held_cell_keeps_the_contact() -> void:
	var plant: RivetPlant = RivetPlant.new()
	var card: Sprite2D = _card()
	card.frame_coords = Vector2i(0, 2)
	var dt: float = SimClock.TICK_DT
	var start: Vector2 = plant._follow(card, Vector2(6, 2), 20.0, 0.0, 15.0)
	assert_eq(start, Vector2(6, 2))
	card.global_position = Vector2(4, -2)
	var held: Vector2 = plant._follow(card, Vector2.ZERO, 20.0, dt, 15.0)
	assert_eq(held, Vector2(2, 4))
	assert_eq(plant._follow(card, Vector2.LEFT, 20.0, dt, 15.0), held)
	card.frame_coords = Vector2i(1, 2)
	var changed: Vector2 = plant._follow(card, Vector2.ZERO, 20.0, dt * 2, 2.0)
	assert_eq(changed, Vector2(15, 4))
	card.frame_coords = Vector2i(4, 2)
	assert_eq(plant._follow(card, Vector2.RIGHT, 20.0, dt * 3, 2.0), Vector2.RIGHT)
	assert_eq(plant._follow(card, Vector2.LEFT, 20.0, dt * 8, 2.0), Vector2.LEFT)
	card.global_position = Vector2(300, 50)
	assert_eq(plant._follow(card, Vector2.ONE, 20.0, dt * 9, 2.0), Vector2.ONE)


func test_crossing_the_hip_on_a_turn_keeps_part_of_the_old_contact() -> void:
	for dir: int in [1, -1]:
		var plant: RivetPlant = RivetPlant.new()
		var card: Sprite2D = _card()
		var row: int = 1 if dir > 0 else 5
		card.frame_coords = Vector2i(1, row)
		var reach: float = RivetPlant.RUN_REACH
		var start: Vector2 = plant._follow(card, Vector2.ZERO, reach, 0.0, -6.0)
		assert_eq(start, Vector2.ZERO)
		card.frame_coords = Vector2i(2, row)
		var shift: Vector2 = plant._follow(card, Vector2.ZERO, reach, SimClock.TICK_DT, -54.5)
		assert_gt(shift.x * dir, 10.0)
		assert_lt(shift.length(), reach)
