class_name RingsideEnvelope
extends RefCounted
## Ringside protocol v1 envelopes: `{"v":1,"type","id","sent_at","body"}`, one JSON text frame
## each. Read with the JSON class only (SEC-02) and every field checked; absent optional values
## are omitted, never null. Ids are UUID v4 from Crypto (not a sim RNG: wire only), and sent_at
## is the wall clock in UTC, the one place this feature reads it (never for the sim).

const VERSION: int = 1
## Message types the bridge may send the game (protocol v1, bridge -> game).
const INCOMING: PackedStringArray = ["welcome", "intent", "call_summary", "query", "error"]
## Message types the game sends (protocol v1, game -> bridge).
const OUTGOING: PackedStringArray = [
	"hello", "character_sheet", "world_event", "intent_result", "query_result", "ack"
]


## One frame of text. `id` and `sent_at` default to a fresh UUID and the clock's now.
static func encode(type: String, body: Dictionary, id: String = "", sent_at: String = "") -> String:
	var frame: Dictionary = {
		"v": VERSION,
		"type": type,
		"id": id if id != "" else new_id(),
		"sent_at": sent_at if sent_at != "" else now_iso(),
		"body": body,
	}
	return JSON.stringify(frame)


## The envelope as a Dictionary ({} when the text is not a valid v1 envelope of a known
## incoming type; the reason is logged).
static func decode(text: String, known: PackedStringArray = INCOMING) -> Dictionary:
	var parser: JSON = JSON.new()
	if parser.parse(text) != OK or not parser.data is Dictionary:
		Log.warn("ringside", "dropped a frame that is not a JSON object")
		return {}
	var d: Dictionary = parser.data
	var v: Variant = d.get("v")
	var ok_v: bool = as_int(v) == VERSION
	var type: Variant = d.get("type")
	var id: Variant = d.get("id")
	var body: Variant = d.get("body")
	if not ok_v or not type is String or not id is String or not body is Dictionary:
		Log.warn("ringside", "dropped a frame that is not a v1 envelope")
		return {}
	var type_name: String = type
	if not known.has(type_name):
		Log.warn("ringside", "dropped an envelope of unknown type %s" % type_name)
		return {}
	return d


## A UUID v4 string (random bytes from Crypto; wire ids only).
static func new_id() -> String:
	var b: PackedByteArray = Crypto.new().generate_random_bytes(16)
	b[6] = (b[6] & 0x0F) | 0x40
	b[8] = (b[8] & 0x3F) | 0x80
	var h: String = b.hex_encode()
	return (
		"%s-%s-%s-%s-%s"
		% [h.substr(0, 8), h.substr(8, 4), h.substr(12, 4), h.substr(16, 4), h.substr(20)]
	)


## ISO-8601 UTC for `unix` seconds (now when negative), e.g. 2026-12-07T09:30:00Z.
static func now_iso(unix: float = -1.0) -> String:
	var at: float = unix if unix >= 0.0 else Time.get_unix_time_from_system()
	return Time.get_datetime_string_from_unix_time(int(at)) + "Z"


## A JSON number as an int (JSON numbers arrive as floats, DAT-05); `fallback` otherwise.
static func as_int(value: Variant, fallback: int = -1) -> int:
	if value is int:
		return value
	if value is float:
		var f: float = value
		return int(f) if f == floorf(f) else fallback
	return fallback
