class_name RingsideResettle
extends RefCounted
## Spends stick (owner): an intent this run already settled (judged, accepted, answered) is applied
## again when the run resumes from a checkpoint taken before it (a Retry after a death), so a
## failure never undoes a phone payment. The link keeps the run's settled intents
## (RingsideStore.settled); at a resume the applier schedules each one its plan lacks as a
## "settled" entry on the resume tick, recorded in the plan like any input (SIM-05). Applying it
## re-performs the accepted outcome without judging and sends no second intent_result; a money
## verb the Wallet can no longer cover pays what is left (down to 0) and the resident learns so.


## The "settled" entries for `settled` intents that `plan` does not hold yet, stamped `tick`.
static func entries(
	plan: Array[Dictionary], settled: Array[Dictionary], tick: int
) -> Array[Dictionary]:
	var ids: Array[String] = []
	for entry: Dictionary in plan:
		ids.append(str(entry.get("intent_id", "")))
	var out: Array[Dictionary] = []
	for done: Dictionary in settled:
		var id: String = str(done.get("intent_id", ""))
		var verb: String = str(done.get("verb", ""))
		var raw: Variant = done.get("args", {})
		var args: Dictionary = raw if raw is Dictionary else {}
		if id != "" and not ids.has(id):
			ids.append(id)
			var typed: Dictionary = RingsideVerbs.normalise(verb, args)
			out.append(
				{"tick": tick, "kind": "settled", "intent_id": id, "verb": verb, "args": typed}
			)
	return out


## Re-performs a settled entry's accepted outcome on `state`; the outcome (`resettled` true).
static func apply(
	entry: Dictionary, state: RingsideState, config: RingsideConfig, p_tick: int
) -> Dictionary:
	var verb: String = entry.verb
	var raw_args: Dictionary = entry.args
	var args: Dictionary = RingsideVerbs.normalise(verb, raw_args)
	var facts: Array[Dictionary] = []
	if args.has("amount"):
		var owed: int = args.amount
		var paid: int = clampi(owed, 0, maxi(state.cash(), 0))
		args["amount"] = paid
		if paid < owed:
			var values: Dictionary = {"verb": verb, "amount": owed, "paid": paid}
			facts.append({"text": config.short_fact.format(values), "source": "game"})
	@warning_ignore("return_value_discarded")
	RingsideVerbs.perform(verb, args, state)
	return {
		"intent_id": entry.intent_id,
		"verb": verb,
		"args": args,
		"accepted": true,
		"resettled": true,
		"reason": "accepted",
		"new_facts": facts,
		"tick": p_tick,
	}
