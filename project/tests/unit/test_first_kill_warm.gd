extends GutTest
## n40 impact: the files a fight's first kill loaded on the main thread are asked of a worker at
## the attach; with the pass off nothing is asked.


func after_each() -> void:
	ImpactN40.mode = &""


func test_the_list_names_the_first_kills_cold_files() -> void:
	var got: PackedStringArray = FirstKillWarm.paths("p70")
	assert_has(got, StreetQuestDeadPlan.PATH)
	assert_has(got, StreetQuestCards.GUARD["p70"])
	assert_has(got, StreetWalkerCards.DIR + "p70/" + PlayerGuardPose.STRIP)
	assert_has(got, FirstKillWarm.SFX + "kill_punch_02.wav")
	assert_has(got, FirstKillWarm.SFX + "blood_spurt_01.wav")


func test_every_listed_file_exists_once() -> void:
	var got: PackedStringArray = FirstKillWarm.paths("p55")
	var seen: Dictionary[String, bool] = {}
	for path: String in got:
		assert_true(ResourceLoader.exists(path), path)
		assert_false(seen.has(path), "twice: " + path)
		seen[path] = true


func test_the_pass_off_asks_nothing() -> void:
	ImpactN40.mode = &"off"
	assert_eq(FirstKillWarm.ask("p70"), 0)


func test_headless_asks_nothing_even_with_the_pass_on() -> void:
	ImpactN40.mode = &"on"
	if TextureThreads.allowed():
		pass_test("a windowed test run: the worker path is filmed, not unit-tested")
		return
	assert_eq(FirstKillWarm.ask("p70"), 0, "the dummy renderer is not thread-safe")


func test_the_rounds_hit_cells_are_listed() -> void:
	assert_has(FirstKillWarm.paths("p70"), GunFxImpactCells.DIR + "impact_dust.png")


func test_quest_mount_adds_nothing_with_the_pass_off() -> void:
	ImpactN40.mode = &"off"
	var host: Node = Node.new()
	add_child_autofree(host)
	FirstKillWarm.mount(host)
	assert_eq(host.get_child_count(), 0, "off: quest 1 is as on main")


func test_quest_mount_without_an_arena_adds_nothing() -> void:
	ImpactN40.mode = &"on"
	var host: Node = Node.new()
	add_child_autofree(host)
	FirstKillWarm.mount(host)
	assert_eq(host.get_child_count(), 0, "no stage: nothing mounted")


func test_a_stage_without_an_arena_mounts_nothing() -> void:
	ImpactN40.mode = &"on"
	var host: Node = Node.new()
	add_child_autofree(host)
	FirstKillWarm.mount(host, RefCounted.new())
	assert_eq(host.get_child_count(), 0, "the view's tests bind no stage")


func test_the_attach_parses_the_kill_rows_only_with_the_pass_on() -> void:
	var warm: FightWarm = FightWarm.new()
	autofree(warm)
	ImpactN40.mode = &"off"
	KillTrackRows._loaded = false
	FirstKillWarm.attach(warm)
	assert_false(KillTrackRows._loaded, "off: the first kill parses them, as on main")
	ImpactN40.mode = &"on"
	FirstKillWarm.attach(warm)
	assert_true(KillTrackRows._loaded, "on: parsed at the attach")


func test_the_street_robots_card_sheets_are_listed() -> void:
	var got: PackedStringArray = FirstKillWarm.paths("p70")
	for kind: StringName in NewFoes.KINDS:
		assert_has(got, NewFoeCard.ART % kind, "loaded on the frame a %s first arrives" % kind)


func test_the_warm_is_on_by_default_and_follows_warm_kills() -> void:
	ImpactN40.mode = &""
	LaunchArgs.parse([])
	assert_true(ImpactN40.warm(), "d40: the game's own fights warm their kills with no flag")
	assert_false(ImpactN40.on(), "the pass's look changes stay behind --impact-n40")
	LaunchArgs.parse(["--warm-kills=off"])
	assert_false(ImpactN40.warm(), "--warm-kills=off: no kill warm at all")
	LaunchArgs.parse(["--impact-n40=off"])
	assert_false(ImpactN40.warm(), "an explicit --impact-n40=off is main's before")
	LaunchArgs.parse()


func test_the_slumped_cards_are_listed_with_the_n40_foes() -> void:
	LaunchArgs.parse(["--n40=on"])
	var got: PackedStringArray = FirstKillWarm.paths("p70")
	for kind: StringName in NewFoes.KINDS:
		assert_has(got, NewFoeDown.ART % kind, "loaded on the frame a %s first breaks" % kind)
	LaunchArgs.parse([])
	assert_does_not_have(
		FirstKillWarm.paths("p70"), NewFoeDown.ART % NewFoes.KINDS[0], "off: unused"
	)
	LaunchArgs.parse()
