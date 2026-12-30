class_name SpellFaults
extends RefCounted
## n45 city-spell (dev): the list of what a player would notice, one line a fault: its kind, the
## second it showed, who, where, and how long it went on.

## A fault of these kinds breaks the picture; the others are only counted.
const SEEN: Array[String] = [
	"car_in_car",
	"car_in_wall",
	"askew",
	"standoff",
	"spin",
	"treadmill",
	"jitter",
	"person_in_car",
	"person_in_person",
	"comes",
	"goes",
	"run_over"
]
const MAX_LINES: int = 160

var now: float = 0.0  # the second of this look
var lines: Array[Dictionary] = []
var counts: Dictionary[String, int] = {}
var seconds: Dictionary[String, float] = {}
var _open: Dictionary[String, Dictionary] = {}
var _held: Dictionary[String, float] = {}
var _at: Dictionary[String, float] = {}  # when each was last named


## The fault `kind` of `who` shows now, at `at`; it counts once it has shown for `after` seconds.
## Called on every look it is there; end() closes those that were not named.
func see(kind: String, who: String, at: Vector2, after: float, note: String) -> void:
	var key: String = kind + ":" + who
	_held[key] = _held.get(key, 0.0) + SpellEyes.DT
	if _held[key] < after:
		_at[key] = now
		return
	seconds[kind] = seconds.get(kind, 0.0) + SpellEyes.DT
	if not _open.has(key):
		counts[kind] = counts.get(kind, 0) + 1
		var line: Dictionary = {"k": kind, "t": snappedf(now, 0.1), "who": who, "s": 0.0}
		line["at"] = [snappedf(at.x, 0.1), snappedf(at.y, 0.1)]
		line["note"] = note
		if lines.size() < MAX_LINES:
			lines.append(line)
		_open[key] = line
	_open[key]["s"] = snappedf(_held[key], 0.1)
	_at[key] = now


## After a look: whatever was not named in it is over.
func end() -> void:
	for key: String in _at.keys():
		if _at[key] < now:
			_forget(key)


func _forget(key: String) -> void:
	@warning_ignore_start("return_value_discarded")
	_at.erase(key)
	_held.erase(key)
	_open.erase(key)
	@warning_ignore_restore("return_value_discarded")


## Seconds until the first fault a player would notice; -1 when there was none.
func first() -> float:
	var best: float = INF
	for line: Dictionary in lines:
		if line["k"] in SEEN:
			var t: float = line["t"]
			best = minf(best, t)
	return best if best != INF else -1.0


func to_dict() -> Dictionary:
	return {"first": first(), "counts": counts, "seconds": seconds, "lines": lines}
