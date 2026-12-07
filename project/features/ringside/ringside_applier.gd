class_name RingsideApplier
extends WorldSystem
## Applies Ringside's intents to the sim on a tick boundary (SIM-01/05). An intent is an input
## from outside the game, so it is recorded like one: every entry of `plan` ({tick, kind, ...})
## goes into the replay tape's header (`externals`, via SimLoop.set_record_options, the way the
## gun cadence goes into `flags`) and into the save checkpoint, and a replay or a resume loads the
## same plan before re-simulating, so it lands on the same state hash. An entry runs at the end
## of its tick (after the stage and the quest). Judging is deterministic (RingsideVerbs on
## RingsideState), so a replay re-judges to the same outcome; only `applied` listeners (the live
## link, never a replay) send results.
##   kind "intent": {intent_id, verb, args}; kind "hold": {on} (delay_contract's later sessions);
##   kind "settled": {intent_id, verb, args} (an accepted intent re-applied, RingsideResettle).

signal applied(outcome: Dictionary)

const OPTION_KEY: String = "externals"

var state: RingsideState
var config: RingsideConfig
## Every external input of this run, in tick order (what the tape and the checkpoint carry).
var plan: Array[Dictionary] = []
## {intent_id, verb, args, accepted, reason, new_facts, tick} per applied intent, in order.
var outcomes: Array[Dictionary] = []
var _next: int = 0
var _clock: SimClock = null
var _loop: SimLoop = null


func _init(p_state: RingsideState, p_config: RingsideConfig) -> void:
	state = p_state
	config = p_config


## Under --ringside: a new applier registered through `add_system` (World.add_system) and bound
## to `loop` (the tape's header, replay_started); null when the flag is off (nothing built).
static func mount(add_system: Callable, loop: SimLoop, p_state: RingsideState) -> RingsideApplier:
	if not RingsideConfig.wanted():
		return null
	var applier: RingsideApplier = RingsideApplier.new(p_state, RingsideConfig.shipped())
	add_system.call(applier)
	applier.bind_loop(loop)
	return applier


func setup(ctx: WorldContext) -> void:
	_clock = ctx.clock


func bind_loop(loop: SimLoop) -> void:
	_loop = loop
	@warning_ignore("return_value_discarded")
	loop.replay_started.connect(_on_replay)


## The tick the next step runs (what a schedule call stamps).
func tick() -> int:
	return _clock.tick() if _clock != null else 0


func schedule_intent(intent_id: String, verb: String, args: Dictionary) -> void:
	var typed: Dictionary = RingsideVerbs.normalise(verb, args)  # {} judges as bad_args
	_add({"tick": tick(), "kind": "intent", "intent_id": intent_id, "verb": verb, "args": typed})


func schedule_hold(on: bool) -> void:
	_add({"tick": tick(), "kind": "hold", "on": on})


## A resume: this run's settled intents (RingsideStore.settled) that the plan lacks, on this tick.
func resettle(settled: Array[Dictionary]) -> void:
	for entry: Dictionary in RingsideResettle.entries(plan, settled, tick()):
		_add(entry)


## Replaces the plan with recorded entries (a checkpoint's or a tape's) before re-simulation.
func load_plan(entries: Array) -> void:
	plan.clear()
	outcomes.clear()
	_next = 0
	for raw: Variant in entries:
		var entry: Dictionary = normalise_entry(raw)
		if not entry.is_empty():
			plan.append(entry)
	_publish()


## The plan as plain data for a checkpoint.
func plan_dicts() -> Array[Dictionary]:
	return plan.duplicate(true)


func step(p_tick: int, _input: TickInput) -> void:
	while _next < plan.size() and _tick_of(plan[_next]) <= p_tick:
		var entry: Dictionary = plan[_next]
		_next += 1
		if entry.kind == "hold":
			var on: bool = entry.on
			state.hold_calls(on)
		elif entry.kind == "settled":
			_emit(RingsideResettle.apply(entry, state, config, p_tick))
		else:
			_apply(entry, p_tick)


## Outcomes are hashed only once there is one, so an idle applier leaves the hash as it was.
func write_state(out: StreamPeerBuffer) -> void:
	if outcomes.is_empty():
		return
	out.put_32(outcomes.size())
	for outcome: Dictionary in outcomes:
		out.put_8(1 if outcome.accepted else 0)


func _apply(entry: Dictionary, p_tick: int) -> void:
	var verb: String = entry.verb
	var raw_args: Dictionary = entry.args
	var args: Dictionary = RingsideVerbs.normalise(verb, raw_args)
	var reason: String = RingsideVerbs.judge(verb, args, state, config)
	if reason == "":
		reason = RingsideVerbs.perform(verb, args, state)
	var outcome: Dictionary = {
		"intent_id": entry.intent_id,
		"verb": verb,
		"args": args,
		"accepted": reason == "",
		"reason": reason if reason != "" else "accepted",
		"new_facts": [RingsideVerbs.fact(verb, args, reason, config)],
		"tick": p_tick,
	}
	_emit(outcome)


func _emit(outcome: Dictionary) -> void:
	outcomes.append(outcome)
	applied.emit(outcome)


func _add(entry: Dictionary) -> void:
	plan.append(entry)
	_publish()


## The plan into the tape's header (SimLoop keeps the other options: controls, flags).
func _publish() -> void:
	if _loop == null:
		return
	var current: Dictionary = _loop.get_meta(&"record_options", {})
	var options: Dictionary = current.duplicate()
	if plan.is_empty():
		@warning_ignore("return_value_discarded")
		options.erase(OPTION_KEY)
	else:
		options[OPTION_KEY] = plan_dicts()
	_loop.set_record_options(options)


func _on_replay(log: ReplayLog) -> void:
	var options: Dictionary = log.get_meta(&"record_options", {})
	var raw: Variant = options.get(OPTION_KEY, [])
	var entries: Array = raw if raw is Array else []
	load_plan(entries)


## A recorded entry with its numbers as ints (JSON gives floats); {} when it is not an entry.
static func normalise_entry(raw: Variant) -> Dictionary:
	var d: Dictionary = raw if raw is Dictionary else {}
	var at: int = RingsideEnvelope.as_int(d.get("tick"))
	var kind: Variant = d.get("kind")
	if at < 0 or not kind in ["intent", "hold", "settled"]:
		return {}
	if kind == "hold":
		return {"tick": at, "kind": "hold", "on": d.get("on") == true}
	var args: Variant = d.get("args")
	var verb: Variant = d.get("verb")
	var intent_id: Variant = d.get("intent_id")
	if not args is Dictionary or not verb is String or not intent_id is String:
		return {}
	var verb_name: String = verb
	var raw_args: Dictionary = args
	var typed: Dictionary = RingsideVerbs.normalise(verb_name, raw_args)
	return {"tick": at, "kind": kind, "intent_id": intent_id, "verb": verb_name, "args": typed}


static func _tick_of(entry: Dictionary) -> int:
	var at: int = entry.get("tick", 0)
	return at
