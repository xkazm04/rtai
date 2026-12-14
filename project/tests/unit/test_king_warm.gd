extends GutTest
## n40 bossart (--bossart-n40): the King's art is requested on the loader's threads when his view
## first runs, the bust sheets first, so a blow's first pose does not stall on a load.


func after_each() -> void:
	BossArtN40.forced = -1


func test_his_art_is_listed_with_the_bust_sheets_first() -> void:
	var all: Array[String] = KingWarm.pngs(KingWarm.ROOT % 55)
	assert_gt(all.size(), 20, "his folder and its sub-folders")
	assert_true(all.any(func(p: String) -> bool: return p.contains("/car/")), "the car's walls")
	var q: Array[String] = KingWarm.queue_of(55)
	if q.size() > 0:
		assert_true(q[0].get_file().begins_with("king_bust"), "the first blow wants these")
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


func test_the_boss_pitch_is_a_pitch_or_none() -> void:
	var p: int = KingWarm.boss_pitch()
	assert_true(p == 0 or p == 55 or p == 70, "the combined view's boss art pitch, or 0: %d" % p)
