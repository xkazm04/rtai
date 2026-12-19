extends GutTest
## d40 frames: a step of the street's window draws only the block that came in; the layers keep
## the window's order; a view change redraws every block.

var _rev: int = 0


func before_each() -> void:
	_rev = ViewMode.revision


func after_each() -> void:
	ViewMode.revision = _rev


func _host() -> Node2D:
	var host: Node2D = Node2D.new()
	add_child_autofree(host)
	return host


func test_the_layers_hold_one_item_per_block_in_window_order() -> void:
	var street: GauntletStreet = GauntletStreet.new(RngRegistry.new(42))
	var host: Node2D = _host()
	var blocks: GauntletFloorBlocks = GauntletFloorBlocks.new()
	blocks.sync(host, street.window, host)
	assert_eq(host.get_child_count(), GauntletFloorBlocks.LAYERS)
	assert_eq(blocks.blocks(), street.window.size())
	@warning_ignore("return_value_discarded")
	street.advance_to(street.current().end_x())
	blocks.sync(host, street.window, host)
	assert_eq(blocks.blocks(), 3)
	for layer: Node in host.get_children():
		assert_eq(layer.get_child_count(), 3, "one item a block, a layer")


func test_a_window_step_frees_the_block_left_behind() -> void:
	var street: GauntletStreet = GauntletStreet.new(RngRegistry.new(42))
	var host: Node2D = _host()
	var blocks: GauntletFloorBlocks = GauntletFloorBlocks.new()
	for _i: int in 4:
		@warning_ignore("return_value_discarded")
		street.advance_to(street.current().end_x())
		blocks.sync(host, street.window, host)
	assert_eq(blocks.blocks(), 3, "only the window's blocks are held")


func test_a_step_draws_only_the_new_block() -> void:
	var street: GauntletStreet = GauntletStreet.new(RngRegistry.new(42))
	var host: Node2D = _host()
	var blocks: GauntletFloorBlocks = GauntletFloorBlocks.new()
	blocks.sync(host, street.window, host)
	await wait_process_frames(2)
	var first: int = blocks.drawn
	assert_eq(first, street.window.size() * GauntletFloorBlocks.LAYERS)
	@warning_ignore("return_value_discarded")
	street.advance_to(street.current().end_x())
	blocks.sync(host, street.window, host)
	await wait_process_frames(2)
	assert_eq(blocks.drawn - first, GauntletFloorBlocks.LAYERS, "the one block that came in")
	ViewMode.revision += 1
	blocks.sync(host, street.window, host)
	await wait_process_frames(2)
	assert_eq(blocks.drawn - first, GauntletFloorBlocks.LAYERS * 4, "a view change redraws all")
