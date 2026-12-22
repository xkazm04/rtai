class_name RunMemory
extends RefCounted
## What one run of this launch leaves for the next one (n43: what a boss learned of the player),
## by key. It lives in the process only: nothing is saved, a new launch starts empty. A ReplayLog
## takes a snapshot when its recording starts and SimLoop.replay puts that snapshot back for the
## playback, so a run that began with a memory replays exactly (SIM-05). Values are plain
## dictionaries of strings and whole numbers, so the tape's JSON keeps them bit for bit.

const META: StringName = &"carried"

static var _kept: Dictionary = {}


## What was kept under `key` (a copy), or {}.
static func of(key: String) -> Dictionary:
	var v: Variant = _kept.get(key)
	if not v is Dictionary:
		return {}
	var d: Dictionary = v
	return d.duplicate(true)


static func keep(key: String, value: Dictionary) -> void:
	_kept[key] = value.duplicate(true)


static func forget(key: String) -> void:
	@warning_ignore("return_value_discarded")
	_kept.erase(key)


## Everything kept now (a copy): the tape header's `carried`.
static func snapshot() -> Dictionary:
	return _kept.duplicate(true)


## Puts a snapshot back in place of everything kept.
static func restore(all: Dictionary) -> void:
	_kept = all.duplicate(true)


## A new recording: it remembers what was kept when it began.
static func stamp(log: ReplayLog) -> void:
	log.set_meta(META, snapshot())


## The playback starts from what the tape's run started from.
static func play(log: ReplayLog) -> void:
	var all: Dictionary = log.get_meta(META, {})
	restore(all)


## A saved tape's header: its own memory, not this launch's.
static func read(log: ReplayLog, d: Dictionary) -> void:
	var v: Variant = d.get("carried")
	log.set_meta(META, v if v is Dictionary else {})


## `tape` with the memory in it; a run that began with none keeps its tape as it was.
static func write(log: ReplayLog, tape: Dictionary) -> Dictionary:
	var all: Dictionary = log.get_meta(META, {})
	if not all.is_empty():
		tape["carried"] = all
	return tape
