class_name TorqueRead
extends RefCounted
## What Torque has learned about this Rivet (--boss-brain only; torque.json `read`): how he
## answers a blow (PARRY it, BLOCK it, ROLL it, or not at all) over the last read.window blows,
## and which of Torque's own rows get through. When one answer is his HABIT (read.floor of the
## window or more, once read.least blows are in it) a new phrase OPENS on it: against a parrier
## the feint or the delayed hook (a rhythm parry meets air) or the cross no parry turns, against
## a blocker the rivet punch that breaks a guard, against a roller the whirl that outlasts a
## roll. A Rivet who mixes his answers shows no habit; then the row that has been getting through
## comes back (and a row he keeps beating never opens). After a phrase opened on a read the next
## one is the picker's: he answers a habit, he does not become one. No dice: a fight replays.

const PARRY: StringName = &"parry"
const BLOCK: StringName = &"block"
const ROLL: StringName = &"roll"
const PROVEN: StringName = &"proven"
const ANSWERS: Array[StringName] = [PARRY, BLOCK, ROLL]

var tuning: TorqueTuning
## How Rivet met the last read.window blows, oldest first (&"" = he did not answer it).
var recent: Array[StringName] = []
var tries: Dictionary[StringName, int] = {}
var lands: Dictionary[StringName, int] = {}
## Phrases opened on a read, by reason (telemetry).
var opened: Dictionary[StringName, int] = {}
## Why the last opener was chosen (&"" = none).
var why: StringName = &""
## n43: the model every boss shares keeps the record instead (BossMind); null = his own.
var shared: BossMind = null
var _rest: bool = false


func _init(p_tuning: TorqueTuning) -> void:
	tuning = p_tuning


## A blow of his recovered: `answer` is how Rivet met it (&"" = he did not), `landed` whether it
## got through clean. A blow that is not `judged` (a feint: bait, it never lands) keeps no record.
func blow(id: StringName, answer: StringName, landed: bool, judged: bool = true) -> void:
	if judged:
		tries[id] = _n(tries, id) + 1
		lands[id] = _n(lands, id) + int(landed)
	recent.append(answer)
	while recent.size() > tuning.read_window:
		recent.remove_at(0)


## The share of the window Rivet met with `answer` (0 until read.least blows are in it).
func share(answer: StringName) -> float:
	if recent.size() < tuning.read_least:
		return 0.0
	return float(recent.count(answer)) / float(recent.size())


## The share of `id`'s blows that got through, smoothed (no tries = a half).
func record(id: StringName) -> float:
	if shared != null:
		return shared.sees.memory.record(id)
	return float(_n(lands, id) + 1) / float(_n(tries, id) + 2)


## Blows of row `id` behind that record.
func tried(id: StringName) -> float:
	return shared.sees.memory.tried(id) if shared != null else float(_n(tries, id))


## The picker's weight factor for row `id` (BossMoves.pick_k): once `id` has read.fade.tries
## blows behind it, a row Rivet keeps beating (blocked, parried, rolled or dodged) comes out
## less, down to fade.min of its weight; one that gets through fade.full of the time or more keeps
## all of it. What worked on this Rivet comes back, what he beat is dropped. No dice.
func fade(id: StringName) -> float:
	var f: Vector3 = tuning.read_fade
	if shared != null or f.x >= 1.0 or _n(tries, id) < roundi(f.y):
		return 1.0
	return lerpf(f.x, 1.0, clampf(record(id) / maxf(f.z, 0.01), 0.0, 1.0))


## His habit: the answer with read.floor of the window or more, or &"".
func top() -> StringName:
	if shared != null:  # its answer ids are his; a walk out or a blow taken opens nothing
		return shared.sees.answer() if shared.sees.answer() in ANSWERS else &""
	var best: StringName = &""
	var most: float = tuning.read_floor
	for id: StringName in ANSWERS:
		if share(id) >= most:
			best = id
			most = share(id)
	return best


## The row that opens the next phrase out of `ready` (rows in reach and off cooldown), or &""
## (the picker's own choice). Sets `why`.
func opener(ready: Array[StringName]) -> StringName:
	why = &""
	if _rest:  # the phrase after a read is the picker's
		_rest = false
		return &""
	why = top()
	if why != &"":
		for id: StringName in tuning.read_vs(why):
			if id in ready:
				return _open(id)
	why = PROVEN
	var best: StringName = &""
	var most: float = tuning.read_proven
	for id: StringName in ready:
		if tried(id) >= tuning.read_proven_tries and record(id) > most:
			best = id
			most = record(id)
	if best != &"":
		return _open(best)
	why = &""
	return &""


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(recent.size())
	for id: StringName in ANSWERS:
		out.put_32(recent.count(id))
	out.put_32(int(_rest))


func _open(id: StringName) -> StringName:
	opened[why] = _n(opened, why) + 1
	_rest = true
	return id


static func _n(counts: Dictionary[StringName, int], id: StringName) -> int:
	return counts[id] if counts.has(id) else 0
