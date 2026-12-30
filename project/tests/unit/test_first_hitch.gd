extends GutTest
## n45 first-hitch: what the start of a fight makes ahead, so that nothing is made on a first use.


func after_each() -> void:
	TextureThreads.override = -1


func test_both_pitches_keep_their_props() -> void:
	var play: PropCards = PropCards.of_art("p70")
	var boss: PropCards = PropCards.of_art("p55")
	assert_not_null(play)
	assert_ne(play, boss)
	assert_same(PropCards.of_art("p70"), play, "the swap back builds nothing")
	assert_same(PropCards.of_art("p55"), boss)


func test_the_outlines_are_traced_ahead_for_each_pitch() -> void:
	PropCardPolys._unit_cache.clear()
	var stations: ArenaStations = ArenaStations.new()
	var arena: ArenaStage = ArenaStage.new(ArenaPlan.shipped(), stations)
	var station: ArenaStation = ArenaStation.new()
	for kind: String in ["cover_low", "cover_high", "cone", "cover_low"]:
		var p: ArenaStation.Prop = ArenaStation.Prop.new()
		p.kind = kind
		p.size = Vector2(3.0, 1.0)
		station.props.append(p)
	stations.stations.append(station)
	var ahead: PropOutlines = PropOutlines.of(PropAhead.tall(arena), WarmArts.arts())
	assert_eq(ahead.jobs.size(), 2 * WarmArts.arts().size(), "a crate row and a dumpster, once")
	ahead.run()
	assert_eq(ahead.keep(), ahead.jobs.size(), "every one could be read from its file")
	for job: PropOutlines.Job in ahead.jobs:
		var asked: Array[PackedVector2Array] = PropCardPolys.traced(job.strip.get_image(), job.cell)
		assert_eq(job.shape, asked, "the shape a first use traces: " + job.strip.resource_path)
		assert_true(
			PropCardPolys._unit_cache.has(PropCardPolys.key_of(job.strip, job.cell)), job.path
		)


func test_a_picture_that_is_not_raw_blocks_is_left_to_the_first_use() -> void:
	assert_null(PropOutlines.picture(null))
	assert_null(PropOutlines.picture(ImageTexture.new()))


func test_the_sets_are_made_while_the_play_pitch_holds() -> void:
	var floor_view: ArenaFloorView = autofree(ArenaFloorView.new())
	floor_view.stage = ArenaStage.new(ArenaPlan.shipped(), ArenaStations.new())
	PropCards._named.clear()
	var host: Node = add_child_autofree(Node.new())
	PropAhead.attach(host, floor_view)
	var ahead: PropAhead = host.get_child(0)
	ahead._process(0.0)
	for art: String in WarmArts.arts():
		assert_true(PropCards._named.has(art), art)
	assert_false(ahead.is_processing(), "then it stays off the per-frame list")


func test_only_soul_sheets_in_use_get_a_twin() -> void:
	var dir: String = GhostDrawn.ART_DIR
	var sheet: Texture2D = load(dir.path_join("p70/dent_sp_act.png"))
	assert_not_null(sheet)
	for path: String in GhostSheetsAhead.twins("p70", "p55"):
		assert_true(ResourceLoader.exists(path))
		assert_true(ResourceLoader.has_cached(path.replace("/p55/", "/p70/")), path)
	assert_eq(GhostSheetsAhead.twins("p55", "p55").size(), 0, "already at the boss pitch")


func test_nothing_is_asked_before_the_camera_eases() -> void:
	if WarmArts.boss_art().is_empty():
		pass_test("this view does not ease")
		return
	TextureThreads.override = 1
	var ahead: GhostSheetsAhead = GhostSheetsAhead.new()
	assert_false(ahead.step(ViewMode.shared()), "it waits for a boss")
	assert_false(ahead._asked)
	TextureThreads.override = 0
	assert_true(ahead.step(ViewMode.shared()), "no threads: nothing to wait for")


func test_the_warm_up_leaves_a_driver_in_a_real_car_alone() -> void:
	LaunchArgs.parse(["--n40=on", "--dent-n41=on"])
	var view: DentReadyCarView = DentReadyCarView.new()
	view.process_mode = Node.PROCESS_MODE_DISABLED
	add_child_autofree(view)
	view._driver.show()
	assert_true(view.warm(Vector2.DOWN), "nothing left to warm")
	assert_null(view._driver._target, "and no puppet car took his place")
	LaunchArgs.parse()
