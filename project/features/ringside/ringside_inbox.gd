class_name RingsideInbox
extends RefCounted
## What a new (not yet seen) `intent` or `call_summary` leaves in RingsideStore. An intent waits
## as PENDING for the next session start (the game decides then, on a tick boundary); a call
## summary leaves its memory notes and promises on that character (capped by the store).


static func keep(type: String, body: Dictionary, store: RingsideStore, at: String = "") -> void:
	if type == "intent":
		store.add_pending(intent_of(body))
		return
	var who: String = str(body.get("character_id", ""))
	var when: String = at if at != "" else RingsideEnvelope.now_iso()
	for note: Variant in _list(body, "memory_notes"):
		store.add_memory(who, when, str(note))
	for raw: Variant in _list(body, "promises"):
		var promise: Dictionary = raw if raw is Dictionary else {}
		var by: String = str(promise.get("by", ""))
		if by in ["player", "character"]:
			store.add_promise(who, when, by, str(promise.get("text", "")))


## The pending record of an intent body (the fields the session needs, nothing else).
static func intent_of(body: Dictionary) -> Dictionary:
	var raw: Variant = body.get("args", {})
	return {
		"intent_id": str(body.get("intent_id", "")),
		"call_id": str(body.get("call_id", "")),
		"character_id": str(body.get("character_id", "")),
		"verb": str(body.get("verb", "")),
		"args": raw if raw is Dictionary else {},
	}


## The intent_result body of an applied outcome (protocol v1).
static func result_of(outcome: Dictionary) -> Dictionary:
	return {
		"intent_id": str(outcome.get("intent_id", "")),
		"accepted": outcome.get("accepted", false) == true,
		"reason": str(outcome.get("reason", "")),
		"new_facts": outcome.get("new_facts", []),
	}


static func _list(d: Dictionary, key: String) -> Array:
	var raw: Variant = d.get(key, [])
	return raw if raw is Array else []
