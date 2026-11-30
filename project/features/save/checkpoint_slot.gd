class_name CheckpointSlot
extends RefCounted
## Reads a checkpoint back out of a save slot's body (the dictionary `Checkpoint.to_dict()` put
## there). Goes through `Checkpoint.from_json`, so every field is validated by the one reader,
## then bounds what loading would cost: a slot whose hash is right can still ask for a replay of
## a billion ticks (a bug in a future writer, a hand edit with the hash recomputed), and that
## must be refused, not run. The container's hash guards against damage, not against intent.

## Six hours of play at 60 Hz. A longer replay is refused (no quest approaches it).
const MAX_TICK: int = 6 * 3600 * 60


## The Checkpoint in `body`, or null (reason logged) when it is not a valid, affordable one.
static func read(body: Dictionary) -> Checkpoint:
	var cp: Checkpoint = Checkpoint.from_json(JSON.stringify(body))
	if cp == null:
		return null
	var why: String = _build_error(cp)
	if why == "":
		why = _bounds_error(cp)
	if why != "":
		Log.warn("save", "checkpoint refused: %s" % why)
		return null
	return cp


## Another build re-simulates the tape under other rules and misses the hash. Name that before any
## replay, so a save from before a rules change never reads as a damaged or tampered one.
static func _build_error(cp: Checkpoint) -> String:
	var here: String = ReplayLog.build_id()
	if cp.build == Checkpoint.UNKNOWN_BUILD or cp.build == here:
		return ""
	return "build mismatch: written by %s, this is %s" % [cp.build, here]


static func _bounds_error(cp: Checkpoint) -> String:
	if cp.tick > MAX_TICK:
		return "tick %d is past the %d-tick replay cap" % [cp.tick, MAX_TICK]
	var previous: int = -1
	for t: int in cp.input_ticks:
		if t <= previous or t >= cp.tick:
			return "input tape out of order or past the checkpoint tick"
		previous = t
	return ""
