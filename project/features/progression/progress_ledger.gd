class_name ProgressLedger
extends RefCounted
## wk 02 CL-11: between-run progress. `salvage` changes only through bank() / pay() here.
## Per mode (gauntlet, survival): runs, best_wave, bosses killed. `owned` unlock rows,
## `known_weapons` (any weapon taken in a banked run), `campaign_unlocks` (quest grants).

const TABLE: String = "res://data/tables/progression.json"
const SCHEMA: String = "gtai.progression/1"

var salvage: int = 0
var runs: Dictionary = {}
var best_wave: Dictionary = {}
var bosses: Dictionary = {}
var owned: Array[String] = []
var known_weapons: Array[String] = []
var campaign_unlocks: Array[String] = []
## wk 02 CL-13: the workshop choices: {"loadout": weapon ref, "ghost": form id}.
var choices: Dictionary = {}
var _per_wave: int = 3
var _per_boss: int = 10
var _boss_every: int = 5


static func shipped() -> ProgressLedger:
	var ledger: ProgressLedger = ProgressLedger.new()
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	var rates: Dictionary = t.object(t.raw, "salvage")
	ledger._per_wave = t.integer(rates, "per_wave_cleared")
	ledger._per_boss = t.integer(rates, "per_boss")
	var rules: DataTable = DataTable.open(GauntletStreet.TABLE, GauntletStreet.SCHEMA)
	ledger._boss_every = maxi(1, rules.integer(rules.raw, "boss_every"))
	return ledger


## Waves a run result cleared: those before its death, or all it reached when it ended alive.
static func cleared_waves(result: Dictionary) -> int:
	var reached: int = GtsvContainer.as_int(result.get("wave_reached", 0))
	var death: Dictionary = result.get("death", {})
	return maxi(0, reached - 1) if not death.is_empty() else maxi(0, reached)


## Banks one finished run of `mode`; the salvage it paid.
func bank(mode: StringName, result: Dictionary) -> int:
	var cleared: int = cleared_waves(result)
	@warning_ignore("integer_division")
	var killed: int = cleared / _boss_every
	var paid: int = _per_wave * cleared + _per_boss * killed
	salvage += paid
	var key: String = String(mode)
	runs[key] = GtsvContainer.as_int(runs.get(key, 0)) + 1
	best_wave[key] = maxi(GtsvContainer.as_int(best_wave.get(key, 0)), cleared)
	bosses[key] = GtsvContainer.as_int(bosses.get(key, 0)) + killed
	for pick: Dictionary in result.get("picks", []):
		var taken: String = str(pick.get("taken", ""))
		if taken.begins_with("weapon_") and not known_weapons.has(taken.trim_prefix("weapon_")):
			known_weapons.append(taken.trim_prefix("weapon_"))
	return paid


## Spends `cost` salvage on unlock row `id`; false when unaffordable or already owned.
func pay(id: String, cost: int) -> bool:
	if cost < 0 or cost > salvage or owned.has(id):
		return false
	salvage -= cost
	owned.append(id)
	return true


## wk 02 CL-14: quest unlock ids (weapon:, safehouse:, system:, giver:), kept once each.
func grant_campaign(ids: Array) -> void:
	for raw: Variant in ids:
		var id: String = str(raw)
		if not id.is_empty() and not campaign_unlocks.has(id):
			campaign_unlocks.append(id)


func to_dict() -> Dictionary:
	return {
		"best_wave": best_wave.duplicate(),
		"bosses": bosses.duplicate(),
		"campaign_unlocks": campaign_unlocks.duplicate(),
		"choices": choices.duplicate(),
		"known_weapons": known_weapons.duplicate(),
		"owned": owned.duplicate(),
		"runs": runs.duplicate(),
		"salvage": salvage,
	}


func from_dict(data: Dictionary) -> ProgressLedger:
	salvage = maxi(0, GtsvContainer.as_int(data.get("salvage", 0)))
	for key: String in ["runs", "best_wave", "bosses"]:
		var src: Dictionary = data.get(key, {}) if data.get(key) is Dictionary else {}
		var dst: Dictionary = {}
		for mode: Variant in src:
			dst[str(mode)] = maxi(0, GtsvContainer.as_int(src[mode]))
		set(key, dst)
	owned = _strings(data.get("owned"))
	known_weapons = _strings(data.get("known_weapons"))
	campaign_unlocks = _strings(data.get("campaign_unlocks"))
	choices = {}
	var picked: Dictionary = data.get("choices", {}) if data.get("choices") is Dictionary else {}
	for key: String in ["loadout", "ghost"]:
		if picked.has(key):
			choices[key] = str(picked[key])
	return self


static func _strings(raw: Variant) -> Array[String]:
	var out: Array[String] = []
	if raw is Array:
		for v: Variant in raw:
			out.append(str(v))
	return out
