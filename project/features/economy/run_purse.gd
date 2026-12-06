class_name RunPurse
extends RefCounted
## wk 02 CL-09: scrap, the in-run currency of the waves modes (`--purse=on`; null on the run when
## off). A cleared wave pays its kills by composer tier, a clear bonus and, when it cost no HP, a
## flawless share of the kill value (run_economy.json). A wave still open when Rivet falls pays
## nothing. add() is the one setter; no Event per change (ARC-07): the HUD reads it.

const FLAG: String = "--purse"
const TABLE: String = "res://data/tables/run_economy.json"
const SCHEMA: String = "gtai.run-economy/1"

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flag

var earned: int = 0
var spent: int = 0
var prices: Dictionary = {}
## Weekend lab: the run's Overclock meter; a wave cleared hot pays more (null = off).
var clock: Overclock = null
var _kill_value: Array = []
var _clear_base: int = 0
var _clear_per_wave: int = 0
var _flawless_k: float = 0.0


static func on() -> bool:
	return mode == &"on" if mode != &"" else LaunchArgs.value(FLAG) == "on"


static func shipped(p_clock: Overclock = null) -> RunPurse:
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	var purse: RunPurse = RunPurse.new()
	purse.clock = p_clock
	purse._kill_value = t.array(t.raw, "kill_value_by_tier")
	purse._clear_base = t.integer(t.raw, "clear_base")
	purse._clear_per_wave = t.integer(t.raw, "clear_per_wave")
	purse._flawless_k = t.num(t.raw, "flawless_k")
	purse.prices = t.object(t.raw, "prices")
	return purse if t.ok() else null


func left() -> int:
	return earned - spent


func add(amount: int, _why: StringName) -> void:
	earned += maxi(0, amount)


func spend(amount: int, _why: StringName) -> bool:
	if amount < 0 or amount > left():
		return false
	spent += amount
	return true


## Scrap for a cleared wave `n` whose roster had `kinds`; `flawless` when it cost no HP.
func wave_value(
	kinds: Array[StringName], tiers: Dictionary[StringName, int], n: int, flawless: bool
) -> int:
	var kills: int = 0
	for kind: StringName in kinds:
		var tier: int = tiers.get(kind, 1)
		var value: float = _kill_value[clampi(tier - 1, 0, _kill_value.size() - 1)]
		kills += roundi(value)
	var bonus: int = floori(_flawless_k * kills) if flawless else 0
	return kills + _clear_base + _clear_per_wave * n + bonus


## Credit a finished wave's row (cleared only) and write its `scrap`.
func credit(row: Dictionary, kinds: Array[StringName], tiers: Dictionary[StringName, int]) -> int:
	var damage: float = row.get("damage_taken", 0.0)
	var n: int = row.get("n", 0)
	var value: int = wave_value(kinds, tiers, n, damage <= 0.0)
	if clock != null:
		value = roundi(value * clock.pay_k())
	row["scrap"] = value
	add(value, &"wave")
	return value


func to_dict() -> Dictionary:
	return {"earned": earned, "left": left(), "spent": spent}
