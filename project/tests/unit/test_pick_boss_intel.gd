extends GutTest
## wk 02 CL-06: the pick screen names the next boss and rates weapon cards against its front,
## only with --boss-intel=on, only before boss waves.

var run: GauntletRun
var session: GauntletSession
var waves: GauntletWaves

var _guard: TestStateGuard  # 09 CH-04: the street installs the shipped InputMap


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	_guard.restore(get_tree())


func before_each() -> void:
	PickBossIntel.mode = &"on"
	DamageResist.mode = &"on"
	GauntletBoss.mode = &"off"  # the war machine's boss wave; the real boss has its own test
	run = GauntletRun.new()
	run.seed = 7
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var picker: GauntletPilot = GauntletPilot.new()
	session = GauntletSession.open_street(bus, data, run, picker)
	waves = GauntletWaves.attach(session, run, picker, 0)


func after_each() -> void:
	PickBossIntel.mode = &""
	DamageResist.mode = &""
	GauntletBoss.mode = &""
	session.close()


func test_banner_shows_exactly_before_boss_waves_five_ten_fifteen() -> void:
	var shown: Array[int] = []
	for next: int in range(1, 17):
		run.wave = next - 1
		if not PickBossIntel.text(PickBossIntel.boss(waves)).is_empty():
			shown.append(next)
	assert_eq(shown, [5, 10, 15] as Array[int])


func test_banner_is_off_by_default() -> void:
	PickBossIntel.mode = &"off"
	run.wave = 4
	assert_eq(PickBossIntel.boss(waves), &"")


func test_each_pip_equals_boss_intel_rate_and_stats_get_none() -> void:
	var boss: StringName = GauntletComposer.BOSS
	for id: StringName in waves.draw.rows:
		var row: Dictionary = waves.draw.rows[id]
		var read: int = PickBossIntel.read(boss, row)
		if str(row["kind"]) == "weapon":
			var ref: StringName = StringName(str(row["ref"]))
			assert_eq(read, BossIntel.rate(boss, ref, BossIntel.FRONT), String(id))
		else:
			assert_eq(read, PickBossIntel.NO_READ, String(id))


func test_war_machine_weak_types_front_and_rear() -> void:
	var boss: StringName = GauntletComposer.BOSS
	assert_eq(BossIntel.weak_types(boss, BossIntel.FRONT), [&"rend"] as Array[StringName])
	var rear: Array[StringName] = [&"slash", &"rend", &"blunt", &"electric", &"plasma", &"blast"]
	assert_eq(BossIntel.weak_types(boss, BossIntel.REAR), rear)


func test_pick_view_puts_the_banner_and_pips_up_before_wave_five() -> void:
	var view: GauntletPickView = GauntletPickView.new()
	view.waves = waves
	add_child(view)
	run.wave = 4
	var hand: Array[StringName] = [&"weapon_chainsaw", &"stat_damage_10", &"weapon_pistol"]
	view._present(hand)
	assert_true(view._intel.visible)
	assert_string_contains(view._intel.text, "War")
	var cards: Array[Node] = view._cards.get_children()
	var reads: Array[int] = []
	for card: Node in cards:
		reads.append((card as GauntletPickCard).intel_read)
	assert_eq(reads, [TypeHint.EFFECTIVE, PickBossIntel.NO_READ, TypeHint.NORMAL] as Array[int])
	run.wave = 2
	view._present(hand)
	assert_false(view._intel.visible)
	view.free()


func test_next_kinds_previews_the_coming_wave_without_spawning_it() -> void:
	run.wave = 4
	var kinds: Array[StringName] = BossIntel.next_kinds(waves)
	assert_eq(kinds[0], GauntletComposer.BOSS)
	var roster: Array[StringName] = waves.composer().compose(5)
	for id: StringName in roster:
		assert_has(kinds, id)
	assert_eq(session.stage.arena.hostiles.size(), 0, "nothing spawned")
	assert_eq(BossIntel.next_kinds(null), [] as Array[StringName])


func test_the_real_boss_wave_is_named_by_its_bar_name() -> void:
	GauntletBoss.mode = &"on"
	var picker: GauntletPilot = GauntletPilot.new()
	var real: GauntletWaves = GauntletWaves.attach(session, run, picker, 0)
	run.wave = 4
	var boss: StringName = PickBossIntel.boss(real)
	assert_eq(boss, &"torque")
	assert_string_contains(PickBossIntel.text(boss), "TORQUE")
