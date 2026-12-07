extends GutTest
## RingsideLink (features/ringside) with a fake socket: intents are deduped by envelope id, acked
## at once and kept pending until the session starts; the session judges them and sends
## intent_result; hello goes first with the limits; query and call_summary are answered/stored.


class FakeClient:
	extends RingsideClient
	var sent: Array[Array] = []
	var up: bool = true

	func is_open() -> bool:
		return up

	func send(type: String, body: Dictionary) -> bool:
		if not up:
			return false
		sent.append([type, body.duplicate(true)])
		return true

	func types() -> Array[String]:
		var out: Array[String] = []
		for s: Array in sent:
			out.append(str(s[0]))
		return out


var bus: EventBus
var link: RingsideLink
var fake: FakeClient
var world: Node
var _cli: PackedStringArray


func before_each() -> void:
	bus = autofree(EventBus.new())
	var root: String = TestTmp.dir("ringside_link").path_join("p%d" % Time.get_ticks_usec())
	var config: RingsideConfig = RingsideConfig.shipped()
	link = autofree(RingsideLink.new())
	link.setup(config, RingsideStore.new(root, config), bus)
	fake = FakeClient.new("ws://127.0.0.1:1")
	link.use_client(fake)
	world = Node.new()
	add_child_autofree(world)


func after_each() -> void:
	link.events_map.unlisten()
	link.store.flush()


func _intent(env_id: String, verb: String, args: Dictionary) -> Dictionary:
	var body: Dictionary = {
		"intent_id": "int-" + env_id,
		"call_id": "c",
		"character_id": "don-fax",
		"verb": verb,
		"args": args,
		"excerpt": "",
		"precheck": "pass"
	}
	return {"v": 1, "type": "intent", "id": env_id, "sent_at": "", "body": body}


func _session(cash: int) -> Array:
	var data: DataStore = autofree(DataStore.new())
	var ctx: WorldContext = World.build_context(bus, data, 3)
	var loop: SimLoop = SimLoop.new(ctx)
	var state: RingsideState = RingsideState.of(
		Wallet.new(bus, cash), HeatMeter.new(bus), PayphoneRouter.new(), null
	)
	var applier: RingsideApplier = RingsideApplier.new(state, link.config)
	applier.setup(ctx)
	loop.add_system(applier)
	applier.bind_loop(loop)
	return [loop, applier]


func test_an_intent_is_acked_kept_pending_and_deduped() -> void:
	link.handle(_intent("e1", "pay", {"amount": 50}))
	link.handle(_intent("e1", "pay", {"amount": 50}))
	assert_eq(fake.types(), ["ack", "ack"] as Array[String], "a resend is acked again")
	var ack: Dictionary = fake.sent[0][1]
	assert_eq(ack, {"ids": ["e1"]})
	assert_eq(link.store.pending.size(), 1, "but kept once")


func test_the_session_start_judges_pending_intents_and_answers_each() -> void:
	link.handle(_intent("e2", "pay", {"amount": 50}))
	link.handle(_intent("e3", "pay", {"amount": 5000}))
	fake.sent.clear()
	var s: Array = _session(200)
	var loop: SimLoop = s[0]
	var applier: RingsideApplier = s[1]
	link.session_started(applier, world)
	assert_eq(fake.types().slice(0, 2), ["hello", "character_sheet"] as Array[String])
	var hello: Dictionary = fake.sent[0][1]
	var limits: Dictionary = hello.limits
	var protocol: int = hello.protocol
	var max_pay: int = limits.max_pay_amount
	assert_eq(str(hello.game_id), "gtai")
	assert_eq(protocol, 1)
	assert_eq(max_pay, 200)
	assert_false(hello.has("token") and RingsideConfig.token() == "")
	assert_eq(link.store.pending.size(), 0)
	fake.sent.clear()
	loop.step()
	var results: Array = fake.sent.filter(func(m: Array) -> bool: return m[0] == "intent_result")
	assert_eq(results.size(), 2)
	var paid: Dictionary = results[0][1]
	var refused: Dictionary = results[1][1]
	var accepted: bool = paid.accepted
	assert_eq(str(paid.intent_id), "int-e2")
	assert_true(accepted)
	assert_eq(str(refused.reason), "not_enough_cash")
	assert_eq(applier.state.cash(), 150)
	var facts: Array = link.store.character("don-fax").facts
	assert_eq(facts.size(), 2, "each outcome becomes one of his facts")


func test_results_wait_in_the_outbox_while_the_bridge_is_down() -> void:
	link.handle(_intent("e4", "tip", {"amount": 5}))
	fake.up = false
	var s: Array = _session(100)
	var loop: SimLoop = s[0]
	var applier: RingsideApplier = s[1]
	link.session_started(applier, world)
	loop.step()
	assert_eq(link.store.outbox.size(), 1)
	fake.up = true
	fake.opened.emit()
	assert_true(fake.types().has("intent_result"))
	assert_eq(link.store.outbox.size(), 0)


func test_a_delay_holds_the_next_sessions_payphones() -> void:
	link.handle(_intent("e5", "delay_contract", {"days": 2}))
	var first: Array = _session(0)
	var first_loop: SimLoop = first[0]
	var first_applier: RingsideApplier = first[1]
	link.session_started(first_applier, world)
	first_loop.step()
	assert_eq(link.store.hold_sessions, 1)
	var second: Array = _session(0)
	var second_loop: SimLoop = second[0]
	var applier: RingsideApplier = second[1]
	link.session_started(applier, world)
	second_loop.step()
	assert_true(applier.state.router.held)
	assert_eq(link.store.hold_sessions, 0)


func test_a_query_gets_the_state_line_and_a_summary_is_stored() -> void:
	var q: Dictionary = {
		"query_id": "q1", "call_id": "c", "character_id": "don-fax", "question": "?"
	}
	link.handle({"v": 1, "type": "query", "id": "e6", "sent_at": "", "body": q})
	assert_eq(fake.types()[0], "query_result")
	var answer: Dictionary = fake.sent[0][1]
	assert_eq(str(answer.query_id), "q1")
	assert_true(str(answer.answer).contains("cash"))
	var summary: Dictionary = {
		"call_id": "c",
		"character_id": "don-fax",
		"direction": "inbound",
		"outcome": "completed",
		"summary": "s",
		"memory_notes": ["he paid late"],
		"promises": [],
		"intent_ids": []
	}
	link.handle({"v": 1, "type": "call_summary", "id": "e7", "sent_at": "", "body": summary})
	assert_true(fake.types().has("ack"))
	var memory: Array = link.store.character("don-fax").memory
	assert_eq(memory.size(), 1)


func test_events_become_world_events_only_during_a_live_session() -> void:
	bus.wanted_changed.emit(3)
	assert_eq(link.store.outbox.size(), 0, "no session: no news")
	var applier: RingsideApplier = _session(0)[1]
	link.session_started(applier, world)
	fake.sent.clear()
	bus.wanted_changed.emit(3)
	assert_eq(fake.types(), ["world_event"] as Array[String])
	var event: Dictionary = fake.sent[0][1]
	assert_eq(str(event.kind), "heat_peak")
