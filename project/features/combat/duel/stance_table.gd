class_name StanceTable
extends RefCounted
## stance.json (gtai.stance/1): the timed parry, what each kind of hit costs an enemy's stance, and
## every archetype's stance row. Read once; only --stance asks for it.

const TABLE: String = "res://data/tables/stance.json"
const SCHEMA: String = "gtai.stance/1"
const MELEE: StringName = &"melee"
const HEAVY: StringName = &"heavy"
const SMALL: StringName = &"small"

static var _shipped: StanceTable

var window_ticks: int
var rearm_ticks: int
var foe_hold_ticks: int
var blow_k: float
var parry_cost: float
var ring_cost: float
var reach_m: float
var cone_dot: float
var ring_m: float
var safe_ticks: int
var chain_ticks: int
var reserve_mags: int
var unparryable: Array[StringName] = []
var foes: Dictionary[StringName, Foe] = {}
var errors: Array[String] = []
## What one hit of each of Rivet's weapons costs (an id not listed costs nothing: burns, arcs).
var _costs: Dictionary[StringName, float] = {}


class Foe:
	extends RefCounted
	var size: float
	var broken_ticks: int
	var refill_per_tick: float
	## The share of its full hp a finisher takes (1 = a kill).
	var finish_share: float


static func shipped() -> StanceTable:
	if _shipped == null:
		_shipped = from_table(DataTable.open(TABLE, SCHEMA))
	return _shipped


static func from_table(t: DataTable) -> StanceTable:
	var s: StanceTable = StanceTable.new()
	s._read_parry(t, t.object(t.raw, "parry"))
	s._read_finish(t, t.object(t.raw, "finish"))
	s.reserve_mags = t.integer(t.object(t.raw, "ammo"), "reserve_mags")
	for id: String in t.array(t.raw, "unparryable"):
		s.unparryable.append(StringName(id))
	var rows: Dictionary = t.object(t.raw, "foes")
	for id: String in rows:
		s.foes[StringName(id)] = _foe(t, t.object(rows, id))
	s._read_costs(t, t.object(t.raw, "cost"))
	s.errors = t.errors()
	if not s.errors.is_empty():
		Log.error("stance", str(s.errors))
	return s


func cost(weapon: StringName) -> float:
	return _costs.get(weapon, 0.0)


func parryable(weapon: StringName) -> bool:
	return not unparryable.has(weapon)


func _read_parry(t: DataTable, row: Dictionary) -> void:
	window_ticks = t.integer(row, "window_ticks")
	rearm_ticks = t.integer(row, "rearm_ticks")
	foe_hold_ticks = t.integer(row, "foe_hold_ticks")
	blow_k = t.num(row, "blow_k")


func _read_finish(t: DataTable, row: Dictionary) -> void:
	reach_m = t.num(row, "reach_m")
	cone_dot = t.num(row, "cone_dot")
	ring_m = t.num(row, "ring_m")
	safe_ticks = t.integer(row, "safe_ticks")
	chain_ticks = t.integer(row, "chain_ticks")


static func _foe(t: DataTable, row: Dictionary) -> Foe:
	var f: Foe = Foe.new()
	f.size = t.num(row, "size")
	f.broken_ticks = t.integer(row, "broken_ticks")
	f.refill_per_tick = t.num(row, "refill_per_s") * SimClock.TICK_DT
	f.finish_share = t.num(row, "finish_share")
	return f


func _read_costs(t: DataTable, row: Dictionary) -> void:
	parry_cost = t.num(row, "parry")
	ring_cost = t.num(row, "ring")
	var melee: float = t.num(row, String(MELEE))
	for w: WeaponSpec in WeaponTable.shipped().weapons.values():
		if w.hit_class != &"burn":
			_costs[w.id] = t.num(row, String(HEAVY if heavy(w) else SMALL))
	for id: StringName in MeleeTable.weapon_ids():
		_costs[id] = melee
	_costs[MeleeTable.CLAW] = melee
	_costs[PlayerShock.WEAPON] = melee


static func heavy(w: WeaponSpec) -> bool:
	return w.hit_class in [&"heavy", &"blast"]
