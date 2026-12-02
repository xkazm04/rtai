extends GutTest
## wk 02 CL-10: re-roll and second card at the rest, paid from the run's scrap.

var run: GauntletRun
var session: GauntletSession
var waves: GauntletWaves

var _guard: TestStateGuard  # 09 CH-04: the street installs the shipped InputMap


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	_guard.restore(get_tree())


func before_each() -> void:
	RunPurse.mode = &"on"
	run = GauntletRun.new()
	run.seed = 7
	var picker: GauntletPilot = GauntletPilot.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	session = GauntletSession.open_street(bus, data, run, picker)
	waves = GauntletWaves.attach(session, run, picker, 3)
	waves.manual_picks = true


func after_each() -> void:
	RunPurse.mode = &""
	session.close()


func _clear_wave() -> void:
	var arena: CombatArena = session.stage.arena
	arena.rivet.pos = Vector2(session.street.current().end_x() + 0.1, 0)
	session.step()
	for foe: Fighter in arena.hostiles:
		arena.damage(foe, foe.max_hp * 10, arena.rivet.id, &"claw")
	session.step()


func test_reroll_price_escalates_per_offer_and_is_refused_when_unaffordable() -> void:
	var spend: RestSpend = RestSpend.new()
	var purse: RunPurse = run.purse
	assert_eq(spend.reroll_price(purse), 15)
	assert_false(spend.charge_reroll(purse))
	purse.add(40, &"test")
	assert_true(spend.charge_reroll(purse))
	assert_eq(spend.reroll_price(purse), 20)
	assert_true(spend.charge_reroll(purse))
	assert_eq(purse.left(), 5)
	assert_false(spend.charge_reroll(purse))
	spend.new_offer()
	assert_eq(spend.reroll_price(purse), 15)


func test_a_reroll_deals_a_new_hand_and_a_second_card_keeps_the_hand_open() -> void:
	_clear_wave()
	assert_eq(waves.pending.size(), 3)
	run.purse.add(100, &"test")
	var before: int = run.purse.left()
	assert_true(waves.reroll())
	assert_eq(run.purse.left(), before - 15)
	assert_eq(waves.pending.size(), 3)
	assert_true(waves.buy_extra())
	assert_false(waves.buy_extra(), "one second card per offer")
	var hand: Array[StringName] = waves.pending.duplicate()
	assert_true(waves.choose(0))
	assert_eq(waves.pending, hand.slice(1))
	assert_true(waves.choose(0))
	assert_true(waves.pending.is_empty())
	assert_eq(run.picks.size(), 2)
	var first: Dictionary = run.picks[0]
	var second: Dictionary = run.picks[1]
	assert_eq([first["rerolls"], first["paid"]], [1, false])
	assert_eq([second["rerolls"], second["paid"]], [1, true])
	assert_eq(run.purse.spent, 45)


func test_without_a_purse_nothing_can_be_bought_and_picks_carry_no_spend_fields() -> void:
	run.purse = null
	_clear_wave()
	assert_false(waves.reroll())
	assert_false(waves.buy_extra())
	assert_true(waves.choose(0))
	assert_false(run.picks[0].has("rerolls"))
