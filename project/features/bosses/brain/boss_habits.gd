class_name BossHabits
extends RefCounted
## How Rivet has been playing this fight (--boss-brain): a level 0..1 per habit that rises while
## its condition holds (boss_brain.json `when`) and halves every half-life once it stops. The
## picker weighs attack rows by them (`answers`), the default movement dashes at a kiter.

const KITE: StringName = &"kite"
const ORBIT: StringName = &"orbit"
const TURTLE: StringName = &"turtle"
const HIDE: StringName = &"hide"
const ROLL_SPAM: StringName = &"roll_spam"
const HUG: StringName = &"hug"
const RUSH: StringName = &"rush"
## Rivet in the boss's rear 120 degrees (the boss turns, so it can hold): rows answer it.
const BEHIND: StringName = &"behind"
const IDS: Array[StringName] = [KITE, ORBIT, TURTLE, HIDE, ROLL_SPAM, HUG, RUSH, BEHIND]

## The boss's body radius (BossHook hands it in each tick): hug is measured to his skin.
var body_r: float = 0.0
var table: BossBrainTable
## n43: a floor under a level the lasting record vouches for (BossMind); empty = none.
var lasting: Dictionary[StringName, float] = {}
var _level: Dictionary[StringName, float] = {}
var _peak: Dictionary[StringName, float] = {}


func _init(p_table: BossBrainTable = BossBrainTable.shipped()) -> void:
	table = p_table
	for id: StringName in IDS:
		_level[id] = 0.0
		_peak[id] = 0.0


func step(read: BossRead) -> void:
	for id: StringName in IDS:
		var v: float = _level[id]
		if id == ROLL_SPAM:
			v = minf(v + table.when["roll_bump"], 1.0) if read.rolled else v * table.keep[id]
		elif holds(id, read):
			v = minf(v + table.rise[id], 1.0)
		else:
			v *= table.keep[id]
		_level[id] = v
		_peak[id] = maxf(_peak[id], v)


## Whether `read` shows the habit this tick.
func holds(id: StringName, read: BossRead) -> bool:
	var w: Dictionary[String, float] = table.when
	var ring: bool = read.dist >= w["orbit_min_m"] and read.dist <= w["orbit_max_m"]
	var shows: Dictionary[StringName, bool] = {
		KITE: read.dist >= w["kite_min_m"],
		ORBIT: ring and absf(read.orbit_dps) >= w["orbit_min_dps"],
		TURTLE: read.guarding,
		HIDE: read.los_blocked,
		HUG: read.dist - body_r <= w["hug_max_m"],
		RUSH: read.closing >= w["rush_min_mps"] and read.dist <= w["rush_max_m"],
		BEHIND: read.behind,
	}
	return shows.get(id, false)


func level(id: StringName) -> float:
	var now: float = _level.get(id, 0.0)
	var known: float = lasting.get(id, 0.0)
	return maxf(now, known)


## The strongest habit, or &"" while none has reached the floor.
func top() -> StringName:
	var best: StringName = &""
	var most: float = table.level_floor
	for id: StringName in IDS:
		if _level[id] >= most and (_level[id] > most or best == &""):
			best = id
			most = _level[id]
	return best


## The fight's peak per habit (BossHook telemetry, `brain.habit_peaks`).
func telemetry() -> Dictionary:
	var out: Dictionary = {}
	for id: StringName in IDS:
		out[String(id)] = snappedf(_peak[id], 0.01)
	return out


func write_state(out: StreamPeerBuffer) -> void:
	for id: StringName in IDS:
		out.put_float(_level[id])
