class_name RingsideStore
extends RefCounted
## What Ringside remembers between runs, in its own rotating GTSV pair (the ProgressStore
## pattern: `<profile>/ringside/{auto_a,auto_b}/state.sav` + `ringside/meta.json`, its own
## SaveWorker, SaveLoader's cold paths). Not in ProgressLedger: its to_dict drops unknown keys.
## Holds the envelope ids already handled (dedupe, capped), the intents waiting for the next
## session, each character's facts / call memory / promises (capped), the session count and the
## sessions delay_contract still holds the payphones for, and this run's settled intents (a Retry
## applies them again: RingsideResettle). Body {schema, version, data}.

const DIR: String = "ringside"
const POINT: String = "ringside"
const SCHEMA: String = "gtai.ringside-store/1"
const VERSION: int = 1

var slots: SaveSlots
var worker: SaveWorker
var processed: Array[String] = []
## {intent_id, verb, args, call_id, character_id} waiting for the next session start.
var pending: Array[Dictionary] = []
## character id -> {facts: [{text, source}], memory: [{at, note}], promises: [{at, by, text}]}
var characters: Dictionary[String, Dictionary] = {}
## {type, body} messages for the bridge not sent yet (results, events), oldest first, capped.
var outbox: Array[Dictionary] = []
## {intent_id, verb, args, tick} per intent accepted in this run (emptied at a fresh Start).
var settled: Array[Dictionary] = []
var sessions: int = 0
var hold_sessions: int = 0
var memory_cap: int = 20
var promises_cap: int = 20
var processed_cap: int = 200


func _init(profile_root: String, config: RingsideConfig = null) -> void:
	slots = SaveSlots.new(profile_root.path_join(DIR))
	worker = SaveWorker.new(slots)
	if config != null:
		memory_cap = config.memory_cap
		promises_cap = config.promises_cap
		processed_cap = config.processed_cap


## Loads the newest readable body (fresh when none or both are bad).
func read() -> void:
	worker.flush()
	var out: SaveLoader.Outcome = SaveLoader.load_latest(slots, accept)
	for line: String in out.lines:
		Log.warn("ringside", line)
	var value: Dictionary = out.value if out.value is Dictionary else {}
	var data: Variant = value.get("data", {})
	var body: Dictionary = data if data is Dictionary else {}
	from_dict(body)


## Queues a write of the current state (a snapshot).
func save() -> void:
	var body: Dictionary = {"schema": SCHEMA, "version": VERSION, "data": to_dict()}
	worker.submit({"point": POINT, "body": body, "meta": {"quest": "ringside"}})


func flush() -> void:
	worker.flush()


func poll() -> void:
	worker.poll()


## SaveLoader's check: a body of this schema and version, else refused.
static func accept(body: Dictionary) -> Variant:
	if body.get("schema") != SCHEMA or not body.get("data") is Dictionary:
		return null
	return body if RingsideEnvelope.as_int(body.get("version")) == VERSION else null


## True once `id` was handled; marks it otherwise (oldest ids fall off past the cap).
func seen(id: String) -> bool:
	if processed.has(id):
		return true
	processed.append(id)
	while processed.size() > processed_cap:
		processed.remove_at(0)
	return false


func add_pending(intent: Dictionary) -> void:
	pending.append(intent)


## The waiting intents, in arrival order; the list is emptied.
func take_pending() -> Array[Dictionary]:
	var out: Array[Dictionary] = pending.duplicate()
	pending.clear()
	return out


## Queues a message for the bridge (the oldest falls off past processed_cap).
func queue(type: String, body: Dictionary) -> void:
	outbox.append({"type": type, "body": body})
	while outbox.size() > processed_cap:
		outbox.remove_at(0)


## This run's settled intents; a fresh run (Start, tick 0) empties them first: an earlier run's
## spends are not this run's.
func run_settled(fresh: bool) -> Array[Dictionary]:
	if fresh:
		settled.clear()
	return settled


## Keeps an accepted outcome of this run (the oldest falls off past processed_cap).
func settle(outcome: Dictionary) -> void:
	if outcome.get("accepted", false) != true or outcome.get("resettled", false) == true:
		return
	var keys: Array[String] = ["intent_id", "verb", "args", "tick"]
	var kept: Dictionary = {}
	for key: String in keys:
		kept[key] = outcome.get(key)
	settled.append(kept.duplicate(true))
	while settled.size() > processed_cap:
		settled.remove_at(0)


func add_fact(who: String, fact: Dictionary) -> void:
	_push(who, "facts", fact, memory_cap)


func add_memory(who: String, at: String, note: String) -> void:
	_push(who, "memory", {"at": at, "note": note}, memory_cap)


func add_promise(who: String, at: String, by: String, text: String) -> void:
	_push(who, "promises", {"at": at, "by": by, "text": text}, promises_cap)


## {facts, memory, promises} of `who` (empty lists when it has none yet).
func character(who: String) -> Dictionary:
	var c: Dictionary = characters.get(who, {})
	return {
		"facts": _list(c, "facts").duplicate(true),
		"memory": _list(c, "memory").duplicate(true),
		"promises": _list(c, "promises").duplicate(true),
	}


func to_dict() -> Dictionary:
	return {
		"processed": processed.duplicate(),
		"pending": pending.duplicate(true),
		"outbox": outbox.duplicate(true),
		"settled": settled.duplicate(true),
		"characters": characters.duplicate(true),
		"sessions": sessions,
		"hold_sessions": hold_sessions,
	}


func from_dict(d: Dictionary) -> void:
	processed.assign(_list(d, "processed").filter(func(v: Variant) -> bool: return v is String))
	pending.assign(_list(d, "pending").filter(func(v: Variant) -> bool: return v is Dictionary))
	outbox.assign(_list(d, "outbox").filter(func(v: Variant) -> bool: return v is Dictionary))
	settled.assign(_list(d, "settled").filter(func(v: Variant) -> bool: return v is Dictionary))
	characters.clear()
	var raw: Variant = d.get("characters", {})
	var chars: Dictionary = raw if raw is Dictionary else {}
	for who: Variant in chars:
		if who is String and chars[who] is Dictionary:
			characters[who] = chars[who]
	sessions = maxi(RingsideEnvelope.as_int(d.get("sessions"), 0), 0)
	hold_sessions = maxi(RingsideEnvelope.as_int(d.get("hold_sessions"), 0), 0)


func _push(who: String, key: String, item: Dictionary, cap: int) -> void:
	var c: Dictionary = characters.get(who, {})
	var items: Array = _list(c, key)
	items.append(item)
	while items.size() > cap:
		items.remove_at(0)
	c[key] = items
	characters[who] = c


static func _list(d: Dictionary, key: String) -> Array:
	var raw: Variant = d.get(key, [])
	return raw if raw is Array else []
