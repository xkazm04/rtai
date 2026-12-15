extends GutTest
## The loading bay owns the press for exactly the time its floor item survives.


func after_each() -> void:
	LaunchArgs.parse()


func _block(id: String) -> GauntletSegment:
	var table: DataTable = DataTable.open(GauntletStreet.TABLE, GauntletStreet.SCHEMA)
	for row: Dictionary in table.array(table.raw, "segments"):
		if row["id"] == id:
			return GauntletSegment.new(table, row, 31.0)
	return null


func _host() -> Node2D:
	var host: Node2D = Node2D.new()
	add_child_autofree(host)
	return host


func test_press_stays_in_its_bay_and_spill_stops_before_the_fight_lane() -> void:
	var block: GauntletSegment = _block("loading_bay")
	var shop: Vector2 = GauntletPrintworks.origin(block)
	var sill: float = shop.y + GauntletPrintworks.HEIGHT_M
	var kerb: float = block.road_bounds(0.0).position.y
	assert_gt(shop.x, block.start_x)
	assert_lt(shop.x + GauntletPrintworks.WIDTH_M, block.end_x())
	assert_lt(sill, kerb)
	var walk: float = block.dressing["sidewalk_m"]
	assert_almost_eq(kerb - sill, walk, 0.001)
	assert_lt(sill + GauntletPrintworks.SPILL_M, kerb + 2.0)


func test_only_the_enabled_loading_bay_mounts_a_press() -> void:
	var host: Node2D = _host()
	var stage: ArenaStage = ArenaStage.new(ArenaPlan.new(), ArenaStations.new())
	var block: GauntletSegment = _block("loading_bay")
	LaunchArgs.parse(PackedStringArray(["--printworks-n41=off"]))
	GauntletPrintworks.attach(host, block, stage)
	assert_eq(host.get_child_count(), 0)
	LaunchArgs.parse(PackedStringArray(["--printworks-n41=on"]))
	GauntletPrintworks.attach(host, _block("crosswalk"), stage)
	assert_eq(host.get_child_count(), 0)
	GauntletPrintworks.attach(host, block, stage)
	assert_eq(host.get_child_count(), 1)


func test_press_runs_on_stage_ticks_without_repainting_the_floor() -> void:
	LaunchArgs.parse(PackedStringArray(["--printworks-n41=on"]))
	var host: Node2D = _host()
	var stage: ArenaStage = ArenaStage.new(ArenaPlan.new(), ArenaStations.new())
	var block: GauntletSegment = _block("loading_bay")
	var floor_blocks: GauntletFloorBlocks = GauntletFloorBlocks.new()
	floor_blocks.sync(host, [block], stage)
	await wait_process_frames(2)
	var quad: Node2D = host.get_child(0).get_child(0).get_child(0) as Node2D
	assert_eq(quad.position, Ink.px(GauntletPrintworks.origin(block)))
	var mat: ShaderMaterial = quad.material as ShaderMaterial
	stage.tick = GauntletPrintworks.CYCLE + (GauntletPrintworks.CYCLE >> 1)
	await wait_process_frames(2)
	var phase: float = mat.get_shader_parameter(&"cycle")
	assert_eq(phase, 0.0 if MotionPolicy.reduced() else 0.5)
	assert_eq(floor_blocks.drawn, GauntletFloorBlocks.LAYERS)
	floor_blocks.sync(host, [_block("plain_block")], stage)
	await wait_process_frames(2)
	assert_false(is_instance_valid(quad))


func test_reduced_motion_holds_the_mechanism_and_its_reflection() -> void:
	assert_eq(GauntletPrintworks.phase(67, true), 0.0)
	assert_eq(GauntletPrintworks.phase(214, true), 0.0)
	assert_eq(GauntletPrintworks.phase(60, false), 0.5)
	assert_eq(GauntletPrintworks.phase(120, false), 0.0)
