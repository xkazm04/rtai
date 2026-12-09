extends GutTest
## --gauntlet-boss: the gauntlet's boss wave fields a real boss through BossHook.

var run: GauntletRun
var session: GauntletSession
var waves: GauntletWaves
var _guard: TestStateGuard  # the street installs the shipped InputMap


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	_guard.restore(get_tree())


func before_each() -> void:
	GauntletBoss.mode = &"on"
	run = GauntletRun.new()
	run.seed = 7
	var picker: GauntletPilot = GauntletPilot.new()
	picker.configure(&"average", &"greedy", run.seed)
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	session = GauntletSession.open_street(bus, data, run, picker)
	waves = GauntletWaves.attach(session, run, picker, 0)


func after_each() -> void:
	GauntletBoss.mode = &""
	session.close()


func test_the_boss_wave_names_the_real_boss_and_other_waves_do_not() -> void:
	var composer: GauntletComposer = waves.composer()
	assert_eq(composer.compose(5)[0], &"torque")
	assert_eq(composer.compose(10)[0], &"torque")
	assert_false(composer.compose(4).has(&"torque"))
	assert_eq(BossIntel.next_boss(composer, 5), &"torque")
	assert_eq(composer.scoring_tiers()[&"torque"], composer.tiers[GauntletComposer.BOSS])


func test_off_restores_the_war_machine_wave() -> void:
	GauntletBoss.mode = &"off"
	var picker: GauntletPilot = GauntletPilot.new()
	var again: GauntletWaves = GauntletWaves.attach(session, run, picker, 0)
	assert_null(again.bosses)
	assert_eq(again.composer().compose(5)[0], GauntletComposer.BOSS)


func test_mount_puts_a_braining_boss_ahead_of_rivet_inside_the_street() -> void:
	var arena: CombatArena = session.stage.arena
	var hook: BossHook = waves.bosses.mount(session.stage, session.world.context().rng, &"torque")
	assert_true(hook.embedded)
	assert_not_null(hook.fight.brain)
	assert_true(arena.hostiles.has(hook.fight.body))
	assert_true(session.stage.hooks.has(hook))
	assert_gt(hook.fight.body.pos.x, arena.rivet.pos.x)
	assert_true(hook.bounds.has_point(hook.fight.body.pos))
	for i: int in 120:
		session.step()
	assert_true(hook.bounds.has_point(arena.rivet.pos), "Rivet stays on the street")
	assert_true(hook.bounds.grow(0.01).has_point(hook.fight.body.pos))


func test_the_wave_clears_when_the_boss_falls() -> void:
	var arena: CombatArena = session.stage.arena
	var hook: BossHook = waves.bosses.mount(session.stage, session.world.context().rng, &"torque")
	var wave: GauntletLiveWave = GauntletLiveWave.new([&"torque"], 1)
	wave.members.append(hook.fight.body)
	assert_false(wave.cleared())
	arena.damage(hook.fight.body, 99999.0, arena.rivet.id, &"claw")
	for i: int in 3:
		session.step()
	assert_true(hook.fight.hp_frac() <= 0.0 or not hook.fight.body.alive())
	assert_true(wave.cleared())
