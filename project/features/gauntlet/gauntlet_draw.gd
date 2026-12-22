class_name GauntletDraw
extends RefCounted
## Offer weights apply to each successive slot, without replacement. Taken rows retire for the run.

const TABLE: String = "res://data/tables/gauntlet_bonuses.json"
const SCHEMA: String = "gtai.gauntlet_bonuses/1"

var rows: Dictionary[StringName, Dictionary] = {}
var moves: MoveTable = MoveTable.shipped()
var last_offer: Array[StringName] = []
## n43 run: what the block just cleared pays: its kinds of card are dealt first (null = no say).
var asked: RouteTable.Reward = null
var _rng: RandomNumberGenerator


func _init(registry: RngRegistry, table: DataTable = null) -> void:
	_rng = registry.stream(&"gauntlet_offers")
	if table == null:
		table = DataTable.open(TABLE, SCHEMA)
	for row: Dictionary in table.array(table.raw, "rows"):
		rows[StringName(table.text(row, "id"))] = row


## `reserve` (wk 02 CL-07, optional): {boss, boss_wave, face, ignore_min_wave} from
## GauntletWaves when the boss counter is on. When nothing held answers the boss, one slot is
## drawn (same stream) from the weapons BossIntel rates EFFECTIVE against it.
func offer(
	wave: int, history: Array[Dictionary], held: Array[StringName], reserve: Dictionary = {}
) -> Array[StringName]:
	var pool: Array[StringName] = _eligible(wave, history, held)
	var offered: Array[StringName] = _reserve_mastery(pool, history)
	if asked != null and not asked.kinds.is_empty():
		_deal_asked(offered, pool, wave, history, held)
	if not reserve.is_empty() and offered.size() < 3:
		var counter: StringName = _counter(reserve, history, held)
		if counter != &"":
			offered.append(counter)
			pool.erase(counter)
	var total: int = 0
	for id: StringName in pool:
		total += _weight(id)
	while offered.size() < 3 and not pool.is_empty():
		var ticket: int = _rng.randi_range(1, total)
		for id: StringName in pool:
			var weight: int = _weight(id)
			ticket -= weight
			if ticket <= 0:
				offered.append(id)
				total -= weight
				pool.erase(id)
				break
	last_offer = offered.duplicate()
	return offered


## The asked kinds fill the hand while any is eligible (`early_waves` ahead of its unlock too);
## the ordinary draw deals the rest.
func _deal_asked(
	offered: Array[StringName],
	pool: Array[StringName],
	wave: int,
	history: Array[Dictionary],
	held: Array[StringName]
) -> void:
	var wanted: Array[StringName] = []
	var total: int = 0
	for id: StringName in _eligible(wave + asked.early_waves, history, held):
		if asked.kinds.has(StringName(str(rows[id]["kind"]))) and not offered.has(id):
			wanted.append(id)
			total += _weight(id)
	while offered.size() < 3 and not wanted.is_empty():
		var ticket: int = _rng.randi_range(1, total)
		for id: StringName in wanted:
			ticket -= _weight(id)
			if ticket <= 0:
				offered.append(id)
				total -= _weight(id)
				wanted.erase(id)
				pool.erase(id)
				break


## Records the card taken from the hand and returns what is left to pick from. A free mastery
## leaves the hand without ending the rest; any other card (or a paid mastery) ends it.
func take(
	hand: Array[StringName], id: StringName, picks: Array[Dictionary], wave: int, free: bool
) -> Array[StringName]:
	picks.append({"wave": wave, "offered": last_offer, "taken": id})
	var rest: Array[StringName] = []
	if free and rows[id]["kind"] == "mastery":
		for card: StringName in hand:
			if card != id:
				rest.append(card)
	return rest


## Full bonds reserve slots in the normal three-card hand. If all four are ready,
## show an unseen bond before one the player already passed over.
func _reserve_mastery(pool: Array[StringName], history: Array[Dictionary]) -> Array[StringName]:
	var ready: Array[StringName] = []
	for id: StringName in pool:
		if rows[id]["kind"] == "mastery":
			ready.append(id)
	for id: StringName in ready:
		pool.erase(id)
	if ready.size() > 3:
		for pick: Dictionary in history:
			for id: StringName in pick.get("offered", []):
				if ready.has(id):
					ready.erase(id)
					ready.append(id)
		return ready.slice(0, 3)
	return ready


## Eligibility only grows with wave number. Taking any eligible grant retires one grant,
## including its weapon/ghost aliases. Count future offers without spending a random ticket.
func offer_count(first: int, last: int, history: Array[Dictionary], held: Array[StringName]) -> int:
	var projected: Array[Dictionary] = history.duplicate()
	for wave: int in range(first, last + 1):
		var pool: Array[StringName] = _eligible(wave, projected, held)
		if not pool.is_empty():
			projected.append({"taken": pool[0]})
	return projected.size() - history.size()


func _eligible(wave: int, history: Array[Dictionary], held: Array[StringName]) -> Array[StringName]:
	var taken: Array[StringName] = []
	var owned: Array[StringName] = held.duplicate()
	for pick: Dictionary in history:
		var id: StringName = pick["taken"]
		taken.append(id)
		if rows.has(id) and rows[id]["kind"] != "stat":
			owned.append(StringName(str(rows[id]["ref"])))
	var pool: Array[StringName] = []
	for id: StringName in rows:
		var row: Dictionary = rows[id]
		var first: float = row["min_wave"]
		if first > wave or taken.has(id) or not MoveBonus.offerable(row, taken, moves):
			continue
		if row["kind"] == "mastery":
			if held.has(id):
				pool.append(id)
			continue
		if row["kind"] != "stat" and owned.has(StringName(str(row["ref"]))):
			continue
		pool.append(id)
	return pool


func _weight(id: StringName) -> int:
	var weight: float = rows[id]["weight"]
	return roundi(weight)


## wk 02 CL-07: a weighted draw from the counters to `reserve.boss`, or &"" when a held weapon
## already answers it or none is eligible. min_wave relaxes to the boss wave with ignore_min_wave.
func _counter(
	reserve: Dictionary, history: Array[Dictionary], held: Array[StringName]
) -> StringName:
	var boss: StringName = reserve.get("boss", &"")
	var face: StringName = reserve.get("face", BossIntel.FRONT)
	if boss == &"":
		return &""
	for id: StringName in held:
		if BossIntel.rate(boss, id, face) == TypeHint.EFFECTIVE:
			return &""
	var relax: bool = reserve.get("ignore_min_wave", false)
	var boss_wave: int = reserve.get("boss_wave", 0)
	var pick_wave: int = reserve.get("wave", 0)
	var wave: int = maxi(boss_wave if relax else 0, pick_wave)
	var counters: Array[StringName] = []
	var total: int = 0
	for id: StringName in _eligible(wave, history, held):
		var row: Dictionary = rows[id]
		if (
			row["kind"] == "weapon"
			and BossIntel.rate(boss, StringName(str(row["ref"])), face) == TypeHint.EFFECTIVE
		):
			counters.append(id)
			total += _weight(id)
	if counters.is_empty():
		return &""
	var ticket: int = _rng.randi_range(1, total)
	for id: StringName in counters:
		ticket -= _weight(id)
		if ticket <= 0:
			return id
	return counters[-1]
