extends GutTest
## Ringside's closed verbs (features/ringside): hello's declaration and limits, and the game's own
## judgement of each intent on real features (Wallet, HeatMeter, PayphoneRouter) with a fake
## contract board: every accept path and every reject reason.


class FakeBoard:
	extends RingsideState
	var open: String = ""
	var offered: Array[String] = []

	func open_contract() -> String:
		return open

	func offer_contract(id: String) -> String:
		offered.append(id)
		open = id
		return ""


var bus: EventBus
var state: FakeBoard
var config: RingsideConfig


func before_each() -> void:
	bus = autofree(EventBus.new())
	state = FakeBoard.new()
	state.wallet = Wallet.new(bus, 500)
	state.heat = HeatMeter.new(bus)
	state.router = PayphoneRouter.new()
	config = RingsideConfig.shipped()


func _judge(verb: String, args: Dictionary) -> String:
	return RingsideVerbs.judge(verb, RingsideVerbs.normalise(verb, args), state, config)


func _do(verb: String, args: Dictionary) -> String:
	var typed: Dictionary = RingsideVerbs.normalise(verb, args)
	var reason: String = RingsideVerbs.judge(verb, typed, state, config)
	return reason if reason != "" else RingsideVerbs.perform(verb, typed, state)


func test_the_table_loads_the_shipped_rules() -> void:
	assert_eq(config.game_id, "gtai")
	assert_eq(config.port, 7461)
	assert_eq(config.resident, "don-fax")
	assert_gt(config.tip_cap, 0)
	assert_gt(config.cool_off_cost, 0)
	assert_true(config.contracts.has("collect-call"))
	assert_eq(config.accepted_facts.size(), RingsideVerbs.VERBS.size())


func test_hello_declares_exactly_the_six_verbs_with_typed_args() -> void:
	var verbs: Array[Dictionary] = RingsideVerbs.declared()
	var names: Array[String] = []
	for v: Dictionary in verbs:
		names.append(str(v.verb))
	assert_eq(names, ["cool_off", "delay_contract", "offer_contract", "pay", "snitch", "tip"])
	assert_eq(verbs[3], {"verb": "pay", "args": {"amount": "int"}})
	assert_eq(verbs[4], {"verb": "snitch", "args": {"who": "string"}})


func test_limits_follow_cash_and_the_table_caps() -> void:
	var limits: Dictionary = RingsideVerbs.limits(state, config)
	assert_eq(
		limits,
		{
			"max_cool_off_amount": 500,
			"max_delay_contract_days": config.delay_days_cap,
			"max_pay_amount": 500,
			"max_tip_amount": mini(500, config.tip_cap),
		}
	)
	state.wallet.cash = 10
	var tip: int = RingsideVerbs.limits(state, config).max_tip_amount
	assert_eq(tip, 10)


func test_args_must_match_the_declared_names_and_types() -> void:
	assert_eq(RingsideVerbs.normalise("pay", {"amount": 50.0}), {"amount": 50})
	assert_eq(RingsideVerbs.normalise("pay", {"amount": "50"}), {})
	assert_eq(RingsideVerbs.normalise("pay", {"amount": 50, "extra": 1}), {})
	assert_eq(RingsideVerbs.normalise("snitch", {"who": 3}), {})
	assert_eq(RingsideVerbs.normalise("fly", {"to": "moon"}), {})
	assert_eq(_judge("pay", {"amount": 2.5}), "bad_args")
	assert_eq(_judge("fly", {}), "unknown_verb")


func test_pay_and_tip_move_cash_and_reject_bad_amounts() -> void:
	assert_eq(_do("pay", {"amount": 120}), "")
	assert_eq(state.wallet.cash, 380)
	assert_eq(_judge("pay", {"amount": 0}), "bad_amount")
	assert_eq(_judge("pay", {"amount": 381}), "not_enough_cash")
	assert_eq(_do("tip", {"amount": config.tip_cap}), "")
	assert_eq(state.wallet.cash, 380 - config.tip_cap)
	assert_eq(_judge("tip", {"amount": config.tip_cap + 1}), "over_cap")


func test_cool_off_pays_the_cost_and_drops_one_level() -> void:
	assert_eq(_judge("cool_off", {"amount": config.cool_off_cost}), "not_wanted")
	state.heat.set_level(2)
	assert_eq(_judge("cool_off", {"amount": config.cool_off_cost - 1}), "below_cost")
	assert_eq(_do("cool_off", {"amount": config.cool_off_cost}), "")
	assert_eq(state.heat.level, 1)
	assert_eq(state.wallet.cash, 500 - config.cool_off_cost)
	state.wallet.cash = config.cool_off_cost - 1
	assert_eq(_judge("cool_off", {"amount": config.cool_off_cost}), "not_enough_cash")


func test_snitch_takes_only_listed_names_and_raises_heat() -> void:
	assert_eq(_judge("snitch", {"who": "the mayor"}), "unknown_target")
	assert_eq(_do("snitch", {"who": config.snitch_targets[0]}), "")
	assert_eq(state.heat.level, 1)


func test_offer_contract_needs_a_listed_id_and_a_free_board() -> void:
	assert_eq(_judge("offer_contract", {"contract": "moon-heist"}), "unknown_contract")
	assert_eq(_do("offer_contract", {"contract": "collect-call"}), "")
	assert_eq(state.offered, ["collect-call"] as Array[String])
	assert_eq(_judge("offer_contract", {"contract": "collect-call"}), "contract_busy")


func test_delay_contract_holds_the_payphones_within_the_cap() -> void:
	assert_eq(_judge("delay_contract", {"days": 0}), "bad_days")
	assert_eq(_judge("delay_contract", {"days": config.delay_days_cap + 1}), "bad_days")
	assert_eq(_do("delay_contract", {"days": 1}), "")
	assert_true(state.router.held)


func test_facts_use_the_table_templates() -> void:
	var ok: Dictionary = RingsideVerbs.fact("pay", {"amount": 50}, "", config)
	assert_eq(str(ok.source), "game")
	assert_true(str(ok.text).contains("50"))
	var tipped: Dictionary = RingsideVerbs.fact("tip", {"amount": 5}, "", config)
	assert_true(str(tipped.text).contains("tipped"))
	var no: Dictionary = RingsideVerbs.fact("pay", {"amount": 50}, "not_enough_cash", config)
	assert_true(str(no.text).contains("not enough cash"))
