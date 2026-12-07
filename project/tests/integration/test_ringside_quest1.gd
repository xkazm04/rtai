extends GutTest
## --ringside on quest 1's real session (the invented arena, for speed): an intent applied on a
## tick boundary rides in the tape header and the checkpoint, so a replay (SIM-05) and a Continue
## re-simulate to the same state; with the flag off the session builds no applier, and an idle
## applier leaves the state hash as it was; an intent arriving mid-run is settled live.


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
var _guard: TestStateGuard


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
	LaunchArgs.parse(["--ringside"])
	_data = autofree(DataStore.new())


func after_each() -> void:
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


## A session on its own bus (one session's listeners never hear another's world).
func _open(seed: int = Quest1Session.MASTER_SEED) -> Quest1Session:
	return _keep(Quest1Session.open(_bus(), _data, seed))


func _bus() -> EventBus:
	return autofree(EventBus.new())


func _run(session: Quest1Session, ticks: int) -> void:
	for i: int in ticks:
		session.step()


func test_a_recorded_intent_replays_identically_from_the_saved_tape() -> void:
	var s: Quest1Session = _open()
	assert_not_null(s.ringside)
	s.world.loop().start_recording()
	_run(s, 30)
	var before: int = s.stage.heat.level
	s.ringside.schedule_intent("int-1", "snitch", {"who": "patch"})
	_run(s, 90)
	assert_eq(s.ringside.outcomes.size(), 1)
	var accepted: bool = s.ringside.outcomes[0].accepted
	assert_true(accepted)
	assert_gt(s.stage.heat.level + 1, before, "heat rose (it may drain later)")
	var tape: ReplayLog = s.world.loop().finish_recording()
	var path: String = TestTmp.dir("ringside_quest1").path_join("tape.json")
	assert_eq(tape.save(path), OK)
	var loaded: ReplayLog = ReplayLog.load_file(path)
	var again: Quest1Session = _open(loaded.master_seed)
	assert_eq(again.world.verify_replay(loaded), "")
	assert_eq(again.ringside.outcomes.size(), 1)


func test_a_checkpoint_with_the_plan_resumes_and_one_without_it_is_refused() -> void:
	var s: Quest1Session = _open()
	_run(s, 20)
	s.ringside.schedule_intent("int-2", "snitch", {"who": "dock-guard"})
	_run(s, 100)
	var cp: Checkpoint = s.checkpoint("test")
	assert_eq(cp.externals.size(), 1)
	var read: Checkpoint = Checkpoint.from_json(JSON.stringify(cp.to_dict()))
	var back: Quest1Session = _keep(Quest1Session.resume(_bus(), _data, read))
	assert_not_null(back, "re-simulated to the checkpoint's hash")
	read.externals.clear()
	assert_null(Quest1Session.resume(_bus(), _data, read), "the intent is part of the state")


func test_flag_off_builds_no_applier_and_an_idle_one_changes_no_hash() -> void:
	var on: Quest1Session = _open()
	assert_not_null(on.ringside)
	_run(on, 60)
	var on_hash: String = on.world.loop().state_hash()
	LaunchArgs.parse([])
	var off: Quest1Session = _open()
	assert_null(off.ringside)
	_run(off, 60)
	assert_eq(off.world.loop().state_hash(), on_hash)
	assert_false(off.checkpoint("x").to_dict().has("externals"))


func test_an_intent_mid_run_is_settled_live_and_the_tape_replays_identically() -> void:
	var s: Quest1Session = _open()
	s.externals.seed_cash(500)
	add_child(s.world)
	s.world.set_process(false)  # this test steps the loop itself
	var root: String = TestTmp.dir("ringside_quest1").path_join("p%d" % Time.get_ticks_usec())
	var config: RingsideConfig = RingsideConfig.shipped()
	var link: RingsideLink = autofree(RingsideLink.new())
	link.setup(config, RingsideStore.new(root, config), s.stage.events())
	var fake: SentLog = SentLog.new("ws://127.0.0.1:1")
	link.use_client(fake)
	link.session_started(s.ringside, s.world)
	s.world.loop().start_recording()
	_run(s, 45)
	link.handle(_pay_envelope("live-1", 200))
	assert_eq(link.store.pending.size(), 0, "settled in this session, not the next")
	_run(s, 1)
	assert_eq(s.stage.wallet.cash, 300)
	assert_true(fake.types.has("intent_result"), "answered right after")
	_run(s, 60)
	var tape: ReplayLog = s.world.loop().finish_recording()
	var externals: Array = tape.to_dict().get(RingsideApplier.OPTION_KEY, [])
	assert_eq(externals.size(), 1, "the intent is recorded in the tape header")
	var path: String = TestTmp.dir("ringside_quest1").path_join("live.json")
	assert_eq(tape.save(path), OK)
	var loaded: ReplayLog = ReplayLog.load_file(path)
	var again: Quest1Session = _open(loaded.master_seed)
	assert_eq(again.world.verify_replay(loaded), "")
	assert_eq(again.stage.wallet.cash, 300)
	link.events_map.unlisten()
	link.store.flush()
	remove_child(s.world)


func _pay_envelope(env_id: String, amount: int) -> Dictionary:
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
