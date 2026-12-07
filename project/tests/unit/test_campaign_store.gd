extends GutTest
## CampaignState + CampaignStore (features/campaign, money-between-runs): the cash slice validates
## its dict, the bank round-trips through its own GTSV pair, a missing or damaged bank reads as
## 0, and follow() SETS the bank to the followed run's cash on every cash_changed (never adds).

var root: String
var store: CampaignStore
var bus: EventBus


func before_each() -> void:
	root = TestTmp.dir("campaign_store").path_join("profile_%d" % Time.get_ticks_usec())
	store = CampaignStore.new(root)
	bus = autofree(EventBus.new())


func after_each() -> void:
	store.unfollow()
	store.flush()


func test_the_state_validates_its_cash() -> void:
	assert_eq(CampaignState.from_dict({"cash": 1350}).cash, 1350)
	assert_eq(CampaignState.from_dict({"cash": 1350.0}).cash, 1350, "JSON gives floats")
	assert_null(CampaignState.from_dict({}), "no cash")
	assert_null(CampaignState.from_dict({"cash": -1}), "negative")
	assert_null(CampaignState.from_dict({"cash": 2.5}), "not whole")
	assert_null(CampaignState.from_dict({"cash": "1350"}), "not a number")
	var state: CampaignState = CampaignState.new()
	state.cash = 7
	assert_eq(CampaignState.from_dict(state.to_dict()).cash, 7)


func test_the_bank_round_trips_through_its_own_slot_pair() -> void:
	store.set_cash(1350)
	assert_true(FileAccess.file_exists(store.slots.slot_path(0)), "set_cash flushes at once")
	assert_true(store.slots.root.begins_with(root.path_join("campaign")))
	var again: CampaignStore = CampaignStore.new(root)
	again.read()
	assert_eq(again.state.cash, 1350)


func test_a_fresh_or_damaged_bank_reads_as_zero() -> void:
	store.read()
	assert_eq(store.state.cash, 0)
	store.set_cash(500)
	store.set_cash(600)
	for slot: int in 2:
		if FileAccess.file_exists(store.slots.slot_path(slot)):
			SaveKit.flip(store.slots.slot_path(slot), 40)
	var again: CampaignStore = CampaignStore.new(root)
	again.state.cash = 99
	again.read()
	assert_eq(again.state.cash, 0, "both slots bad: 0")


func test_another_schema_or_a_bad_state_is_refused() -> void:
	var good: Dictionary = {"schema": CampaignState.SCHEMA, "version": 1, "data": {"cash": 5}}
	assert_true(CampaignStore.accept(good) is Dictionary)
	var other: Dictionary = good.duplicate(true)
	other["schema"] = "gtai.progress/1"
	var newer: Dictionary = good.duplicate(true)
	newer["version"] = 2
	var bad: Dictionary = good.duplicate(true)
	bad["data"] = {"cash": -5}
	for refused: Dictionary in [other, newer, bad]:
		assert_true(CampaignStore.accept(refused) == null, str(refused))


func test_follow_sets_the_bank_to_the_runs_cash_and_never_adds() -> void:
	var wallet: Wallet = Wallet.new(bus, 1350)
	store.follow(bus, func() -> int: return wallet.cash)
	wallet.add(-200)
	assert_eq(store.state.cash, 1150)
	wallet.add(1350)
	assert_eq(store.state.cash, 2500)
	var other: Wallet = Wallet.new(bus, 0)
	other.add(40)
	assert_eq(store.state.cash, 2500, "another wallet on the bus writes the followed one's cash")
	store.unfollow()
	wallet.add(1)
	assert_eq(store.state.cash, 2500, "unfollowed: no more writes")
	var again: CampaignStore = CampaignStore.new(root)
	again.read()
	assert_eq(again.state.cash, 2500, "each change was flushed")
