class_name WalkInCrowd
extends RefCounted
## n45 spread-in: how bunched one wave is when it arrives. Two windows of 3 s: from the wave's
## first tick, and from the tick its first man can be seen. In each, over the living members: how
## near a man's nearest comrade is, and in how many ticks three stand within 2 m of each other.
## Also the sides they start from (quarters round Rivet), when each first comes within NEAR_M of
## him and from which side, and how many of them his first blow hits.

const WINDOW: int = 3 * SimClock.TICK_RATE
const TRIO_M: float = 2.0
const NEAR_M: float = 9.0
## One blow lands on everybody it hits within this.
const BLOW_TICKS: int = 12


class Span:
	var ticks: int = 0
	var trio: int = 0
	var gaps: PackedFloat32Array = []
	## The kinds of the first three found in a tick -> ticks.
	var who: Dictionary[String, int] = {}

	func add(spots: PackedVector2Array, kinds: PackedStringArray) -> void:
		ticks += 1
		var three: PackedInt32Array = WalkInCrowd.trio_of(spots)
		if not three.is_empty():
			trio += 1
			var names: PackedStringArray = []
			for i: int in three:
				@warning_ignore("return_value_discarded")
				names.append(kinds[i])
			names.sort()
			var key: String = " ".join(names)
			who[key] = who.get(key, 0) + 1
		for i: int in spots.size():
			var near: float = INF
			for k: int in spots.size():
				if k != i:
					near = minf(near, spots[i].distance_to(spots[k]))
			if is_finite(near):
				@warning_ignore("return_value_discarded")
				gaps.append(near)

	func to_dict() -> Dictionary:
		gaps.sort()
		var n: int = gaps.size()
		@warning_ignore("integer_division")
		return {
			"ticks": ticks,
			"trio": trio,
			"who": who,
			"gap_m": snappedf(gaps[n / 2], 0.01) if n > 0 else -1.0,
			"gap_low_m": snappedf(gaps[n / 10], 0.01) if n > 0 else -1.0,
		}


var from_start: Span = Span.new()
var from_seen: Span = Span.new()
## Side (0 east, 1 south, 2 west, 3 north) -> men, where they start and where they come close.
var sides: Dictionary[int, int] = {}
var near_sides: Dictionary[int, int] = {}
## Seconds until each man was within NEAR_M of Rivet, in that order.
var near_s: Array[float] = []
## Members hit by Rivet's first blow by hand (-1: none yet).
var blow: int = -1
## Fighter id -> his kind, where he started from Rivet, and the seconds he came, was first within
## his own reach and fell (-1: not yet); `last` is where on the street he stood last.
var men: Dictionary[int, Dictionary] = {}
var _blow_tick: int = -1
var _hit: Dictionary[int, bool] = {}
var _near: Dictionary[int, bool] = {}
var _came: Dictionary[int, bool] = {}


static func side(off: Vector2) -> int:
	return posmod(roundi(off.angle() / (PI * 0.5)), 4)


## The first three that stand within TRIO_M of each other (empty: none).
static func trio_of(spots: PackedVector2Array) -> PackedInt32Array:
	for a: int in spots.size():
		for b: int in range(a + 1, spots.size()):
			if spots[a].distance_to(spots[b]) > TRIO_M:
				continue
			for c: int in range(b + 1, spots.size()):
				if maxf(spots[c].distance_to(spots[a]), spots[c].distance_to(spots[b])) <= TRIO_M:
					return PackedInt32Array([a, b, c])
	return PackedInt32Array()


func _note(foe: Fighter, off: Vector2, reach_m: float, age: int) -> void:
	var now: float = snappedf(age * SimClock.TICK_DT, 0.01)
	if not men.has(foe.id):
		var at: Array[float] = [snappedf(off.x, 0.1), snappedf(off.y, 0.1)]
		var kind: String = String(foe.archetype)
		men[foe.id] = {"kind": kind, "at": at, "came": now, "reach": -1.0, "fell": -1.0}
	var man: Dictionary = men[foe.id]
	if foe.alive():
		man["last"] = [snappedf(foe.pos.x, 0.1), snappedf(foe.pos.y, 0.1)]
	if man["reach"] < 0.0 and off.length() <= reach_m:
		man["reach"] = now
	if man["fell"] < 0.0 and not foe.alive():
		man["fell"] = now


func sample(
	wave: GauntletLiveWave, rivet: Vector2, half: Vector2, age: int, roster: EnemyRoster
) -> void:
	var spots: PackedVector2Array = []
	var kinds: PackedStringArray = []
	var seen: bool = from_seen.ticks > 0
	for foe: Fighter in wave.members:
		var off: Vector2 = foe.pos - rivet
		_note(foe, off, roster.archetype(foe.archetype).attack_m, age)
		if not _came.has(foe.id):
			_came[foe.id] = true
			sides[side(off)] = sides.get(side(off), 0) + 1
		if not foe.alive():
			continue
		@warning_ignore("return_value_discarded")
		spots.append(foe.pos)
		@warning_ignore("return_value_discarded")
		kinds.append(String(foe.archetype))
		seen = seen or (absf(off.x) < half.x and absf(off.y) < half.y)
		if off.length() < NEAR_M and not _near.has(foe.id):
			_near[foe.id] = true
			near_sides[side(off)] = near_sides.get(side(off), 0) + 1
			near_s.append(snappedf(age * SimClock.TICK_DT, 0.01))
	if age < WINDOW:
		from_start.add(spots, kinds)
	if seen and from_seen.ticks < WINDOW:
		from_seen.add(spots, kinds)


## A blow of Rivet's hands on a member, at `tick`.
func struck(foe: Fighter, tick: int) -> void:
	if _blow_tick < 0:
		_blow_tick = tick
	if tick < _blow_tick + BLOW_TICKS and _came.has(foe.id):
		_hit[foe.id] = true
		blow = _hit.size()


func to_dict() -> Dictionary:
	return {
		"from_start": from_start.to_dict(),
		"from_seen": from_seen.to_dict(),
		"sides": sides,
		"near_sides": near_sides,
		"near_s": near_s,
		"blow": blow,
		"men": men.values(),
	}
