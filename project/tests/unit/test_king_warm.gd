extends GutTest
## n40 bossart (--bossart-n40): the King's art is requested on the loader's threads when his view
## first runs, the bust sheets first, so a blow's first pose does not stall on a load.


func after_each() -> void:
	BossArtN40.forced = -1


func test_his_art_is_listed_with_the_bust_sheets_first() -> void:
	var all: Array[String] = KingWarm.pngs(KingWarm.ROOT % 55)
	assert_gt(all.size(), 20, "his folder and its sub-folders")
	assert_true(all.any(func(p: String) -> bool: return p.contains("/car/")), "the car's walls")
	# Another test may already have warmed every bust. Check the entire pending
	# group, including the case where the only work left is other art.
	var q: Array[String] = KingWarm.queue_of(55)
	var other_seen: bool = false
	for path: String in q:
		if path.get_file().begins_with("king_bust"):
			assert_false(other_seen, "every pending bust must precede the rest")
		else:
			other_seen = true
	var busts: int = 0
	for path: String in all:
		if path.get_file().begins_with("king_bust"):
			busts += 1
			assert_true(q.has(path) or ResourceLoader.has_cached(path), path)
	assert_gt(busts, 0, "the first blow needs bust sheets")
	assert_eq(KingWarm.pngs("res://no/such/dir/").size(), 0)


func test_off_nothing_is_requested() -> void:
	BossArtN40.forced = 0
	var before: int = KingWarm.requested
	KingWarm.step(70)
	assert_eq(KingWarm.requested, before, "flag off: main's lazy loads")


func test_on_by_default_with_the_kill_warm_and_off_when_asked() -> void:
	BossArtN40.forced = -1
	LaunchArgs.parse([])
	assert_true(KingWarm.on(), "d40: his art loads on threads with no flag")
	LaunchArgs.parse(["--bossart-n40=off"])
	assert_false(KingWarm.on(), "an explicit off is main's before")
	LaunchArgs.parse(["--warm-kills=off"])
	assert_false(KingWarm.on())
	LaunchArgs.parse()


func test_headless_asks_no_worker() -> void:
	LaunchArgs.parse([])
	KingWarm._started.clear()
	var before: int = KingWarm.requested
	KingWarm.step(55)
	assert_eq(KingWarm.requested, before, "the dummy renderer is not thread-safe")
	LaunchArgs.parse()


func test_the_boss_pitch_is_a_pitch_or_none() -> void:
	var p: int = KingWarm.boss_pitch()
	assert_true(p == 0 or p == 55 or p == 70, "the combined view's boss art pitch, or 0: %d" % p)
