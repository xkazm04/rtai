extends GutTest
## Ringside protocol v1 envelopes (features/ringside): the shapes of ringside/docs/protocol.md,
## one fixture per message type, decode and re-encode to the same JSON.

const ID: String = "0b4e7c1a-2f3d-4a5b-8c6d-7e8f9a0b1c2d"
const AT: String = "2026-12-07T09:30:00Z"
const INCOMING: Array[String] = [
	'{"v":1,"type":"welcome","id":"%s","sent_at":"%s","body":{"protocol":1,"pending":2}}',
	(
		'{"v":1,"type":"intent","id":"%s","sent_at":"%s","body":{"intent_id":"int-1",'
		+ '"call_id":"call-1","character_id":"don-fax","verb":"pay","args":{"amount":50},'
		+ '"excerpt":"Fine, fifty it is.","precheck":"pass"}}'
	),
	(
		'{"v":1,"type":"call_summary","id":"%s","sent_at":"%s","body":{"call_id":"call-1",'
		+ '"character_id":"don-fax","direction":"inbound","outcome":"completed",'
		+ '"summary":"Rivet promised to pay.","memory_notes":["Rivet sounded nervous"],'
		+ '"promises":[{"by":"player","text":"pay fifty"}],"intent_ids":["int-1"]}}'
	),
	(
		'{"v":1,"type":"query","id":"%s","sent_at":"%s","body":{"query_id":"q-1",'
		+ '"call_id":"call-1","character_id":"don-fax","question":"how hot is he?"}}'
	),
	(
		'{"v":1,"type":"error","id":"%s","sent_at":"%s","body":{"code":"bad_token",'
		+ '"message":"token mismatch"}}'
	),
]
const HELLO: String = (
	'{"v":1,"type":"hello","id":"%s","sent_at":"%s","body":{"game_id":"gtai","protocol":1,'
	+ '"verbs":[{"verb":"pay","args":{"amount":"int"}}],"limits":{"max_pay_amount":0}}}'
)


func _parsed(text: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(text)
	return parsed if parsed is Dictionary else {"unparsed": text}


func test_every_incoming_fixture_decodes_and_re_encodes_to_the_same_json() -> void:
	for fixture: String in INCOMING:
		var text: String = fixture % [ID, AT]
		var env: Dictionary = RingsideEnvelope.decode(text)
		assert_false(env.is_empty(), text)
		if env.is_empty():
			continue
		var body: Dictionary = env["body"]
		var type: String = env["type"]
		var id: String = env["id"]
		var at: String = env["sent_at"]
		var again: String = RingsideEnvelope.encode(type, body, id, at)
		assert_eq(_parsed(again), _parsed(text))


func test_an_outgoing_hello_round_trips_when_outgoing_types_are_known() -> void:
	var text: String = HELLO % [ID, AT]
	assert_true(RingsideEnvelope.decode(text).is_empty(), "the game never receives a hello")
	var env: Dictionary = RingsideEnvelope.decode(text, RingsideEnvelope.OUTGOING)
	var body: Dictionary = env.get("body", {})
	assert_eq(_parsed(RingsideEnvelope.encode("hello", body, ID, AT)), _parsed(text))


func test_encode_fills_id_and_sent_at_and_keeps_ints_as_ints() -> void:
	var text: String = RingsideEnvelope.encode("ack", {"ids": ["a"]})
	assert_false(text.contains("null"))
	assert_true(text.contains('"v":1'))
	var env: Dictionary = RingsideEnvelope.decode(text, RingsideEnvelope.OUTGOING)
	var id: String = env.get("id", "")
	var at: String = env.get("sent_at", "")
	assert_eq(id.length(), 36)
	assert_true(at.ends_with("Z"))


func test_bad_frames_are_dropped() -> void:
	var bad: Array[String] = [
		"not json",
		"[1, 2]",
		'{"v":2,"type":"query","id":"x","sent_at":"%s","body":{}}' % AT,
		'{"v":1,"type":"query","id":"x","sent_at":"%s"}' % AT,
		'{"v":1,"type":"query","id":7,"sent_at":"%s","body":{}}' % AT,
		'{"v":1,"type":"query","id":"x","sent_at":"%s","body":[]}' % AT,
		'{"v":1,"type":"teleport","id":"x","sent_at":"%s","body":{}}' % AT,
	]
	for text: String in bad:
		assert_true(RingsideEnvelope.decode(text).is_empty(), text)


func test_new_ids_are_uuid_v4_and_differ() -> void:
	var re: RegEx = RegEx.create_from_string(
		"^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$"
	)
	var a: String = RingsideEnvelope.new_id()
	assert_not_null(re.search(a), a)
	assert_ne(a, RingsideEnvelope.new_id())


func test_timestamps_are_iso_utc_and_ints_read_from_json_floats() -> void:
	assert_eq(RingsideEnvelope.now_iso(0.0), "1970-01-01T00:00:00Z")
	assert_eq(RingsideEnvelope.now_iso(86400.0 + 61.0), "1970-01-02T00:01:01Z")
	assert_eq(RingsideEnvelope.as_int(50.0), 50)
	assert_eq(RingsideEnvelope.as_int(2.5), -1)
	assert_eq(RingsideEnvelope.as_int("5", 9), 9)
