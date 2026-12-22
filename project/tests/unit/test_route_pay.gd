extends GutTest
## n43 run: what a block pays reaches the player at its clear: the next hand, a second card, scrap.

var run: GauntletRun
var session: GauntletSession
var waves: RouteWaves
var _guard: TestStateGuard


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	_guard.restore(get_tree())


func before_each() -> void:
	RouteTable.mode = &"on"
	run = GauntletRun.new()
	run.seed = 7
	var picker: GauntletPilot = GauntletPilot.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	session = GauntletSession.open_street(bus, data, run, picker)
	waves = GauntletWaves.attach(session, run, picker, 0) as RouteWaves


func after_each() -> void:
	RouteTable.mode = &""
	session.close()


func _enter() -> void:
	session.stage.arena.rivet.pos = Vector2(session.street.current().end_x() + 0.1, 0)
	session.step()


func _fell_all() -> void:
	var arena: CombatArena = session.stage.arena
	for i: int in 40:
		for foe: Fighter in arena.hostiles.duplicate():
			if foe.alive():
				arena.damage(foe, foe.max_hp * 10, arena.rivet.id, &"claw")
		session.step()
		if waves.live_wave_count() == 0:
			return


func test_the_pay_steers_the_next_hand() -> void:
	waves.manual_picks = true
	_enter()
	waves.here.reward = waves.map.table.rewards[&"arms"]
	_fell_all()
	for id: StringName in waves.pending:
		assert_eq(str(waves.draw.rows[id]["kind"]), "weapon")


func test_a_second_card_is_a_gift() -> void:
	waves.manual_picks = true
	_enter()
	waves.here.reward = waves.map.table.rewards[&"second_card"]
	_fell_all()
	var hand: int = waves.pending.size()
	assert_true(waves.choose(0))
	assert_eq(waves.pending.size(), hand - 1)
	assert_true(waves.ways.is_empty())
	assert_true(waves.choose(0))
	assert_true(waves.pending.is_empty())
	assert_eq(waves.ways.size(), 3)


func test_scrap_comes_from_the_road_alone() -> void:
	waves.manual_picks = true
	_enter()
	waves.here.reward = waves.map.table.rewards[&"scrap_large"]
	_fell_all()
	assert_eq(run.purse.earned, 45)
	assert_true(waves.spend.can_buy_extra(run.purse, waves.pending.size()), "one more card")


func test_the_run_end_card_names_the_road() -> void:
	assert_true(RouteSummary.rows({}).is_empty())
	var road: Array = [
		{"place": "crosswalk", "risk": 4, "won": true},
		{"place": "underpass", "risk": 5, "won": false},
		{"place": "alley_neck", "risk": 1, "won": true},
		{"place": "alley_neck", "risk": 2},
	]
	var lines: Array = RouteSummary.rows({"route": road})
	assert_eq(lines, ["Road: 2 of 4 goals met", "Loudest block won: Crossing, risk 4"])
