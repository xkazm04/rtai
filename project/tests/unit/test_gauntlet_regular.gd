extends GutTest
## The composed roster is authoritative. A live-member scan misses delayed adds and cannot
## identify a boss block once the boss has fallen.

var _guard: TestStateGuard
var _session: GauntletSession
var _combat: GauntletCombat
var _waves: GauntletWaves
var _run: GauntletRun


func before_each() -> void:
	_guard = TestStateGuard.snapshot(get_tree())
	_run = GauntletRun.new()
	_run.seed = 7
	var picker: GauntletPilot = GauntletPilot.new()
	picker.configure(&"average", &"greedy", _run.seed)
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_session = GauntletSession.open_street(bus, data, _run, picker)
	_waves = GauntletWaves.attach(_session, _run, picker, 0)
	_combat = _session.stage.arena as GauntletCombat


func after_each() -> void:
	_session.close()
	_guard.restore(get_tree())


func _enter() -> void:
	_combat.rivet.pos = Vector2(_session.street.current().end_x() + 0.1, 0.0)
	_session.step()


func test_ordinary_street_gate_opens_and_closes_with_the_wave() -> void:
	assert_false(GauntletCombat.regular_wave(null))
	assert_false(GauntletCombat.regular_wave(_combat))
	_enter()
	assert_true(GauntletCombat.regular_wave(_combat))
	for member: Fighter in _combat.hostiles:
		_combat.damage(member, member.max_hp * 10, _combat.rivet.id, &"claw")
	_session.step()
	assert_false(GauntletCombat.regular_wave(_combat))


func test_war_machine_entire_roster_stays_out_even_when_only_adds_are_alive() -> void:
	_waves.composer().boss_rotation.clear()
	_run.wave = _waves.composer().boss_every - 1
	_enter()
	assert_true(_combat.wave_live)
	assert_false(GauntletCombat.regular_wave(_combat))
	var found: bool = false
	for member: Fighter in _combat.hostiles:
		if member.archetype == GauntletComposer.BOSS:
			_combat.damage(member, member.max_hp * 10, _combat.rivet.id, &"claw")
			found = true
	assert_true(found)
	_session.step()
	assert_true(_combat.wave_live)
	assert_false(GauntletCombat.regular_wave(_combat))


func test_delayed_named_boss_closes_an_overlapping_block_until_its_last_add() -> void:
	_enter()
	assert_true(GauntletCombat.regular_wave(_combat))
	_combat.note_roster(&"gauntlet", [&"patrol_cop", &"torque"])
	assert_false(GauntletCombat.regular_wave(_combat))
	_combat.note_roster(&"gauntlet", [&"robot_thug", &"lobber"])
	assert_false(GauntletCombat.regular_wave(_combat))
	_combat.wave_live = false
	_combat.note_roster(&"gauntlet", [&"winch", &"patrol_cop"])
	_combat.wave_live = true
	assert_true(GauntletCombat.regular_wave(_combat))


func test_non_gauntlet_sessions_and_named_variants_do_not_open_the_gate() -> void:
	_combat.note_roster(&"survival", [&"patrol_cop", &"robot_gunner"])
	_combat.wave_live = true
	assert_false(GauntletCombat.regular_wave(_combat))
	for id: StringName in [&"sergeant_mulroney", &"appliance_warden", &"war_machine"]:
		_combat.wave_live = false
		_combat.note_roster(&"gauntlet", [id, &"patrol_cop"])
		_combat.wave_live = true
		assert_false(GauntletCombat.regular_wave(_combat))
