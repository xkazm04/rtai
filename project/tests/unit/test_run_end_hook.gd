extends GutTest
## wk 02 CL-14: exactly one run_ended per waves run with mode, wave and cause; campaign unlocks
## persist through the progress store.

var run: GauntletRun
var session: GauntletSession
var waves: GauntletWaves
var hook: RunEndHook
var ended: Array = []

var _guard: TestStateGuard  # 09 CH-04: the street installs the shipped InputMap


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	_guard.restore(get_tree())


func before_each() -> void:
	run = GauntletRun.new()
	run.seed = 7
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var picker: GauntletPilot = GauntletPilot.new()
	session = GauntletSession.open_street(bus, data, run, picker)
	waves = GauntletWaves.attach(session, run, picker, 1)
	hook = RunEndHook.attach(session, waves, run)
	ended = []
	@warning_ignore("return_value_discarded")
	bus.run_ended.connect(
		func(m: StringName, w: int, c: StringName) -> void: ended.append([m, w, c])
	)


func after_each() -> void:
	session.close()


func _enter() -> void:
	session.stage.arena.rivet.pos = Vector2(session.street.current().end_x() + 0.1, 0)
	session.step()


func test_a_cleared_limit_emits_one_limit() -> void:
	_enter()
	var arena: CombatArena = session.stage.arena
	for foe: Fighter in arena.hostiles:
		arena.damage(foe, foe.max_hp * 10, arena.rivet.id, &"claw")
	for i: int in 5:
		session.step()
	assert_true(waves.done)
	assert_eq(ended, [[&"gauntlet", 1, &"limit"]])


func test_a_death_emits_one_death_at_the_death_wave() -> void:
	_enter()
	session.stage.arena.rivet.hp = 0.0
	for i: int in 5:
		session.step()
	assert_eq(ended, [[&"gauntlet", 1, &"death"]])


func test_quit_mid_run_emits_quit_once_and_nothing_after() -> void:
	_enter()
	hook.end(&"quit")
	hook.end(&"quit")
	session.stage.arena.rivet.hp = 0.0
	session.step()
	assert_eq(ended, [[&"gauntlet", 1, &"quit"]])


func test_campaign_unlocks_persist_through_the_store() -> void:
	var root: String = SaveKit.scratch().path_join("unlocks_profile")
	SaveKit.wipe(root)
	Save.use_root(root)
	assert_false(Unlocks.has("weapon:pistol"))
	assert_true(Unlocks.grant(["weapon:pistol", "giver:don"]))
	Save.use_root(root)  # a fresh store reads the file back
	assert_true(Unlocks.has("weapon:pistol"))
	assert_true(Unlocks.has("giver:don"))
	assert_false(Unlocks.has("safehouse:toner"))
	Save.use_root(Save.DEFAULT_ROOT)
	SaveKit.wipe(root)
