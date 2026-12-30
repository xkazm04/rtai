extends GutTest
## n45: what does not change on the street is not drawn again, and what does change is.

const VIEW: Rect2 = Rect2(0.0, 0.0, 1000.0, 600.0)

var _draws: int = 0


func _count(item: CanvasItem) -> void:
	_draws = 0
	@warning_ignore("return_value_discarded")
	item.draw.connect(func() -> void: _draws += 1)


func _place() -> StreetPlace:
	var strip: Rect2 = Rect2(200.0, 300.0, 400.0, 60.0)
	return StreetPlace.new(StreetLifeTable.shared(), 7, strip.get_center(), strip)


func test_an_awning_is_drawn_again_only_while_it_rolls() -> void:
	var place: StreetPlace = _place()
	place.awnings.append(Rect2(240.0, 250.0, 60.0, 17.0))
	var root: Node2D = add_child_autofree(Node2D.new())
	var art: StreetAwningArt = StreetAwningArt.mount(root, place)
	_count(art)
	for i: int in 6:
		art.refresh(VIEW)
		await wait_process_frames(1)
	assert_eq(_draws, 1, "still")
	place.awning_k = 0.5
	art.refresh(VIEW)
	await wait_process_frames(2)
	assert_eq(_draws, 2, "rolling in")


func test_a_wall_is_drawn_again_for_a_shutter_not_for_a_face() -> void:
	var place: StreetPlace = _place()
	place.shutters.append(Rect2(240.0, 200.0, 40.0, 60.0))
	var root: Node2D = add_child_autofree(Node2D.new())
	var art: StreetWallArt = StreetWallArt.mount(root, place)
	_count(art)
	for i: int in 6:
		place.dirty = true
		art.refresh(VIEW)
		await wait_process_frames(1)
	assert_eq(_draws, 1, "nothing on the wall changed")
	place.alarm.shut = 0.4
	place.dirty = true
	art.refresh(VIEW)
	await wait_process_frames(2)
	assert_eq(_draws, 2, "the shutter fell")


func test_a_wall_that_changed_out_of_sight_is_drawn_when_it_comes_into_view() -> void:
	var place: StreetPlace = _place()
	place.shutters.append(Rect2(240.0, 200.0, 40.0, 60.0))
	var root: Node2D = add_child_autofree(Node2D.new())
	var art: StreetWallArt = StreetWallArt.mount(root, place)
	art.refresh(VIEW)
	await wait_process_frames(2)
	_count(art)
	place.alarm.shut = 0.4
	place.dirty = true
	art.refresh(Rect2(5000.0, 0.0, 1000.0, 600.0))
	await wait_process_frames(2)
	assert_eq(_draws, 0, "out of sight")
	art.refresh(VIEW)
	await wait_process_frames(2)
	assert_eq(_draws, 1, "drawn as it is now")
	assert_eq(art._shut, 0.4)
	place.alarm.shut = 0.6  # the place did not call for a drawing: the wall shows what it showed
	art.refresh(Rect2(5000.0, 0.0, 1000.0, 600.0))
	art.refresh(VIEW)
	await wait_process_frames(2)
	assert_eq(art._shut, 0.4)


func test_a_pigeon_on_the_ground_is_moved_and_drawn_only_to_peck() -> void:
	var bird: StreetFlock.Bird = StreetFlock.Bird.new()
	bird.pos = Vector2(300.0, 300.0)
	var root: Node2D = add_child_autofree(Node2D.new())
	var art: StreetBirdArt = StreetBirdArt.mount(root, bird)
	_count(art)
	for i: int in 6:
		bird.pos.x += 1.0
		bird.left = i > 3
		art.refresh(VIEW, true)
		await wait_process_frames(1)
	assert_eq(_draws, 1, "it only walked")
	assert_eq(art.transform, Transform2D(Vector2(-1, 0), Vector2(0, 1), bird.pos))
	bird.peck = true
	art.refresh(VIEW, true)
	await wait_process_frames(2)
	assert_eq(_draws, 2, "its head went down")
	bird.beat = 0.3
	for i: int in 3:
		art.refresh(VIEW, true)
		await wait_process_frames(1)
	assert_eq(_draws, 5, "a wing beats every tick")
	assert_eq(art.transform, Transform2D.IDENTITY)
