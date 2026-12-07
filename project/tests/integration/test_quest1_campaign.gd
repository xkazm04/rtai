extends GutTest
## Money between runs on quest 1's real session (the invented arena, for speed): the bank
## (CampaignStore, opted in on a TestTmp.dir root) mirrors the Wallet and seeds the next Start;
## the run's starting cash rides in the tape header and the checkpoint (`start_cash`), so a
## --replay and a Continue re-simulate it with an empty bank; a run that starts at 0 writes the
## same tape and checkpoint as before; only a real session (or a test's own store) has a bank.

var _cli: PackedStringArray
var _city: bool
var _opened: Array[Quest1Session] = []
var _data: DataStore
var _guard: TestStateGuard
var _campaign: Quest1Campaign


## Quest1Session installs the player's InputMap actions: put the baseline back afterwards.
func before_all() -> void:
	_guard = TestStateGuard.snapshot()


func after_all() -> void:
	_guard.restore()


func before_each() -> void:
	_cli = PackedStringArray()
	for flag: String in LaunchArgs.known():
		if LaunchArgs.has(flag):
			@warning_ignore("return_value_discarded")
			_cli.append(flag + "=" + LaunchArgs.value(flag))
	_city = Quest1Session.on_city
	Quest1Session.on_city = false
	LaunchArgs.parse([])
	_data = autofree(DataStore.new())
	_campaign = Quest1Campaign.new()
	var root: String = TestTmp.dir("quest1_campaign").path_join("p%d" % Time.get_ticks_usec())
	_campaign.store = CampaignStore.new(root)


func after_each() -> void:
	_campaign.store.unfollow()
	_campaign.store.flush()
	for session: Quest1Session in _opened:
		session.live.cursor_px = Callable()
		session.autosave = null
		session.stage.watch(null)
	_opened.clear()
	Quest1Session.on_city = _city
	LaunchArgs.parse(_cli)


func _keep(session: Quest1Session) -> Quest1Session:
	if session != null:
		_opened.append(session)
		autofree(session.world)
	return session


func _bus() -> EventBus:
	return autofree(EventBus.new())


## Start through the campaign (the bank seeds the Wallet), the bank following it.
func _start() -> Quest1Session:
	var s: Quest1Session = _keep(_campaign.open(_bus(), _data, ""))
	_campaign.attach(s, "")
	return s


func _run(session: Quest1Session, ticks: int) -> void:
	for i: int in ticks:
		session.step()


func test_a_paid_run_with_one_death_banks_1350_and_the_next_start_opens_with_it() -> void:
	var s: Quest1Session = _start()
	assert_eq(s.stage.wallet.cash, 0, "an empty bank starts at 0, as before")
	_run(s, 10)
	s.stage.deaths = 1
	s.system.runner._succeed()  # the contract pays: 1500 less one tape bill
	assert_true(s.paid())
	assert_eq(s.port.paid_amount, 1350)
	assert_eq(_campaign.store.state.cash, 1350)
	var again: CampaignStore = CampaignStore.new(_campaign.store.slots.root.get_base_dir())
	again.read()
	assert_eq(again.state.cash, 1350, "banked on disk")
	var next: Quest1Session = _start()
	assert_eq(next.stage.wallet.cash, 1350, "the next Start's wallet")
	assert_eq(next.externals.start_cash, 1350)


func test_a_paid_run_is_paid_even_when_it_spent_more_than_the_payout() -> void:
	_campaign.store.set_cash(5000)
	var s: Quest1Session = _start()
	s.stage.wallet.add(-2000)
	s.system.runner._succeed()
	assert_true(s.paid(), "4500 < 5000 at the end, but the payout landed")
	assert_eq(_campaign.store.state.cash, 4500)


func test_a_pay_at_session_start_sticks_in_the_bank_when_the_run_fails() -> void:
	LaunchArgs.parse(["--ringside"])
	_campaign.store.set_cash(1350)
	var s: Quest1Session = _start()
	assert_not_null(s.ringside)
	s.ringside.schedule_intent("int-pay", "pay", {"amount": 200})
	_run(s, 1)
	assert_eq(s.ringside.outcomes.size(), 1)
	var accepted: bool = s.ringside.outcomes[0].accepted
	assert_true(accepted)
	assert_eq(_campaign.store.state.cash, 1150)
	s.system.runner._fail(&"test")
	_run(s, 5)
	assert_true(s.failed())
	assert_eq(_campaign.store.state.cash, 1150, "spends stick, no payout")
	assert_eq(_start().stage.wallet.cash, 1150)


func test_a_tape_started_at_1350_replays_with_an_empty_bank() -> void:
	_campaign.store.set_cash(1350)
	var s: Quest1Session = _start()
	s.world.loop().start_recording()
	_run(s, 90)
	var tape: ReplayLog = s.world.loop().finish_recording()
	var path: String = TestTmp.dir("quest1_campaign").path_join("tape.json")
	assert_eq(tape.save(path), OK)
	var loaded: ReplayLog = ReplayLog.load_file(path)
	var header: Dictionary = loaded.get_meta(&"record_options", {})
	assert_eq(Quest1Externals.start_cash_of(header), 1350)
	var again: Quest1Session = _keep(Quest1Session.open(_bus(), _data, loaded.master_seed))
	assert_eq(again.world.verify_replay(loaded), "", "no bank read: the tape says 1350")
	assert_eq(again.stage.wallet.cash, 1350)


func test_a_checkpoint_started_at_1350_resumes_with_an_empty_bank() -> void:
	_campaign.store.set_cash(1350)
	var s: Quest1Session = _start()
	_run(s, 120)
	var cp: Checkpoint = s.checkpoint("test")
	assert_eq(cp.start_cash, 1350)
	var read: Checkpoint = Checkpoint.from_json(JSON.stringify(cp.to_dict()))
	assert_eq(read.start_cash, 1350)
	var back: Quest1Session = _keep(Quest1Session.resume(_bus(), _data, read))
	assert_not_null(back, "re-simulated to the checkpoint's hash")
	assert_eq(back.stage.wallet.cash, 1350)
	read.start_cash = 0
	assert_null(Quest1Session.resume(_bus(), _data, read), "the starting cash is in the state")


func test_a_run_from_zero_writes_no_start_cash_and_hashes_as_before() -> void:
	var plain: Quest1Session = _keep(Quest1Session.open(_bus(), _data))
	var banked: Quest1Session = _start()
	plain.world.loop().start_recording()
	_run(plain, 60)
	_run(banked, 60)
	assert_eq(banked.world.loop().state_hash(), plain.world.loop().state_hash())
	assert_false(plain.world.loop().finish_recording().to_dict().has("start_cash"))
	assert_false(banked.checkpoint("x").to_dict().has("start_cash"))


func test_only_a_real_session_has_a_bank() -> void:
	var game: Quest1Campaign = Quest1Campaign.new()
	assert_null(game._bank(""), "save_path empty (tests): no bank")
	LaunchArgs.parse(["--replay=x.json"])
	assert_null(game._bank(Checkpoint.DEFAULT_PATH), "--replay: no bank")
	LaunchArgs.parse([])
	var previous: String = Save.slots().root
	var root: String = TestTmp.dir("quest1_campaign_real").path_join("p%d" % Time.get_ticks_usec())
	Save.use_root(root)
	var bank: CampaignStore = game._bank(Checkpoint.DEFAULT_PATH)
	Save.use_root(previous)
	assert_not_null(bank)
	assert_true(bank.slots.root.begins_with(root), "under the save profile")
	var s: Quest1Session = _keep(game.open(_bus(), _data, ""))
	assert_eq(s.stage.wallet.cash, 0)
