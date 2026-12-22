class_name BossMemory
extends RefCounted
## What a boss knows of the player (n43, --bossmind-n43): faded counts of finished exchanges, one
## model for all five bosses. Whole thousandths, never floats: the counts cross fights and tapes
## (RunMemory) and must come back bit for bit.

const ONE: int = 1000

## How Rivet met a blow (BossExchange.answer).
const PARRY: StringName = &"parry"
const BLOCK: StringName = &"block"
const ROLL: StringName = &"roll"
const STEP: StringName = &"step"
const TOOK: StringName = &"took"
const ANSWERS: Array[StringName] = [PARRY, BLOCK, ROLL, STEP, TOOK]
## Which way he left it, by his own hand as he faces the boss (RIGHT = side +1 of BossBet): AWAY =
## back or through.
const LEFT: StringName = &"left"
const RIGHT: StringName = &"right"
const AWAY: StringName = &"away"
const SIDES: Array[StringName] = [LEFT, RIGHT, AWAY]
## On a held blow: he pressed on the count of the tell, or waited for the release.
const COUNT: StringName = &"count"
const RELEASE: StringName = &"release"
const BEATS: Array[StringName] = [COUNT, RELEASE]

## His answers to a blow a parry takes, and to one it does not (another question: a parrier has to
## do something else there).
var answers: Dictionary[StringName, int] = {}
var others: Dictionary[StringName, int] = {}
var sides: Dictionary[StringName, int] = {}
var beats: Dictionary[StringName, int] = {}
## By attack id: blows thrown at him, and those that got through.
var tries: Dictionary[StringName, int] = {}
var lands: Dictionary[StringName, int] = {}


func _init() -> void:
	_clear(answers, ANSWERS)
	_clear(others, ANSWERS)
	_clear(sides, SIDES)
	_clear(beats, BEATS)


## One more `id` in `group`; what was there fades by `keep` (thousandths) first.
static func add(group: Dictionary[StringName, int], id: StringName, keep: int) -> void:
	scale(group, keep)
	group[id] = _n(group, id) + ONE


static func scale(group: Dictionary[StringName, int], keep: int) -> void:
	for id: StringName in group:
		group[id] = group[id] * keep / ONE


static func total(group: Dictionary[StringName, int]) -> int:
	var sum: int = 0
	for id: StringName in group:
		sum += group[id]
	return sum


## The share of `id` in `group`, with `prior` imagined exchanges spread evenly over the ids (so two
## or three in a row are not yet a habit).
static func share(group: Dictionary[StringName, int], id: StringName, prior: float) -> float:
	var n: float = float(group.size())
	var p: float = prior * float(ONE)
	return (float(_n(group, id)) + p / n) / (float(total(group)) + p)


## The answers to blows like `row`.
func met(row: BossAttack) -> Dictionary[StringName, int]:
	return answers if row.parryable else others


## A blow of row `id` ended: it got through, or it did not.
func note_row(id: StringName, through: bool, keep: int) -> void:
	tries[id] = _n(tries, id) * keep / ONE + ONE
	lands[id] = _n(lands, id) * keep / ONE + (ONE if through else 0)


## The smoothed share of `id`'s blows that get through (untried = a half).
func record(id: StringName) -> float:
	return float(_n(lands, id) + ONE) / float(_n(tries, id) + 2 * ONE)


func tried(id: StringName) -> float:
	return float(_n(tries, id)) / float(ONE)


## Everything fades by `keep` (a death, a retry).
func fade(keep: int) -> void:
	for group: Dictionary[StringName, int] in [answers, others, sides, beats, tries, lands]:
		scale(group, keep)


func pack() -> Dictionary:
	return {
		"answers": _plain(answers),
		"beats": _plain(beats),
		"lands": _plain(lands),
		"others": _plain(others),
		"sides": _plain(sides),
		"tries": _plain(tries),
	}


## A memory from pack()'s dictionary (JSON may have turned its numbers into floats).
static func unpack(d: Dictionary) -> BossMemory:
	var m: BossMemory = BossMemory.new()
	_fill(m.answers, d.get("answers"))
	_fill(m.beats, d.get("beats"))
	_fill(m.lands, d.get("lands"))
	_fill(m.others, d.get("others"))
	_fill(m.sides, d.get("sides"))
	_fill(m.tries, d.get("tries"))
	return m


func write_state(out: StreamPeerBuffer) -> void:
	for id: StringName in ANSWERS:
		out.put_32(answers[id])
		out.put_32(others[id])
	for id: StringName in SIDES:
		out.put_32(sides[id])
	for id: StringName in BEATS:
		out.put_32(beats[id])
	var ids: Array[StringName] = tries.keys()
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	for id: StringName in ids:
		out.put_32(tries[id])
		out.put_32(_n(lands, id))


static func _clear(group: Dictionary[StringName, int], ids: Array[StringName]) -> void:
	for id: StringName in ids:
		group[id] = 0


static func _n(group: Dictionary[StringName, int], id: StringName) -> int:
	return group[id] if group.has(id) else 0


static func _plain(group: Dictionary[StringName, int]) -> Dictionary:
	var out: Dictionary = {}
	for id: StringName in group:
		out[String(id)] = group[id]
	return out


static func _fill(group: Dictionary[StringName, int], from: Variant) -> void:
	if not from is Dictionary:
		return
	var d: Dictionary = from
	for key: Variant in d:
		var v: Variant = d[key]
		if v is int or v is float:
			var n: float = v
			group[StringName(str(key))] = maxi(roundi(n), 0)
