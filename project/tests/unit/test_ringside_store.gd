extends GutTest
## RingsideStore (features/ringside): its own GTSV pair round-trips, envelope ids dedupe, notes
## and promises are capped, and a call summary / intent leave what the next session needs.

var root: String
var store: RingsideStore


func before_each() -> void:
	root = TestTmp.dir("ringside_store").path_join("profile_%d" % Time.get_ticks_usec())
	store = RingsideStore.new(root, RingsideConfig.shipped())


func test_the_store_round_trips_through_its_own_slot_pair() -> void:
	assert_false(store.seen("env-1"))
	store.add_pending(RingsideInbox.intent_of({"intent_id": "i-1", "verb": "pay", "args": {}}))
	store.add_fact("don-fax", {"text": "Rivet paid.", "source": "game"})
	store.queue("intent_result", {"intent_id": "i-0", "accepted": true})
	store.sessions = 4
	store.hold_sessions = 2
	store.save()
	store.flush()
	assert_true(FileAccess.file_exists(store.slots.slot_path(0)))
	assert_true(store.slots.root.begins_with(root.path_join("ringside")))
	var again: RingsideStore = RingsideStore.new(root, RingsideConfig.shipped())
	again.read()
	assert_eq(again.to_dict(), store.to_dict())
	assert_true(again.seen("env-1"), "a handled envelope stays handled after a restart")


func test_a_fresh_profile_reads_empty() -> void:
	store.read()
	assert_eq(store.sessions, 0)
	assert_eq(store.pending.size(), 0)
	assert_eq(store.character("don-fax"), {"facts": [], "memory": [], "promises": []})


func test_seen_dedupes_and_forgets_the_oldest_past_the_cap() -> void:
	store.processed_cap = 3
	for id: String in ["a", "b", "c"]:
		assert_false(store.seen(id))
	assert_true(store.seen("b"))
	assert_false(store.seen("d"))
	assert_eq(store.processed, ["b", "c", "d"] as Array[String])


func test_pending_intents_are_taken_once_in_arrival_order() -> void:
	store.add_pending({"intent_id": "1"})
	store.add_pending({"intent_id": "2"})
	var taken: Array[Dictionary] = store.take_pending()
	assert_eq(taken.map(func(i: Dictionary) -> String: return i.intent_id), ["1", "2"])
	assert_eq(store.take_pending().size(), 0)


func test_a_call_summary_leaves_capped_notes_and_valid_promises() -> void:
	store.memory_cap = 2
	var body: Dictionary = {
		"character_id": "don-fax",
		"memory_notes": ["one", "two", "three"],
		"promises": [{"by": "player", "text": "pay"}, {"by": "dog", "text": "bark"}],
	}
	RingsideInbox.keep("call_summary", body, store, "2026-12-07T10:00:00Z")
	var c: Dictionary = store.character("don-fax")
	var memory: Array = c.memory
	var promises: Array = c.promises
	assert_eq(
		memory,
		[
			{"at": "2026-12-07T10:00:00Z", "note": "two"},
			{"at": "2026-12-07T10:00:00Z", "note": "three"}
		]
	)
	assert_eq(promises, [{"at": "2026-12-07T10:00:00Z", "by": "player", "text": "pay"}])


func test_an_intent_is_kept_pending_with_only_what_the_session_needs() -> void:
	var body: Dictionary = {
		"intent_id": "i-9",
		"call_id": "c-1",
		"character_id": "don-fax",
		"verb": "tip",
		"args": {"amount": 5.0},
		"excerpt": "here, a little extra",
		"precheck": "pass"
	}
	RingsideInbox.keep("intent", body, store)
	assert_eq(
		store.pending,
		(
			[
				{
					"intent_id": "i-9",
					"call_id": "c-1",
					"character_id": "don-fax",
					"verb": "tip",
					"args": {"amount": 5.0}
				}
			]
			as Array[Dictionary]
		)
	)


func test_a_damaged_body_reads_as_fresh() -> void:
	var other: Variant = RingsideStore.accept({"schema": "gtai.other/1", "data": {}})
	var newer: Variant = RingsideStore.accept({"schema": RingsideStore.SCHEMA, "version": 9})
	assert_true(other == null and newer == null)
	store.from_dict({"processed": [1, "x"], "sessions": "many", "characters": {"a": 3}})
	assert_eq(store.processed, ["x"] as Array[String])
	assert_eq(store.sessions, 0)
	assert_eq(store.characters.size(), 0)
