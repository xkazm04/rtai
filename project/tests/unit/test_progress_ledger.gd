extends GutTest
## wk 02 CL-11: banking math, the workshop's pay, campaign grants, and the --meta switch.


func after_each() -> void:
	RunMeta.mode = &""
	RunMeta.fixture_path = ""


func _result(reached: int, died: bool, taken: Array[String] = []) -> Dictionary:
	var picks: Array = []
	for id: String in taken:
		picks.append({"wave": 1, "offered": [id], "taken": id})
	var r: Dictionary = {"wave_reached": reached, "picks": picks}
	if died:
		r["death"] = {"wave": reached, "by": "stomp"}
	return r


func test_bank_pays_three_per_cleared_wave_and_ten_per_boss() -> void:
	var book: ProgressLedger = ProgressLedger.shipped()
	assert_eq(book.bank(&"gauntlet", _result(5, true)), 12, "4 cleared, no boss")
	assert_eq(book.bank(&"gauntlet", _result(7, true, ["weapon_chainsaw", "ghost_ohm"])), 28)
	assert_eq(book.bank(&"survival", _result(10, false)), 50, "alive at 10: 10 cleared, 2 bosses")
	assert_eq(book.salvage, 90)
	assert_eq(book.runs, {"gauntlet": 2, "survival": 1})
	assert_eq(book.best_wave, {"gauntlet": 6, "survival": 10})
	assert_eq(book.bosses, {"gauntlet": 1, "survival": 2})
	assert_eq(book.known_weapons, ["chainsaw"] as Array[String])


func test_pay_refuses_unaffordable_and_owned_rows() -> void:
	var book: ProgressLedger = ProgressLedger.shipped()
	book.salvage = 60
	assert_false(book.pay("hull_1", 61))
	assert_true(book.pay("hull_1", 50))
	assert_false(book.pay("hull_1", 0))
	assert_eq(book.salvage, 10)


func test_dict_round_trip_and_campaign_grants_once() -> void:
	var book: ProgressLedger = ProgressLedger.shipped()
	book.grant_campaign(["weapon:pistol", "giver:don", "weapon:pistol", ""])
	book.choices = {"loadout": "chainsaw"}
	@warning_ignore("return_value_discarded")
	book.bank(&"gauntlet", _result(3, true, ["weapon_pistol"]))
	var copy: ProgressLedger = ProgressLedger.shipped().from_dict(book.to_dict())
	assert_eq(copy.to_dict(), book.to_dict())
	assert_eq(copy.campaign_unlocks, ["weapon:pistol", "giver:don"] as Array[String])


func test_meta_off_reads_nothing_and_banks_nothing() -> void:
	RunMeta.mode = &"off"
	assert_null(RunMeta.ledger())
	assert_eq(RunMeta.finish(GauntletRun.new(), &"gauntlet"), 0)


func test_a_fixture_is_read_and_never_banked_into() -> void:
	RunMeta.fixture_path = ProjectSettings.globalize_path(
		"res://../tools/gauntlet/fixtures/progress/mid.json"
	)
	RunMeta.mode = &"on"
	var book: ProgressLedger = RunMeta.ledger()
	assert_not_null(book)
	assert_eq(book.owned, ["reroll_token_1", "loadout_slot", "hull_1"] as Array[String])
	assert_eq(book.choices, {"loadout": "chainsaw"})
	assert_eq(RunMeta.finish(GauntletRun.new(), &"gauntlet"), 0)


func test_edges_negative_costs_and_salvage_and_missing_waves() -> void:
	var book: ProgressLedger = ProgressLedger.shipped()
	book.salvage = 10
	assert_false(book.pay("hull_1", -1), "a negative cost is refused")
	assert_eq(book.salvage, 10)
	assert_eq(ProgressLedger.shipped().from_dict({"salvage": -5}).salvage, 0)
	assert_eq(ProgressLedger.cleared_waves({}), 0)
	assert_eq(ProgressLedger.cleared_waves({"death": {"wave": 1}}), 0)
	assert_eq(book.bank(&"gauntlet", {"wave_reached": 10}), 30 + 20, "per_boss 10 x 2 bosses")
