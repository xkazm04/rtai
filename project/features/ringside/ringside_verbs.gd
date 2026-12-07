class_name RingsideVerbs
extends RefCounted
## The closed verb list gtai declares in `hello` (protocol v1: the bridge never sends an intent
## outside it), the limits the bridge pre-checks while the game is closed, and the game's own
## judgement of each intent against real state. The game decides: a judged intent is accepted
## (and performed through RingsideState's setters) or rejected with a snake_case reason.

## verb -> {arg name: "int" | "string"} (exactly the wire's args).
const VERBS: Dictionary[String, Dictionary] = {
	"cool_off": {"amount": "int"},
	"delay_contract": {"days": "int"},
	"offer_contract": {"contract": "string"},
	"pay": {"amount": "int"},
	"snitch": {"who": "string"},
	"tip": {"amount": "int"},
}


## hello.verbs: [{verb, args}] in verb order.
static func declared() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var names: Array[String] = VERBS.keys()
	names.sort()
	for verb: String in names:
		out.append({"verb": verb, "args": VERBS[verb].duplicate()})
	return out


## hello.limits from the state now (the bridge checks max_<verb>_<arg> >= the int argument).
static func limits(state: RingsideState, config: RingsideConfig) -> Dictionary:
	var cash: int = maxi(state.cash(), 0)
	return {
		"max_cool_off_amount": cash,
		"max_delay_contract_days": config.delay_days_cap,
		"max_pay_amount": cash,
		"max_tip_amount": mini(cash, config.tip_cap),
	}


## `args` normalised to the declared types (JSON ints arrive as floats); {} when they do not fit.
static func normalise(verb: String, args: Dictionary) -> Dictionary:
	if not VERBS.has(verb):
		return {}
	var spec: Dictionary = VERBS[verb]
	if args.size() != spec.size():
		return {}
	var out: Dictionary = {}
	for arg: String in spec:
		var value: Variant = args.get(arg)
		if spec[arg] == "int":
			var n: int = RingsideEnvelope.as_int(value, -2147483648)
			if n == -2147483648:
				return {}
			out[arg] = n
		elif value is String:
			out[arg] = value
		else:
			return {}
	return out


## "" when `verb` with (normalised) `args` may happen now, else why not.
static func judge(
	verb: String, args: Dictionary, state: RingsideState, config: RingsideConfig
) -> String:
	if not VERBS.has(verb) or args.is_empty():
		return "unknown_verb" if not VERBS.has(verb) else "bad_args"
	var amount: int = args.get("amount", 0)
	var target: String = str(args.get("who", args.get("contract", "")))
	var reason: String = ""
	match verb:
		"pay":
			reason = _amount(amount, state.cash(), state.cash())
		"tip":
			reason = _amount(amount, state.cash(), mini(state.cash(), config.tip_cap))
		"cool_off":
			reason = _cool_off(amount, state, config)
		"snitch":
			reason = "" if config.snitch_targets.has(target) else "unknown_target"
		"offer_contract":
			reason = _offer(target, state, config)
		"delay_contract":
			var days: int = args.get("days", 0)
			reason = "" if days >= 1 and days <= config.delay_days_cap else "bad_days"
	return reason


## Performs an accepted verb; "" when it happened, else the reason it could not after all.
static func perform(verb: String, args: Dictionary, state: RingsideState) -> String:
	var amount: int = args.get("amount", 0)
	match verb:
		"pay", "tip":
			state.pay_out(amount)
		"cool_off":
			state.pay_out(amount)
			state.set_wanted(state.wanted() - 1)
		"snitch":
			state.set_wanted(state.wanted() + 1)
		"offer_contract":
			return state.offer_contract(str(args.get("contract", "")))
		"delay_contract":
			state.hold_calls(true)
	return ""


## The fact the character learns about the outcome (the table's template over the args).
static func fact(
	verb: String, args: Dictionary, reason: String, config: RingsideConfig
) -> Dictionary:
	var values: Dictionary = args.duplicate()
	values["verb"] = verb
	values["reason"] = reason.replace("_", " ")
	var template: String = config.accepted_facts.get(verb, "") if reason == "" else ""
	if template == "":
		template = config.rejected_fact
	return {"text": template.format(values), "source": "game"}


static func _cool_off(amount: int, state: RingsideState, config: RingsideConfig) -> String:
	if state.wanted() <= 0:
		return "not_wanted"
	if amount < config.cool_off_cost:
		return "below_cost"
	return _amount(amount, state.cash(), state.cash())


static func _offer(id: String, state: RingsideState, config: RingsideConfig) -> String:
	if not config.contracts.has(id):
		return "unknown_contract"
	return "contract_busy" if state.open_contract() != "" else ""


static func _amount(amount: int, cash: int, cap: int) -> String:
	if amount <= 0:
		return "bad_amount"
	if amount > cash:
		return "not_enough_cash"
	return "over_cap" if amount > cap else ""
