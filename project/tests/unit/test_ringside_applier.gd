extends GutTest
## RingsideApplier (features/ringside): intents land on their tick, outcomes are judged on real
## state, the plan rides in the tape header and the checkpoint (SIM-05), and with the flag off
## nothing is built.

var bus: EventBus
var data: DataStore
var state: RingsideState
var loop: SimLoop
var ctx: WorldContext
var applier: RingsideApplier
var heard: Array[Dictionary] = []
var _cli: PackedStringArray


func before_each() -> void:
	_cli = PackedStringArray()
	for flag: String in LaunchArgs.known():
		if LaunchArgs.has(flag):
			@warning_ignore("return_value_discarded")
			_cli.append(flag + "=" + LaunchArgs.value(flag))
	bus = autofree(EventBus.new())
	data = autofree(DataStore.new())
	state = RingsideState.of(Wallet.new(bus, 300), HeatMeter.new(bus), PayphoneRouter.new(), null)
	ctx = World.build_context(bus, data, 7)
	loop = SimLoop.new(ctx)
	applier = RingsideApplier.new(state, RingsideConfig.shipped())
	applier.setup(ctx)
	loop.add_system(applier)
	applier.bind_loop(loop)
	heard.clear()
	@warning_ignore("return_value_discarded")
	applier.applied.connect(func(o: Dictionary) -> void: heard.append(o))


func after_each() -> void:
	LaunchArgs.parse(_cli)


func _steps(n: int) -> void:
	for i: int in n:
		loop.step()


func test_an_intent_lands_on_the_tick_it_was_scheduled_for() -> void:
	_steps(5)
	applier.schedule_intent("int-1", "pay", {"amount": 100.0})
	assert_eq(state.cash(), 300, "nothing before the tick runs")
	_steps(1)
	assert_eq(state.cash(), 200)
	assert_eq(heard.size(), 1)
	var o: Dictionary = heard[0]
	var accepted: bool = o.accepted
	var tick: int = o.tick
	assert_eq(str(o.intent_id), "int-1")
	assert_true(accepted)
	assert_eq(str(o.reason), "accepted")
	assert_eq(tick, 5)
	var facts: Array = o.new_facts
	assert_eq(facts.size(), 1)


func test_a_rejected_intent_changes_nothing_and_says_why() -> void:
	applier.schedule_intent("int-2", "pay", {"amount": 301})
	applier.schedule_intent("int-3", "snitch", {"who": "nobody"})
	applier.schedule_intent("int-4", "pay", {"amount": "lots"})
	_steps(1)
	assert_eq(state.cash(), 300)
	assert_eq(
		heard.map(func(o: Dictionary) -> String: return o.reason),
		["not_enough_cash", "unknown_target", "bad_args"]
	)
	assert_false(heard.any(func(o: Dictionary) -> bool: return o.accepted))


func test_a_hold_entry_holds_and_releases_the_router() -> void:
	applier.schedule_hold(true)
	_steps(1)
	assert_true(state.router.held)
	applier.schedule_hold(false)
	_steps(1)
	assert_false(state.router.held)
	assert_eq(heard.size(), 0, "holds are not intents")


func test_the_plan_rides_in_the_tape_header_and_survives_a_save() -> void:
	loop.start_recording()
	_steps(3)
	applier.schedule_intent("int-5", "snitch", {"who": "patch"})
	_steps(3)
	var tape: ReplayLog = loop.finish_recording()
	var path: String = TestTmp.dir("ringside_applier").path_join("tape.json")
	assert_eq(tape.save(path), OK)
	var loaded: ReplayLog = ReplayLog.load_file(path)
	var options: Dictionary = loaded.get_meta(&"record_options", {})
	var externals: Array = options.get("externals", [])
	assert_eq(externals.size(), 1)
	assert_eq(RingsideApplier.normalise_entry(externals[0]), applier.plan[0])


func test_a_replay_loads_the_recorded_plan_and_reaches_the_same_hash() -> void:
	state.heat.set_level(2)
	loop.start_recording()
	_steps(2)
	applier.schedule_intent("int-6", "cool_off", {"amount": 100})
	_steps(70)
	var tape: ReplayLog = loop.finish_recording()
	var again: Array = _fresh()
	var again_loop: SimLoop = again[0]
	var again_state: RingsideState = again[1]
	again_state.heat.set_level(2)
	var replayed: ReplayLog = again_loop.replay(tape)
	assert_eq(tape.first_divergence(replayed), "")
	assert_eq(again_state.cash(), state.cash())
	assert_eq(again_state.wanted(), 1)


func test_a_tape_without_the_plan_diverges() -> void:
	loop.start_recording()
	applier.schedule_intent("int-7", "pay", {"amount": 50})
	_steps(70)
	var tape: ReplayLog = loop.finish_recording()
	tape.set_meta(&"record_options", {})
	var again: Array = _fresh()
	var again_loop: SimLoop = again[0]
	assert_ne(tape.first_divergence(again_loop.replay(tape)), "")


func test_an_idle_applier_adds_nothing_to_the_state_hash() -> void:
	var with_applier: String = loop.state_hash()
	var bare: SimLoop = SimLoop.new(World.build_context(bus, data, 7))
	assert_eq(bare.state_hash(), with_applier)


func test_the_checkpoint_carries_the_plan_only_when_there_is_one() -> void:
	var cp: Checkpoint = Checkpoint.new()
	cp.quest = "collect-call"
	cp.tick = 10
	cp.state_hash = "a".repeat(64)
	assert_false(cp.to_dict().has("externals"))
	applier.schedule_intent("int-8", "tip", {"amount": 5})
	cp.externals = applier.plan_dicts()
	var back: Checkpoint = Checkpoint.from_json(JSON.stringify(cp.to_dict()))
	assert_eq(back.externals.size(), 1)
	assert_eq(RingsideApplier.normalise_entry(back.externals[0]), applier.plan[0])


func test_flag_off_builds_nothing_and_flag_on_registers_one_system() -> void:
	var added: Array[WorldSystem] = []
	var add: Callable = func(s: WorldSystem) -> void: added.append(s)
	LaunchArgs.parse([])
	assert_null(RingsideApplier.mount(add, loop, state))
	assert_null(RingsideLink.mount(self, bus, TestTmp.dir("ringside_flag")))
	LaunchArgs.parse(["--ringside=off"])
	assert_null(RingsideApplier.mount(add, loop, state))
	assert_eq(added.size(), 0)
	LaunchArgs.parse(["--ringside"])
	assert_not_null(RingsideApplier.mount(add, loop, state))
	assert_eq(added.size(), 1)
	LaunchArgs.parse(["--ringside", "--replay=x.json"])
	assert_null(RingsideLink.mount(self, bus, TestTmp.dir("ringside_flag")), "no link on a replay")


## [loop, state]: a second world like before_each's, for a replay.
func _fresh() -> Array:
	var s: RingsideState = RingsideState.of(
		Wallet.new(bus, 300), HeatMeter.new(bus), PayphoneRouter.new(), null
	)
	var c: WorldContext = World.build_context(bus, data, 7)
	var l: SimLoop = SimLoop.new(c)
	var a: RingsideApplier = RingsideApplier.new(s, RingsideConfig.shipped())
	a.setup(c)
	l.add_system(a)
	a.bind_loop(l)
	return [l, s]
