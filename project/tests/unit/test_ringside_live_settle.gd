extends GutTest
## RingsideLink's live settle (money-between-runs): an intent arriving while a session's world is
## live joins the applier's recorded plan on the next tick and is answered right after; with no
## live world it still waits PENDING for the next session start.


class SentLog:
	extends RingsideClient
	var sent: Array[Array] = []

	func is_open() -> bool:
		return true

	func send(type: String, body: Dictionary) -> bool:
		sent.append([type, body.duplicate(true)])
		return true


var bus: EventBus
var link: RingsideLink
var fake: SentLog
var world: Node
var loop: SimLoop
var applier: RingsideApplier


func before_each() -> void:
	bus = autofree(EventBus.new())
	var root: String = TestTmp.dir("ringside_live").path_join("p%d" % Time.get_ticks_usec())
	var config: RingsideConfig = RingsideConfig.shipped()
	link = autofree(RingsideLink.new())
	link.setup(config, RingsideStore.new(root, config), bus)
	fake = SentLog.new("ws://127.0.0.1:1")
	link.use_client(fake)
	world = Node.new()
	add_child_autofree(world)
	var data: DataStore = autofree(DataStore.new())
	var ctx: WorldContext = World.build_context(bus, data, 3)
	loop = SimLoop.new(ctx)
	var state: RingsideState = RingsideState.of(
		Wallet.new(bus, 500), HeatMeter.new(bus), PayphoneRouter.new(), null
	)
	applier = RingsideApplier.new(state, config)
	applier.setup(ctx)
	loop.add_system(applier)
	applier.bind_loop(loop)
	link.session_started(applier, world)


func after_each() -> void:
	link.events_map.unlisten()
	link.store.flush()


func _pay(env_id: String, amount: int) -> Dictionary:
	var body: Dictionary = {
		"intent_id": "int-" + env_id,
		"call_id": "c",
		"character_id": "don-fax",
		"verb": "pay",
		"args": {"amount": amount},
		"excerpt": "",
		"precheck": "pass"
	}
	return {"v": 1, "type": "intent", "id": env_id, "sent_at": "", "body": body}


func _results() -> Array:
	return fake.sent.filter(func(m: Array) -> bool: return m[0] == "intent_result")


func test_an_intent_during_a_live_session_is_judged_on_the_next_tick() -> void:
	for i: int in 30:
		loop.step()
	link.handle(_pay("e1", 200))
	assert_eq(link.store.pending.size(), 0, "not kept for the next session")
	assert_eq(applier.plan.size(), 1, "scheduled in the recorded plan")
	var at: int = applier.plan[0].tick
	assert_eq(at, 30, "on the next tick")
	var header: Dictionary = loop.get_meta(&"record_options", {})
	assert_true(header.has(RingsideApplier.OPTION_KEY), "in the tape header")
	assert_eq(_results().size(), 0, "acked, not judged yet")
	loop.step()
	assert_eq(_results().size(), 1, "intent_result right after the tick")
	var result: Dictionary = _results()[0][1]
	assert_eq(str(result.intent_id), "int-e1")
	var accepted: bool = result.accepted
	assert_true(accepted)
	assert_eq(applier.state.cash(), 300)


func test_a_resent_intent_is_not_settled_twice() -> void:
	link.handle(_pay("e2", 100))
	link.handle(_pay("e2", 100))
	assert_eq(applier.plan.size(), 1)


func test_an_intent_with_no_live_world_waits_for_the_next_session() -> void:
	remove_child(world)
	link.handle(_pay("e3", 200))
	assert_eq(link.store.pending.size(), 1)
	assert_eq(applier.plan.size(), 0)
	add_child(world)


func test_a_settled_spend_the_wallet_cannot_cover_pays_what_is_left_and_sends_no_result() -> void:
	applier.state.wallet.add(-450)
	var done: Dictionary = {"intent_id": "int-x", "verb": "pay", "args": {"amount": 200}, "tick": 3}
	applier.resettle([done] as Array[Dictionary])
	loop.step()
	assert_eq(applier.state.cash(), 0, "clamped at 0")
	assert_eq(_results().size(), 0, "judged and answered before: no second intent_result")
	var facts: Array = link.store.character("don-fax").facts
	assert_eq(facts.size(), 1, "the resident learns it came back short")
	var fact: Dictionary = facts[0]
	assert_true(str(fact.text).contains("only 50 of 200"), str(fact.text))


func test_an_accepted_intent_is_kept_and_a_fresh_start_forgets_it() -> void:
	link.handle(_pay("e4", 100))
	loop.step()
	assert_eq(link.store.settled.size(), 1)
	assert_eq(link.store.run_settled(false).size(), 1, "a resume keeps this run's")
	applier.resettle(link.store.settled)
	assert_eq(applier.plan.size(), 1, "already in the plan: not scheduled again")
	assert_eq(link.store.run_settled(true).size(), 0, "a fresh Start empties them")
