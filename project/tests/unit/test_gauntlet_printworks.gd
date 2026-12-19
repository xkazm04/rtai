extends GutTest
## The loading bay owns the press for exactly the time its floor item survives.


func after_each() -> void:
	SkyN39.forced = &""
	LaunchArgs.parse()


func _block(id: String, start: float = 31.0) -> GauntletSegment:
	var table: DataTable = DataTable.open(GauntletStreet.TABLE, GauntletStreet.SCHEMA)
	for row: Dictionary in table.array(table.raw, "segments"):
		if row["id"] == id:
			return GauntletSegment.new(table, row, start)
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
	var block: GauntletSegment = _block("loading_bay", 0.0)
	var floor_blocks: GauntletFloorBlocks = GauntletFloorBlocks.new()
	floor_blocks.sync(host, [block], stage)
	await wait_process_frames(2)
	var quad: Node2D = host.get_child(0).get_child(0).get_child(0) as Node2D
	assert_eq(quad.position, Ink.px(GauntletPrintworks.origin(block)))
	var mat: ShaderMaterial = quad.material as ShaderMaterial
	stage.tick = GauntletPrintworks.CYCLE + (GauntletPrintworks.CYCLE >> 1)
	await wait_process_frames(2)
	var phase: float = _sample(mat, &"cycle")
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


func _sample(mat: ShaderMaterial, field: StringName) -> float:
	var value: float = mat.get_shader_parameter(field)
	return value


func _press(host: Node2D, stage: ArenaStage, start: float) -> ShaderMaterial:
	GauntletPrintworks.attach(host, _block("loading_bay", start), stage)
	return (host.get_child(-1) as Node2D).material as ShaderMaterial


func test_adjacent_bays_have_their_own_press_clocks_even_after_a_rebuild() -> void:
	LaunchArgs.parse(["--printworks-n41=on"])
	var host: Node2D = _host()
	var stage: ArenaStage = ArenaStage.new(ArenaPlan.new(), ArenaStations.new())
	var first: ShaderMaterial = _press(host, stage, 0.0)
	var other: ShaderMaterial = _press(host, stage, _block("loading_bay").length_m)
	var first_reverse: bool = first.get_shader_parameter(&"reverse")
	var other_reverse: bool = other.get_shader_parameter(&"reverse")
	assert_ne(first_reverse, other_reverse)
	if MotionPolicy.reduced():
		return
	var initial: float = _sample(other, &"cycle")
	assert_ne(_sample(first, &"cycle"), initial)
	stage.tick = GauntletPrintworks.CYCLE
	await wait_process_frames(2)
	assert_eq(_sample(first, &"cycle"), 0.0)
	assert_ne(_sample(other, &"cycle"), initial)
	var copy: ShaderMaterial = _press(host, stage, _block("loading_bay").length_m)
	assert_eq(_sample(copy, &"cycle"), _sample(other, &"cycle"))
	assert_eq(_sample(copy, &"snag"), _sample(other, &"snag"))


func test_loose_sheet_skips_two_impressions_and_never_appears_in_reduced_motion() -> void:
	LaunchArgs.parse(["--printworks-n41=on"])
	var host: Node2D = _host()
	var stage: ArenaStage = ArenaStage.new(ArenaPlan.new(), ArenaStations.new())
	var press: ShaderMaterial = _press(host, stage, 0.0)
	if not MotionPolicy.reduced():
		for stroke: int in 4:
			stage.tick = 64 + stroke * GauntletPrintworks.CYCLE
			await wait_process_frames(2)
			assert_almost_eq(_sample(press, &"snag"), float(stroke % 3), 0.001)
	LaunchArgs.parse(["--printworks-n41=on", "--reduced-motion"])
	for tick: int in [64, 158, 424]:
		stage.tick = tick
		await wait_process_frames(2)
		assert_eq(_sample(press, &"snag"), 3.0)
		assert_eq(_sample(press, &"cycle"), 0.0)


func test_work_lamps_are_held_inside_the_loaded_bay_and_leave_the_other_kinds_alone() -> void:
	var lights: LightLayer = autofree(LightLayer.new())
	var original: Dictionary = lights.kinds[&"shop_spill"].duplicate(true)
	var count: int = lights.kinds.size()
	GauntletPrintworks.install(lights)
	GauntletPrintworks.install(lights)
	assert_eq(lights.kinds.size(), count + 1)
	assert_eq(lights.kinds[&"shop_spill"], original)
	var lamp: Dictionary = lights.kinds[GauntletPrintworks.LAMP]
	var radius: float = lamp["radius_m"]
	var cone: float = lamp["cone_deg"]
	assert_lt(deg_to_rad(cone), 1.0, "no long ground-light streak")
	for start: float in [0.0, 30.0, 60.0]:
		var block: GauntletSegment = _block("loading_bay", start)
		var deck: Vector2 = GauntletPrintworks.origin(block)
		for feed: bool in [true, false]:
			var light: Array = GauntletPrintworks.work_lamp(block, feed)
			var at: Vector2 = light[1]
			var angle: float = light[2]
			assert_lt(at.y + radius, block.road_bounds(0.0).position.y)
			assert_between(angle, PI * 0.4, PI * 0.6)
			assert_between(at.x, deck.x, deck.x + GauntletPrintworks.WIDTH_M)


func test_loading_bay_turns_both_lamps_off_by_day_and_removes_them_on_exit() -> void:
	LaunchArgs.parse(["--printworks-n41=on"])
	SkyN39.forced = SkyN39.RAIN
	var layer: LightLayer = autofree(LightLayer.new())
	layer.set_grade(&"dusk")
	var street: GauntletStreet = GauntletStreet.new(RngRegistry.new(11))
	street.window = [_block("loading_bay", 0.0), _block("loading_bay", 28.0)]
	var pools: StreetLampPools = StreetLampPools.follow(layer, street)
	assert_eq(pools.held.size(), 4)
	layer.set_grade(&"day")
	pools.refresh.call()
	assert_true(pools.held.is_empty())
	layer.set_grade(&"dusk")
	@warning_ignore("return_value_discarded")
	street.window.resize(1)
	street.window_changed.emit()
	assert_eq(pools.held.size(), 2)
	LaunchArgs.parse(["--printworks-n41=off"])
	pools.refresh.call()
	assert_true(pools.held.is_empty())
	var live: WeakRef = weakref(pools)
	pools = null
	assert_true(live.get_ref() == null, "a closed view must not keep the lamp callback alive")


func test_lit_glass_follows_a_falling_grade_on_the_same_quad() -> void:
	LaunchArgs.parse(["--printworks-n41=on", "--sky-n39=place"])
	SkyN39.forced = SkyN39.DAY
	var floor_blocks: GauntletFloorBlocks = GauntletFloorBlocks.new()
	var layer: LightLayer = autofree(LightLayer.new())
	layer.set_grade(&"day")
	floor_blocks.lights = layer
	var stage: ArenaStage = ArenaStage.new(ArenaPlan.new(), ArenaStations.new())
	var host: Node2D = _host()
	floor_blocks.sync(host, [_block("loading_bay", 0.0)], stage)
	await wait_process_frames(2)
	var quad: Node2D = host.get_child(0).get_child(0).get_child(0) as Node2D
	var mat: ShaderMaterial = quad.material as ShaderMaterial
	var fall: GradeFade = GradeFade.begin(layer, &"dusk", 40)
	assert_false(fall.advance(layer, 100))
	assert_false(fall.advance(layer, 119))
	await wait_process_frames(2)
	assert_eq(_sample(mat, &"night"), 0.0)
	assert_false(fall.advance(layer, 120))
	await wait_process_frames(2)
	assert_eq(_sample(mat, &"night"), 1.0)
	assert_eq(SkyN39.id(), SkyN39.DAY)
	assert_eq(floor_blocks.drawn, GauntletFloorBlocks.LAYERS)
