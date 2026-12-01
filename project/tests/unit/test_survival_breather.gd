extends GutTest

var yard: SurvivalYard
var run: GauntletRun = GauntletRun.new()
var waves: SurvivalWaves


func _open(enabled: bool = true) -> void:
	run = GauntletRun.new()
	run.controls = &"wheel"
	var picker: GauntletPilot = GauntletPilot.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	yard = SurvivalYard.create(bus, data, run, picker)
	waves = SurvivalWaves.new(yard, enabled)
	@warning_ignore("return_value_discarded")
	GauntletWaves.attach(yard, run, picker, 3, waves)
	waves.manual_picks = true
	for tick: int in 120:
		yard.step()
	assert_eq(run.wave, 1)


func _clear_and_pick() -> void:
	for foe: Fighter in yard.stage.arena.hostiles:
		foe.hp = 0.0
	yard.step()
	assert_false(waves.pending.is_empty())
	assert_false(waves.resting())
	var choice: int = 0
	for i: int in waves.pending.size():
		if waves.draw.rows[waves.pending[i]]["ref"] != "regen":
			choice = i
			break
	assert_true(waves.choose(choice))


func after_each() -> void:
	yard.close()


func test_a_wounded_player_repairs_at_the_table_rate_until_the_deadline() -> void:
	_open()
	var arena: CombatArena = yard.stage.arena
	_clear_and_pick()
	arena.rivet.hp = 1.0
	arena.rivet.hurt_tick = -1000
	assert_true(waves.resting())
	for tick: int in 120:
		yard.step()
	assert_almost_eq(arena.rivet.hp, 21.0, 0.001)
	for tick: int in 420:
		yard.step()
	assert_eq(run.wave, 1)
	yard.step()
	assert_eq(run.wave, 2)
	assert_false(waves.resting())
	assert_almost_eq(arena.rivet.hp, 1.0 + 541.0 / 6.0, 0.001)


func test_full_health_starts_the_next_wave_after_the_short_minimum() -> void:
	_open()
	_clear_and_pick()
	yard.stage.arena.rivet.hp = yard.stage.arena.rivet.max_hp
	for tick: int in 90:
		yard.step()
	assert_eq(run.wave, 1)
	yard.step()
	assert_eq(run.wave, 2)


func test_breather_off_starts_the_next_wave_on_the_next_tick() -> void:
	_open(false)
	_clear_and_pick()
	assert_false(waves.resting())
	yard.step()
	assert_eq(run.wave, 2)
