extends GutTest
## n45 late-waves: a street block far outside the picture is worked out a piece a frame and then
## drawn as ever; one in the picture or near it is drawn at once.


func _street(blocks: GauntletFloorBlocks, seen_to_m: float) -> GauntletStreet:
	var street: GauntletStreet = GauntletStreet.new(RngRegistry.new(42))
	var host: Node2D = Node2D.new()
	add_child_autofree(host)
	blocks.ahead.seen_to_m = seen_to_m
	blocks.sync(host, street.window, host)
	return street


func test_nothing_waits_while_the_picture_is_unknown_or_near() -> void:
	var blocks: GauntletFloorBlocks = GauntletFloorBlocks.new()
	var street: GauntletStreet = _street(blocks, INF)
	for block: GauntletSegment in street.window:
		assert_false(blocks.ahead.waits(block))
	var near: GauntletFloorBlocks = GauntletFloorBlocks.new()
	street = _street(near, street.window[-1].start_x - GauntletBlockAhead.NEAR_M)
	assert_false(near.ahead.waits(street.window[-1]), "it is about to come into the picture")


func test_a_far_block_waits_until_it_is_worked_out() -> void:
	var blocks: GauntletFloorBlocks = GauntletFloorBlocks.new()
	var street: GauntletStreet = _street(blocks, 0.0)
	var far: GauntletSegment = street.window[-1]
	assert_true(blocks.ahead.waits(far))
	await wait_process_frames(2)
	var before: int = blocks.drawn
	for _i: int in 200:
		if not blocks.ahead.waits(far):
			break
		blocks.ahead.step()
	assert_false(blocks.ahead.waits(far), "it is ready long before Rivet can reach it")
	await wait_process_frames(2)
	assert_gt(blocks.drawn, before, "and then drawn")


func test_a_far_block_that_comes_near_is_drawn_on_that_frame() -> void:
	var blocks: GauntletFloorBlocks = GauntletFloorBlocks.new()
	var street: GauntletStreet = _street(blocks, 0.0)
	var far: GauntletSegment = street.window[-1]
	blocks.ahead.seen_to_m = far.start_x - GauntletBlockAhead.NEAR_M
	blocks.ahead.step()
	assert_false(blocks.ahead.waits(far))
	await wait_process_frames(2)
	assert_eq(blocks.drawn, street.window.size() * GauntletFloorBlocks.LAYERS, "all of it")
