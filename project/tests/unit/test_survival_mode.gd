extends GutTest
## wk 02 CL-08: survival is its own mode in events, in the run schema, and in its composer rules.

const Entry = preload("res://dev/survival/survival.gd")

var yard: SurvivalYard
var run: GauntletRun
var waves: GauntletWaves
var bus: EventBus
var started: Array = []

var _guard: TestStateGuard  # 09 CH-04: the street installs the shipped InputMap


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	_guard.restore(get_tree())


func before_each() -> void:
	run = GauntletRun.new()
	run.controls = &"wheel"
	run.seed = 7
	var picker: GauntletPilot = GauntletPilot.new()
	bus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	started = []
	@warning_ignore("return_value_discarded")
	bus.wave_started.connect(func(e: StringName, w: int) -> void: started.append([e, w]))
	yard = SurvivalYard.create(bus, data, run, picker)
	waves = GauntletWaves.attach(yard, run, picker, 2, SurvivalWaves.new(yard))


func after_each() -> void:
	if yard != null:
		yard.close()


func _clear_wave(from_tick: int) -> int:
	var tick: int = from_tick
	while waves.live_wave_count() == 0 and tick < from_tick + 600:
		yard.step()
		tick += 1
	for i: int in 120:
		yard.step()
	for foe: Fighter in yard.stage.arena.hostiles:
		yard.stage.arena.damage(foe, foe.max_hp * 10, yard.stage.arena.rivet.id, &"claw")
	yard.step()
	return tick + 121


func test_waves_announce_as_survival() -> void:
	assert_eq(waves.encounter, &"survival")
	for i: int in 240:
		yard.step()
	assert_gt(started.size(), 0)
	var first: Array = started[0]
	assert_eq(first, [&"survival", 1])


func test_a_two_wave_survival_result_matches_the_strict_run_schema() -> void:
	var tick: int = _clear_wave(0)
	@warning_ignore("return_value_discarded")
	_clear_wave(tick)
	assert_eq(run.wave, 2)
	var entry: Entry = Entry.new()
	entry.run = run
	entry.session = yard
	entry.waves = waves
	var path: String = TestTmp.dir("survival_mode").path_join("result.json")
	var written: bool = _write(entry, path)
	entry.session = null
	entry.free()
	assert_true(written)
	var schema: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/schemas/gauntlet_run.schema.json")
	)
	var result: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var mode: String = result["mode"]
	assert_eq(mode, "survival")
	_check_object(result, schema)
	var wave_spec: Dictionary = schema["$defs"]["wave"]
	for wave: Dictionary in result["waves"]:
		_check_object(wave, wave_spec)


func _write(entry: Entry, path: String) -> bool:
	entry._path = path
	return entry._write_result()


func _check_object(value: Dictionary, definition: Dictionary) -> void:
	var required: Array = definition["required"]
	var allowed: Dictionary = definition["properties"]
	for key: String in required:
		assert_true(value.has(key), "required field %s" % key)
	for key: String in value:
		assert_true(allowed.has(key), "unknown field %s" % key)


func test_composer_overrides_change_only_the_named_keys() -> void:
	var rules: DataTable = DataTable.open("res://data/tables/gauntlet.json", GauntletStreet.SCHEMA)
	var before: GauntletComposer = GauntletComposer.new(RngRegistry.new(7), rules, _rows())
	SurvivalYard.apply_overrides(rules, {"budget": {"base": 100}, "boss_every": 7})
	var after: GauntletComposer = GauntletComposer.new(RngRegistry.new(7), rules, _rows())
	assert_eq(before.budget(1), 196)
	assert_eq(after.budget(1), 116, "base 100 + per_wave 16 kept")
	assert_eq(after.boss_every, 7)
	assert_eq(after.unlocks, before.unlocks)
	SurvivalYard.apply_overrides(rules, {})
	assert_eq(GauntletComposer.new(RngRegistry.new(7), rules, _rows()).budget(1), 116)


func _rows() -> Array:
	var roster: DataTable = DataTable.open(EnemyRoster.TABLE, EnemyRoster.SCHEMA)
	return roster.array(roster.raw, "archetypes")
