extends GutTest
## Spends stick across a Retry (owner: a failure must not undo a phone payment): a pay settled
## live at tick T, then a death and a Retry from a checkpoint before T, is applied again on the
## resume tick (a "settled" entry in the recorded plan, RingsideResettle), so the Wallet and the
## bank stay lowered, no second intent_result goes out, and the retried run re-simulates and
## replays identically (quest 1's real session on the invented arena, a fake bridge socket).


## A socket that is always open and keeps the types it was asked to send.
class SentLog:
	extends RingsideClient
	var types: Array[String] = []

	func is_open() -> bool:
		return true

	func send(type: String, _body: Dictionary) -> bool:
		types.append(type)
		return true


var _cli: PackedStringArray
var _city: bool
var _opened: Array[Quest1Session] = []
var _data: DataStore
var _bus: EventBus
var _guard: TestStateGuard
var _campaign: Quest1Campaign
var _link: RingsideLink
var _fake: SentLog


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
	LaunchArgs.parse(["--ringside"])
	_data = autofree(DataStore.new())
	_bus = autofree(EventBus.new())
	var root: String = TestTmp.dir("quest1_retry").path_join("p%d" % Time.get_ticks_usec())
	_campaign = Quest1Campaign.new()
	_campaign.store = CampaignStore.new(root)
	var config: RingsideConfig = RingsideConfig.shipped()
	_link = autofree(RingsideLink.new())
	_link.setup(config, RingsideStore.new(root, config), _bus)
	_fake = SentLog.new("ws://127.0.0.1:1")
	_link.use_client(_fake)


func after_each() -> void:
	_link.events_map.unlisten()
	_link.store.flush()
	_campaign.store.unfollow()
	_campaign.store.flush()
	for session: Quest1Session in _opened:
		session.live.cursor_px = Callable()
		session.autosave = null
		session.stage.watch(null)
	_opened.clear()
	Quest1Session.on_city = _city
	LaunchArgs.parse(_cli)


## A session the player plays: in the tree (the link's live world), the bank following it.
func _live(s: Quest1Session) -> Quest1Session:
	_opened.append(s)
	autofree(s.world)
	add_child(s.world)
	s.world.set_process(false)  # the test steps the loop itself
	_campaign.attach(s, "")
	_link.session_started(s.ringside, s.world)
	return s


func _run(session: Quest1Session, ticks: int) -> void:
	for i: int in ticks:
		session.step()


func _keep(session: Quest1Session) -> Quest1Session:
	if session != null:
		_opened.append(session)
		autofree(session.world)
	return session


func _pay(env_id: String, amount: int) -> Dictionary:
	var body: Dictionary = {
		"intent_id": "int-" + env_id,
		"call_id": "c",
		"character_id": "don-fax",
		"verb": "pay",
		"args": {"amount": amount},
		"excerpt": "",
		"precheck": "pass"
	}
	return {"v": 1, "type": "intent", "id": env_id, "sent_at": "", "body": body}


## A bus nobody else listens to (a re-simulation the link and the bank must not hear).
func _other_bus() -> EventBus:
	return autofree(EventBus.new())


func _results() -> int:
	return _fake.types.count("intent_result")


## Start at 1350, a checkpoint at tick 30, a pay 200 settled live at tick 60, then a death.
func _spend_then_die() -> Checkpoint:
	_campaign.store.set_cash(1350)
	var a: Quest1Session = _live(_campaign.open(_bus, _data, ""))
	_run(a, 30)
	var before: Checkpoint = Checkpoint.from_json(JSON.stringify(a.checkpoint("before").to_dict()))
	_run(a, 30)
	_link.handle(_pay("live-1", 200))
	_run(a, 1)
	assert_eq(a.stage.wallet.cash, 1150)
	assert_eq(_results(), 1)
	a.system.runner._fail(&"test")
	return before


func test_a_retry_from_before_a_live_spend_keeps_it_and_the_bank_stays_lowered() -> void:
	var before: Checkpoint = _spend_then_die()
	var b: Quest1Session = _live(Quest1Session.resume(_bus, _data, before))
	assert_eq(b.stage.wallet.cash, 1350, "re-simulated to the checkpoint, before the spend")
	_run(b, 1)
	assert_eq(b.stage.wallet.cash, 1150, "the spend sticks")
	assert_eq(_campaign.store.state.cash, 1150, "the bank stays lowered")
	assert_eq(_results(), 1, "no second intent_result")
	var last: Dictionary = b.ringside.plan.back()
	assert_eq(str(last.kind), "settled")
	assert_eq(str(last.intent_id), "int-live-1")


func test_the_retried_run_resumes_and_replays_identically() -> void:
	var b: Quest1Session = _live(Quest1Session.resume(_bus, _data, _spend_then_die()))
	_run(b, 20)
	var cp: Checkpoint = Checkpoint.from_json(JSON.stringify(b.checkpoint("after").to_dict()))
	var c: Quest1Session = _keep(Quest1Session.resume(_other_bus(), _data, cp))
	assert_not_null(c, "a Continue of the retried run lands on its hash")
	var e: Quest1Session = _keep(Quest1Session.open(_other_bus(), _data))
	e.externals.load_checkpoint(cp)
	e.tape.preload_history(cp.input_ticks, cp.inputs, cp.tick)
	e.world.loop().start_recording()
	_run(e, cp.tick)
	assert_eq(e.world.loop().state_hash(), cp.state_hash)
	_run(e, 10)
	var tape: ReplayLog = e.world.loop().finish_recording()
	var path: String = TestTmp.dir("quest1_retry").path_join("retried.json")
	assert_eq(tape.save(path), OK)
	var loaded: ReplayLog = ReplayLog.load_file(path)
	var f: Quest1Session = _keep(Quest1Session.open(_other_bus(), _data))
	assert_eq(f.world.verify_replay(loaded), "", "the settled entry rides in the tape header")
	assert_eq(f.stage.wallet.cash, 1150)
	assert_eq(_results(), 1, "a replay sends nothing")
