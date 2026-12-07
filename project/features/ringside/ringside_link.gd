class_name RingsideLink
extends Node
## The Ringside bridge client (--ringside, experiment, default off; protocol v1). The game side
## of a phone line to a resident (Don Fax): `hello` + his `character_sheet` on every connect and
## session start, mapped Events as `world_event`s, and the bridge's `intent`s (deduped, acked at
## once) judged by the session's RingsideApplier on a tick: a live session's next one, else at the
## next session start (PENDING in RingsideStore till then). Each outcome goes back as
## `intent_result` and becomes one of his facts. `call_summary` notes and promises are stored,
## `query` gets the state line. Absent bridge: one Log line, background retries, no stall.

var config: RingsideConfig
var store: RingsideStore
var sheet: RingsideSheet
var events_map: RingsideEventMap
var client: RingsideClient
var _applier: RingsideApplier = null
var _world: Node = null


## Under --ringside (and not on a --replay): a link under `parent`, listening to `bus`, storing
## under `profile_root`; null otherwise (flag off: nothing is built).
static func mount(parent: Node, bus: EventBus, profile_root: String) -> RingsideLink:
	if not RingsideConfig.wanted() or LaunchArgs.has("--replay"):
		return null
	var link: RingsideLink = RingsideLink.new()
	link.name = "RingsideLink"
	var cfg: RingsideConfig = RingsideConfig.shipped()
	link.setup(cfg, RingsideStore.new(profile_root, cfg), bus)
	parent.add_child(link)
	return link


func setup(p_config: RingsideConfig, p_store: RingsideStore, bus: EventBus) -> void:
	config = p_config
	store = p_store
	store.read()
	sheet = RingsideSheet.shipped()
	events_map = RingsideEventMap.shipped()
	events_map.listen(bus, _on_signal)
	use_client(RingsideClient.new(config.url(), config.backoff_min_ms, config.backoff_max_ms))


## The socket the link talks through (tests swap in a fake).
func use_client(p_client: RingsideClient) -> void:
	client = p_client
	@warning_ignore("return_value_discarded")
	client.opened.connect(_greet)
	@warning_ignore("return_value_discarded")
	client.received.connect(handle)


func _process(_delta: float) -> void:
	client.poll(Time.get_ticks_msec())
	store.poll()


func _exit_tree() -> void:
	events_map.unlisten()
	store.save()
	store.flush()
	client.close()


## A session began (Start or Continue) on `applier`'s world (`world`, its node): on this tick, the
## settled intents a Retry lost, an earlier delay_contract's hold, then every pending intent.
func session_started(applier: RingsideApplier, world: Node) -> void:
	if applier == null:
		return
	_applier = applier
	_world = world
	@warning_ignore("return_value_discarded")
	applier.applied.connect(_on_applied)
	store.sessions += 1
	events_map.new_session()
	applier.resettle(store.run_settled(applier.tick() == 0))
	var held: bool = applier.state.router != null and applier.state.router.held
	if store.hold_sessions > 0 or held:
		applier.schedule_hold(store.hold_sessions > 0)
		store.hold_sessions = maxi(store.hold_sessions - 1, 0)
	for intent: Dictionary in store.take_pending():
		var args: Dictionary = intent.get("args", {})
		applier.schedule_intent(str(intent.get("intent_id", "")), str(intent.get("verb", "")), args)
	store.save()
	_greet()


## hello (always first on a connection), the resident's sheet, then anything queued.
func _greet() -> void:
	if not client.is_open():
		return
	var state: RingsideState = _applier.state if _applier != null else RingsideState.new()
	var hello: Dictionary = {
		"game_id": config.game_id,
		"protocol": RingsideConfig.PROTOCOL,
		"verbs": RingsideVerbs.declared(),
		"limits": RingsideVerbs.limits(state, config),
	}
	if RingsideConfig.token() != "":
		hello["token"] = RingsideConfig.token()
	@warning_ignore("return_value_discarded")
	client.send("hello", hello)
	_send_sheet()
	_flush_outbox()


func _send_sheet() -> void:
	var body: Dictionary = sheet.body(config.resident, store)
	if not body.is_empty():
		@warning_ignore("return_value_discarded")
		client.send("character_sheet", body)


## One envelope from the bridge (deduped, kept, acked or answered).
func handle(envelope: Dictionary) -> void:
	var type: String = envelope["type"]
	var id: String = envelope["id"]
	var body: Dictionary = envelope["body"]
	match type:
		"intent", "call_summary":
			if not store.seen(id):
				_take(type, body)
				store.save()
			@warning_ignore("return_value_discarded")
			client.send("ack", {"ids": [id]})
			if type == "call_summary":
				_send_sheet()
		"query":
			var state: RingsideState = _applier.state if _applier != null else RingsideState.new()
			var answer: Dictionary = {
				"query_id": str(body.get("query_id", "")), "answer": state.answer()
			}
			@warning_ignore("return_value_discarded")
			client.send("query_result", answer)
		"welcome":
			Log.info(
				"ringside", "welcome: %d pending" % RingsideEnvelope.as_int(body.get("pending"), 0)
			)
		"error":
			Log.warn(
				"ringside", "bridge error %s: %s" % [body.get("code", ""), body.get("message", "")]
			)


## Live settle: an intent in a live session joins the applier's plan on its next tick (SIM-05).
func _take(type: String, body: Dictionary) -> void:
	if type != "intent" or _applier == null or not _live_world():
		RingsideInbox.keep(type, body, store)
		return
	var intent: Dictionary = RingsideInbox.intent_of(body)
	var args: Dictionary = intent.args
	_applier.schedule_intent(str(intent.intent_id), str(intent.verb), args)


func _on_applied(outcome: Dictionary) -> void:
	var facts: Array = outcome.get("new_facts", [])
	for fact: Variant in facts:
		var d: Dictionary = fact if fact is Dictionary else {}
		if not d.is_empty():
			store.add_fact(config.resident, d)
	if outcome.get("resettled", false) == true:  # judged and answered before a Retry: no result
		store.save()
		_send_sheet()
		return
	if outcome.get("accepted", false) and outcome.get("verb", "") == "delay_contract":
		var args: Dictionary = outcome.get("args", {})
		var days: int = args.get("days", 1)
		store.hold_sessions = maxi(days - 1, 0)  # this session is the first one held
	store.settle(outcome)
	store.queue("intent_result", RingsideInbox.result_of(outcome))
	store.save()
	_flush_outbox()
	_send_sheet()


func _on_signal(signal_name: String, args: Dictionary) -> void:
	if _applier == null or not _live_world():
		return
	var tick: int = _applier.tick()
	var now: float = Time.get_unix_time_from_system()
	for body: Dictionary in events_map.map(signal_name, args, store.sessions, tick, now):
		store.queue("world_event", body)
	_flush_outbox()


## Events from a world being replaced (a resume re-simulating) are not this session's news.
func _live_world() -> bool:
	return (
		is_instance_valid(_world)
		and _world.is_inside_tree()
		and not _world.is_queued_for_deletion()
	)


func _flush_outbox() -> void:
	while client.is_open() and not store.outbox.is_empty():
		var message: Dictionary = store.outbox[0]
		var body: Dictionary = message.get("body", {})
		if not client.send(str(message.get("type", "")), body):
			return
		store.outbox.remove_at(0)
