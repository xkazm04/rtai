class_name LastKillNeed
extends RefCounted
## n33 fight 01a (dev only): per kill, the ticks its death needs to finish playing, measured
## from the sim where the sim holds it and read from the data tables where only the view does.
## needed = max(table ticks, gib settle). Table ticks: hitstop + grind, stand + crumble, the
## row's track end, cells / loose / whirl / writhe / arc ticks (smoke_ticks is residue, not the
## death). Gib settle: every piece of the kill at rest (GibSim.at_rest). A kill with no signature
## row plays the standard death: death_* len_s (0.45 to 1.3 s), taken as GENERIC_TICKS (0.8 s,
## the blast death) or ROBOT_TICKS (0.9 s, death_robot) for a machine.

const TABLE: String = "res://data/tables/signature_kills.json"
const GENERIC_TICKS: int = 48
const ROBOT_TICKS: int = 54
const FX_KEYS: PackedStringArray = [
	"cells_ticks", "loose_ticks", "whirl_ticks", "writhe_ticks", "arc_ticks", "slide_ticks"
]

var records: Array[LastKillRec] = []
var _gibs: GibSim = null
var _rows: Dictionary[String, Dictionary] = {}


func _init(gibs: GibSim) -> void:
	_gibs = gibs
	var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TABLE))
	var kills: Array = parsed.kills
	for row: Dictionary in kills:
		var id: String = row.id
		_rows[id] = row


func record(victim: int, tick: int) -> LastKillRec:
	for r: LastKillRec in records:
		if r.victim == victim and r.tick == tick:
			return r
	var fresh: LastKillRec = LastKillRec.new()
	fresh.tick = tick
	fresh.victim = victim
	records.append(fresh)
	return fresh


func on_landed(victim: Fighter, weapon: StringName, tick: int) -> void:
	var r: LastKillRec = record(victim.id, tick)
	r.weapon = String(weapon)
	if r.row == "generic" and victim.machine:
		r.table = ROBOT_TICKS


func on_killed(victim: int, serial: int, row: SignatureKill, tick: int) -> void:
	var r: LastKillRec = record(victim, tick)
	r.row = String(row.id)
	r.serial = serial
	var base: String = r.row.trim_suffix("_%s" % row.victim) if row.victim != &"" else r.row
	r.table = table_ticks(base)
	r.settle = -1


func table_ticks(id: String) -> int:
	var row: Dictionary = _rows.get(id, {})
	var hit: int = _n(row, "hitstop_ticks") + _n(row, "grind_ticks")
	var most: int = maxi(hit, _n(row, "stand_ticks") + _n(row, "crumble_ticks"))
	var track: Array = row.get("track", [])
	if not track.is_empty():
		var last: Array = track[-1]
		var end: int = last[0]
		most = maxi(most, end)
	var fx: Dictionary = row.get("fx", {})
	for key: String in FX_KEYS:
		most = maxi(most, _n(fx, key))
	return most


func _n(d: Dictionary, key: String) -> int:
	var v: float = d.get(key, 0.0)
	return roundi(v)


## Called after each tick: a gib kill settles when none of its pieces moves any more.
func sample(tick: int) -> void:
	for r: LastKillRec in records:
		if r.settle >= 0:
			continue
		var age: int = tick - r.tick
		if age < r.table or _moving(r.serial):
			continue
		r.settle = age


## A kill still moving when the clock stopped (the old behaviour freezes the world): its settle
## is run ahead on a copy of the pool (no wall pushes), after the hit-stop still owed.
func settle_ahead(r: LastKillRec, now: int, hitstop_left: int) -> void:
	if r.settle >= 0:
		return
	var copy: GibSim = GibSim.new()
	copy.pos = _gibs.pos.duplicate()
	copy.vel = _gibs.vel.duplicate()
	copy.z = _gibs.z.duplicate()
	copy.vz = _gibs.vz.duplicate()
	copy.ang = _gibs.ang.duplicate()
	copy.spin = _gibs.spin.duplicate()
	copy.piece = _gibs.piece.duplicate()
	copy.kill_of = _gibs.kill_of.duplicate()
	copy.bounce = _gibs.bounce.duplicate()
	copy.drag = _gibs.drag.duplicate()
	copy.wait = _gibs.wait.duplicate()
	var ahead: int = hitstop_left
	while _moving(r.serial, copy) and ahead < 1800:
		copy.step()
		ahead += 1
	r.settle = now - r.tick + ahead


func _moving(serial: int, pool: GibSim = _gibs) -> bool:
	for i: int in GibSim.CAPACITY:
		if pool.kill_of[i] == serial and not pool.at_rest(i):
			return true
	return false


## The kill with the latest tick at or before `tick` (the longest need on a shared tick).
func last_before(tick: int) -> LastKillRec:
	var best: LastKillRec = null
	for r: LastKillRec in records:
		if r.tick > tick:
			continue
		if (
			best == null
			or r.tick > best.tick
			or (r.tick == best.tick and r.needed() > best.needed())
		):
			best = r
	return best
