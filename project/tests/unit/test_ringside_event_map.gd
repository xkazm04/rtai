extends GutTest
## RingsideEventMap (features/ringside): Events signals -> protocol v1 world_event bodies from
## data/tables/ringside_events.json; wanted under 3 is ignored, kills are rated 2 and oblique.

const NOW: float = 1_800_000_000.0

var map: RingsideEventMap
var heard: Array[Array] = []


func before_each() -> void:
	map = RingsideEventMap.shipped()
	heard.clear()


func _one(signal_name: String, args: Dictionary, tick: int = 10) -> Dictionary:
	var out: Array[Dictionary] = map.map(signal_name, args, 2, tick, NOW)
	assert_eq(out.size(), 1, signal_name)
	return out[0] if out.size() == 1 else {}


func _text(d: Dictionary, key: String) -> String:
	return str(d.get(key, ""))


func _int(d: Dictionary, key: String) -> int:
	return RingsideEnvelope.as_int(d.get(key))


func test_the_five_starting_signals_are_mapped() -> void:
	var names: PackedStringArray = map.signals()
	for s: String in [
		"contract_started",
		"contract_completed",
		"wanted_changed",
		"actor_killed",
		"vehicle_wrecked"
	]:
		assert_true(names.has(s), s)


func test_contract_started_is_plain_news_with_a_stable_id() -> void:
	var body: Dictionary = _one("contract_started", {"id": &"collect-call"})
	var expected: Dictionary = {
		"id": "contract_started-s2-t10",
		"kind": "contract_started",
		"involved": ["don-fax"],
		"summary": "Rivet took the collect-call job.",
		"rating": 0,
		"urgency": 3,
		"expires_at": RingsideEnvelope.now_iso(NOW + 12 * 3600.0),
	}
	assert_eq(body, expected, "no oblique key: absent optional keys are omitted")


func test_wanted_under_three_is_ignored_and_three_is_urgent() -> void:
	assert_eq(map.map("wanted_changed", {"level": 2}, 1, 5, NOW).size(), 0)
	var body: Dictionary = _one("wanted_changed", {"level": 3})
	assert_eq(_text(body, "kind"), "heat_peak")
	assert_eq(_int(body, "rating"), 1)
	assert_eq(_int(body, "urgency"), 5)
	assert_true(_text(body, "summary").contains("3"))
	assert_ne(_text(body, "oblique"), "")


func test_a_kill_is_rated_two_with_an_oblique_line_and_kept_to_one_per_gap() -> void:
	var body: Dictionary = _one("actor_killed", {"killer_id": 1, "victim_id": 9, "kind": &"melee"})
	assert_eq(_int(body, "rating"), 2)
	assert_ne(_text(body, "oblique"), "")
	assert_eq(map.map("actor_killed", {"killer_id": 1, "victim_id": 8}, 2, 11, NOW).size(), 0)
	var later: int = 10 + 60 * SimClock.TICK_RATE
	assert_eq(map.map("actor_killed", {"killer_id": 1, "victim_id": 7}, 2, later, NOW).size(), 1)


func test_two_events_on_one_tick_get_distinct_ids_and_a_new_session_restarts() -> void:
	var a: Dictionary = _one("vehicle_wrecked", {"vehicle_id": 1, "cause": &"crash"}, 40)
	var b: Dictionary = _one("vehicle_wrecked", {"vehicle_id": 2, "cause": &"crash"}, 40)
	assert_eq(_text(a, "id"), "vehicle_wrecked-s2-t40")
	assert_eq(_text(b, "id"), "vehicle_wrecked-s2-t40-1")
	map.new_session()
	assert_eq(_text(_one("vehicle_wrecked", {"vehicle_id": 3}, 40), "id"), "vehicle_wrecked-s2-t40")


func test_unmapped_signals_map_to_nothing() -> void:
	assert_eq(map.map("cash_changed", {"amount": 5, "delta": 5}, 1, 1, NOW).size(), 0)


func test_listen_names_the_args_and_unlisten_stops() -> void:
	var bus: EventBus = autofree(EventBus.new())
	map.listen(bus, func(s: String, args: Dictionary) -> void: heard.append([s, args]))
	bus.wanted_changed.emit(3)
	bus.cash_changed.emit(10, 10)
	assert_eq(heard, [["wanted_changed", {"level": 3}]])
	map.unlisten()
	bus.wanted_changed.emit(2)
	assert_eq(heard.size(), 1)
