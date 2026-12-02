extends GutTest
## wk 02 CL-09: scrap is earned per cleared wave (kills by tier, clear bonus, flawless share).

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
	waves = GauntletWaves.attach(session, run, picker, 2)


func after_each() -> void:
	RunPurse.mode = &""
	session.close()


func _cops(n: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for i: int in n:
		out.append(&"patrol_cop")
	return out


func test_wave_one_thirteen_patrol_cops_pay_nineteen_and_flawless_adds_half_the_kills() -> void:
	var tiers: Dictionary[StringName, int] = {&"patrol_cop": 1}
	assert_eq(run.purse.wave_value(_cops(13), tiers, 1, false), 19)
	assert_eq(run.purse.wave_value(_cops(13), tiers, 1, true), 25)
	var boss: Array[StringName] = [&"war_machine"]
	assert_eq(run.purse.wave_value(boss, {&"war_machine": 5}, 5, false), 25 + 5 + 5)


func test_spend_refuses_more_than_is_left() -> void:
	var purse: RunPurse = run.purse
	purse.add(20, &"test")
	assert_false(purse.spend(21, &"test"))
	assert_true(purse.spend(15, &"test"))
	assert_eq(purse.to_dict(), {"earned": 20, "left": 5, "spent": 15})
	assert_false(purse.spend(-1, &"test"))


func test_a_cleared_wave_credits_its_row_and_the_result_carries_the_purse() -> void:
	var arena: CombatArena = session.stage.arena
	arena.rivet.pos = Vector2(session.street.current().end_x() + 0.1, 0)
	session.step()
	var count: int = arena.hostiles.size()
	for foe: Fighter in arena.hostiles:
		arena.damage(foe, foe.max_hp * 10, arena.rivet.id, &"claw")
	session.step()
	var scrap: int = run.waves[0]["scrap"]
	assert_gt(count, 0)
	assert_eq(scrap, run.purse.earned)
	var result: Dictionary = run.to_result()
	var purse: Dictionary = result["purse"]
	var earned: int = purse["earned"]
	assert_eq(earned, scrap)


func test_a_wave_open_when_rivet_falls_pays_nothing() -> void:
	var arena: CombatArena = session.stage.arena
	arena.rivet.pos = Vector2(session.street.current().end_x() + 0.1, 0)
	session.step()
	arena.rivet.hp = 0.0
	session.step()
	assert_true(waves.done)
	assert_eq(run.purse.earned, 0)
	assert_false(run.waves[0].has("scrap"))


func test_off_leaves_no_purse() -> void:
	RunPurse.mode = &"off"
	var other: GauntletRun = GauntletRun.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var s: GauntletSession = GauntletSession.open_street(bus, data, other, GauntletPilot.new())
	@warning_ignore("return_value_discarded")
	GauntletWaves.attach(s, other, GauntletPilot.new(), 1)
	assert_null(other.purse)
	assert_false(other.to_result().has("purse"))
	s.close()


func test_spending_exactly_what_is_left_works_and_unknown_kinds_pay_tier_one() -> void:
	var purse: RunPurse = run.purse
	purse.add(15, &"test")
	assert_true(purse.spend(15, &"test"))
	assert_eq(purse.left(), 0)
	var odd: Array[StringName] = [&"no_such_kind"]
	assert_eq(purse.wave_value(odd, {}, 0, false), 1 + 5)


func test_credit_pays_the_flawless_share_only_when_the_wave_cost_no_hp() -> void:
	var tiers: Dictionary[StringName, int] = {&"patrol_cop": 1}
	var clean: Dictionary = {"n": 1, "damage_taken": 0.0}
	var hurt: Dictionary = {"n": 1, "damage_taken": 4.0}
	assert_eq(run.purse.credit(clean, _cops(13), tiers), 25)
	assert_eq(run.purse.credit(hurt, _cops(13), tiers), 19)
	var scrap: int = hurt["scrap"]
	assert_eq(scrap, 19)
	assert_eq(run.purse.earned, 44)
