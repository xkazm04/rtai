extends GutTest
## d40 frames: a fire scorch is printed once while it holds, re-printed each tick of its fade, at
## FightScorch.draw's strength, in the marks' order; a mark gone is freed.


func test_the_strength_is_fight_scorch_draws() -> void:
	var m: Vector4 = Vector4(1.0, 2.0, 1.5, 100.0)
	assert_eq(FxGroundScorchMark.strength(m, 100), FightScorch.START_K)
	var mid: int = 100 + FightScorch.HOLD_TICKS + FightScorch.FADE_TICKS / 2
	assert_almost_eq(FxGroundScorchMark.strength(m, mid), FightScorch.START_K * 0.5, 0.0001)
	assert_eq(FxGroundScorchMark.strength(m, 100 + FightScorch.HOLD_TICKS + 999), 0.0)


func test_a_held_mark_prints_once_and_a_fading_one_each_tick() -> void:
	var layer: FxGroundScorch = FxGroundScorch.new()
	add_child_autofree(layer)
	var scorch: FightScorch = FightScorch.new()
	scorch.marks.append(Vector4(1.0, 2.0, 1.5, 0.0))
	for t: int in 30:
		layer.sync(scorch, t)
		await wait_process_frames(1)
	var item: FxGroundScorchMark = layer.get_child(0) as FxGroundScorchMark
	assert_eq(item.prints, 1, "held: printed once")
	var fade: int = FightScorch.HOLD_TICKS + 10
	for t: int in range(fade, fade + 5):
		layer.sync(scorch, t)
		await wait_process_frames(1)
	assert_eq(item.prints, 6, "fading: once a tick")


func test_order_follows_the_marks_and_gone_marks_are_freed() -> void:
	var layer: FxGroundScorch = FxGroundScorch.new()
	add_child_autofree(layer)
	var scorch: FightScorch = FightScorch.new()
	var a: Vector4 = Vector4(1.0, 0.0, 1.0, 0.0)
	var b: Vector4 = Vector4(5.0, 0.0, 1.0, 3.0)
	scorch.marks.append_array([a, b])
	layer.sync(scorch, 10)
	assert_eq(layer.count(), 2)
	scorch.marks.remove_at(0)
	layer.sync(scorch, 11)
	assert_eq(layer.count(), 1, "the first mark left")
