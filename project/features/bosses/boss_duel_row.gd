class_name BossDuelRow
extends RefCounted
## n39 unify (boss_duel.json, read only under --duel-stack): one owner per concern per boss.
## The shared layers (BossTrack, BossDefence) supply the mechanism; this row says whose feel a
## tell, a dropped swing, the time between blows, a perfect parry and a stream of hits are.

const PATH: String = "res://data/tables/boss_duel.json"
const SCHEMA: String = "gtai.boss_duel/1"
const OWN: StringName = &"own"
const SHARED: StringName = &"shared"
const OPENING: StringName = &"opening"
const BRACE: StringName = &"brace"

static var _rows: Dictionary[StringName, BossDuelRow] = {}

var id: StringName = &""
## Who aims and locks a tell: OWN (the boss script, its per-blow locks) or SHARED (BossTrack).
var windup: StringName = SHARED
## Who drops a swing Rivet has left: OWN (the boss script) or SHARED (BossTrack's check).
var check: StringName = SHARED
## Who moves him between blows when his script stands: OWN (nobody else) or SHARED.
var between: StringName = SHARED
## What a perfect parry or roll does: OWN (his own reel, held longer) or OPENING (BossDefence).
var perfect: StringName = OPENING
## OWN: the ticks his recovery is held open on top of his own reel, and the factor on the
## stance cost of a perfectly timed parry.
var perfect_hold: int = 0
var perfect_k: float = 1.0
## Who answers a stream of hits: OWN (his poise or break-out) or BRACE (BossDefence), and
## the contacts in a row that raise the brace on THIS boss (his own number, not a global).
var stream: StringName = BRACE
var brace_hits: int = 3
## Ticks his recovery lasts at least after a timed parry (the reel floor; 0 = his own length).
var parried: int = 0


## The boss's row under the stack; null with the stack off or for a boss without a row (the
## layers then behave as they do alone).
static func of(boss: StringName) -> BossDuelRow:
	return shipped(boss) if DuelStack.on() else null


static func shipped(boss: StringName) -> BossDuelRow:
	if _rows.is_empty():
		_rows = read(DataTable.open(PATH, SCHEMA))
	return _rows.get(boss)


static func read(t: DataTable) -> Dictionary[StringName, BossDuelRow]:
	var out: Dictionary[StringName, BossDuelRow] = {}
	var rows: Dictionary = t.object(t.raw, "bosses")
	for key: String in rows:
		var data: Dictionary = t.object(rows, key)
		var row: BossDuelRow = BossDuelRow.new()
		row.id = StringName(t.text(data, "id"))
		row.windup = _one(t, data, "windup", [OWN, SHARED])
		row.check = _one(t, data, "check", [OWN, SHARED])
		row.between = _one(t, data, "between", [OWN, SHARED])
		row.perfect = _one(t, data, "perfect", [OWN, OPENING])
		row.perfect_hold = BossAttack.ticks(t.num(data, "perfect_hold_s"))
		row.perfect_k = t.num(data, "perfect_k")
		row.stream = _one(t, data, "stream", [OWN, BRACE])
		row.brace_hits = t.integer(data, "brace_hits")
		row.parried = BossAttack.ticks(t.num(data, "parried_s"))
		if String(row.id) != key:
			Log.warn("bosses", "boss_duel.json: row %s carries id %s" % [key, row.id])
			return {}
		out[row.id] = row
	if not t.ok():
		Log.warn("bosses", "boss_duel.json: %s" % ", ".join(t.errors()))
		out.clear()
	return out


static func _one(t: DataTable, d: Dictionary, key: String, ok: Array[StringName]) -> StringName:
	var v: StringName = StringName(t.text(d, key))
	if v not in ok:
		Log.warn("bosses", "boss_duel.json: %s = %s is not one of %s" % [key, v, ok])
		return ok[0]
	return v
