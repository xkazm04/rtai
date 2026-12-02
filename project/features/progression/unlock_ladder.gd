class_name UnlockLadder
extends RefCounted
## wk 02 CL-13: the workshop's rows from progression.json (`gtai.progression/1`): re-roll
## tokens, next-wave intel, a loadout slot, hull (+5 % max HP a rank, 3 ranks: the only raw
## power) and a starting ghost. A row may require another; refs are checked at load.

const KINDS: Array[String] = ["reroll_token", "intel_wave", "loadout_slot", "hull", "ghost_start"]

var rows: Array[Dictionary] = []
var errors: Array[String] = []


static func shipped() -> UnlockLadder:
	var ladder: UnlockLadder = UnlockLadder.new()
	var t: DataTable = DataTable.open(ProgressLedger.TABLE, ProgressLedger.SCHEMA)
	for raw: Variant in t.array(t.raw, "rows"):
		if raw is Dictionary:
			ladder.rows.append(raw)
	ladder.errors = ladder.validate()
	return ladder


func row(id: String) -> Dictionary:
	for r: Dictionary in rows:
		if str(r.get("id", "")) == id:
			return r
	return {}


func cost(id: String) -> int:
	return GtsvContainer.as_int(row(id).get("cost", -1))


## Problems: unknown kinds, duplicate ids, a `requires` naming no row.
func validate() -> Array[String]:
	var out: Array[String] = []
	var seen: Array[String] = []
	for r: Dictionary in rows:
		var id: String = str(r.get("id", ""))
		if seen.has(id):
			out.append("duplicate row %s" % id)
		seen.append(id)
		if not KINDS.has(str(r.get("kind", ""))):
			out.append("%s: unknown kind %s" % [id, r.get("kind")])
	for r: Dictionary in rows:
		var need: String = str(r.get("requires", ""))
		if not need.is_empty() and not seen.has(need):
			out.append("%s requires unknown row %s" % [r.get("id"), need])
	return out


## True when `book` may buy `id` now: unowned, its requirement owned, affordable.
func can_buy(book: ProgressLedger, id: String) -> bool:
	var r: Dictionary = row(id)
	if r.is_empty() or book.owned.has(id):
		return false
	var need: String = str(r.get("requires", ""))
	return (need.is_empty() or book.owned.has(need)) and book.salvage >= cost(id)


func buy(book: ProgressLedger, id: String) -> bool:
	return can_buy(book, id) and book.pay(id, cost(id))


## The ids `book` can buy now, in table order.
func affordable(book: ProgressLedger) -> Array[String]:
	var out: Array[String] = []
	for r: Dictionary in rows:
		if can_buy(book, str(r["id"])):
			out.append(str(r["id"]))
	return out


## How many owned rows of `kind` (hull ranks, token ranks).
func owned_count(book: ProgressLedger, kind: String) -> int:
	var n: int = 0
	for r: Dictionary in rows:
		if str(r.get("kind", "")) == kind and book.owned.has(str(r["id"])):
			n += 1
	return n
