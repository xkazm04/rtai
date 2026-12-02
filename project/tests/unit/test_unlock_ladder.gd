extends GutTest
## wk 02 CL-13: the workshop ladder (buy, afford, refuse, requires) and the rows applied at
## run start (loadout, starting ghost, hull, re-roll tokens); CL-12's run-end lines.

var _guard: TestStateGuard  # 09 CH-04: the street installs the shipped InputMap


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	_guard.restore(get_tree())


func after_each() -> void:
	RunMeta.mode = &""
	RunMeta.fixture_path = ""
	RunSummary.last_banked = 0


func test_the_shipped_ladder_validates_and_holds_every_kind() -> void:
	var ladder: UnlockLadder = UnlockLadder.shipped()
	assert_eq(ladder.errors, [] as Array[String])
	var kinds: Array[String] = []
	for r: Dictionary in ladder.rows:
		if not kinds.has(str(r["kind"])):
			kinds.append(str(r["kind"]))
	assert_eq(kinds, UnlockLadder.KINDS)
	ladder.rows.append({"id": "bad", "kind": "laser", "cost": 1, "requires": "nope"})
	assert_eq(ladder.validate().size(), 2)


func test_buy_affords_refuses_and_requires() -> void:
	var ladder: UnlockLadder = UnlockLadder.shipped()
	var book: ProgressLedger = ProgressLedger.shipped()
	book.salvage = 120
	assert_false(ladder.can_buy(book, "hull_2"), "needs hull_1")
	assert_true(ladder.buy(book, "hull_1"))
	assert_eq(book.salvage, 70)
	assert_false(ladder.buy(book, "hull_1"), "owned")
	assert_false(ladder.buy(book, "hull_2"), "100 > 70")
	assert_eq(
		ladder.affordable(book), ["reroll_token_1", "intel_wave", "loadout_slot"] as Array[String]
	)
	assert_false(ladder.buy(book, "no_such_row"))


func _session(run: GauntletRun) -> GauntletSession:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	return GauntletSession.open_street(bus, data, run, GauntletPilot.new())


func test_the_mid_fixture_starts_with_the_chainsaw_five_percent_hull_and_one_token() -> void:
	RunMeta.fixture_path = ProjectSettings.globalize_path(
		"res://../tools/gauntlet/fixtures/progress/mid.json"
	)
	var run: GauntletRun = GauntletRun.new()
	run.profile = &"average"
	run.controls = &"wheel"
	var session: GauntletSession = _session(run)
	var spend: RestSpend = RestSpend.new()
	var applied: Array[String] = RunMeta.start(RunMeta.ledger(), session.bonuses, run, spend)
	assert_eq(applied, ["loadout_slot", "hull x1", "reroll_token x1"] as Array[String])
	assert_has(session.bonuses.owned(), &"chainsaw")
	assert_almost_eq(run.mods.value(&"hp_max"), 1.05, 0.0001)
	assert_eq(spend.tokens, 1)
	assert_true(spend.charge_reroll(null), "a token re-rolls without scrap")
	assert_false(spend.charge_reroll(null))
	session.close()


func test_the_max_fixture_caps_hull_at_fifteen_percent() -> void:
	RunMeta.fixture_path = ProjectSettings.globalize_path(
		"res://../tools/gauntlet/fixtures/progress/max.json"
	)
	var run: GauntletRun = GauntletRun.new()
	var session: GauntletSession = _session(run)
	var spend: RestSpend = RestSpend.new()
	@warning_ignore("return_value_discarded")
	RunMeta.start(RunMeta.ledger(), session.bonuses, run, spend)
	assert_almost_eq(run.mods.value(&"hp_max"), 1.15, 0.0001)
	assert_eq(spend.tokens, 2)
	assert_has(session.bonuses.owned(), &"tonnage")
	session.close()


func test_no_ledger_applies_nothing() -> void:
	var run: GauntletRun = GauntletRun.new()
	var session: GauntletSession = _session(run)
	assert_eq(RunMeta.start(null, session.bonuses, run, RestSpend.new()), [] as Array[String])
	assert_eq(run.mods.to_dict(), {})
	session.close()


func test_run_end_lines_show_scrap_and_with_a_ledger_salvage_and_the_workshop() -> void:
	Loc.boot("en")
	RunMeta.mode = &"off"
	var result: Dictionary = {"purse": {"earned": 120, "spent": 45, "left": 75}}
	assert_eq(RunSummary.rows(result), ["Scrap: 120 earned, 45 spent"])
	assert_eq(RunSummary.rows({}), [])
	RunMeta.fixture_path = ProjectSettings.globalize_path(
		"res://../tools/gauntlet/fixtures/progress/mid.json"
	)
	RunSummary.last_banked = 12
	var lines: Array = RunSummary.rows({"mode": "gauntlet"})
	assert_eq(lines, ["Salvage: +12 (now 0)", "Best: 6 waves cleared"])
	assert_eq(lines.size(), 2, "salvage 0 affords nothing")


func test_an_unknown_row_costs_minus_one_and_a_duplicate_id_is_named() -> void:
	var ladder: UnlockLadder = UnlockLadder.shipped()
	assert_eq(ladder.cost("no_such_row"), -1)
	ladder.rows.append({"id": "hull_1", "kind": "hull", "cost": 1})
	assert_eq(ladder.validate(), ["duplicate row hull_1"] as Array[String])
