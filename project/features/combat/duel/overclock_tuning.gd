class_name OverclockTuning
extends RefCounted
## overclock.json (gtai.overclock/1) typed, in ticks. Arrays are indexed by level 0 to MAX_LEVEL.

const TABLE: String = "res://data/tables/overclock.json"
const SCHEMA: String = "gtai.overclock/1"
const MAX_LEVEL: int = 4

static var _shipped: OverclockTuning = null

var gain: Dictionary[StringName, float] = {}
var gain_k: Array[float]
var hurt_k: Array[float]
var pay_k: Array[float]
var share: Array[float]
var press: Array[float]
var gap_cut: Array[float]
var hurt_per_hp: float = 0.0
var rise_charge: float = 0.0
var fall_charge: float = 0.0
var clean_ticks: int = 0
var grace_ticks: int = 0
var death_levels: int = 0
var rush_answer_level: int = 0
var per_hit: float = 0.0
var per_kill: float = 0.0
var hit_gap_ticks: int = 0
var hold_ticks: int = 0
var fade_per_tick: float = 0.0


static func shipped() -> OverclockTuning:
	if _shipped == null:
		_shipped = _read(DataTable.open(TABLE, SCHEMA))
	return _shipped


static func _read(t: DataTable) -> OverclockTuning:
	var o: OverclockTuning = OverclockTuning.new()
	var gains: Dictionary = t.object(t.raw, "gain")
	for id: String in gains:
		o.gain[StringName(id)] = t.num(gains, id)
	var foes: Dictionary = t.object(t.raw, "foes")
	o.gain_k = _levels(t, t.raw, "gain_k")
	o.hurt_k = _levels(t, t.raw, "hurt_k")
	o.pay_k = _levels(t, t.raw, "pay_k")
	o.press = _levels(t, foes, "press")
	o.gap_cut = _levels(t, foes, "gap_cut")
	o.rush_answer_level = t.integer(foes, "rush_answer_level")
	o.hurt_per_hp = t.num(t.raw, "hurt_per_hp")
	o.rise_charge = t.num(t.raw, "rise_charge")
	o.fall_charge = t.num(t.raw, "fall_charge")
	o.clean_ticks = CombatTuning.ticks(t.num(t.raw, "clean_s"))
	o.grace_ticks = CombatTuning.ticks(t.num(t.raw, "fall_grace_s"))
	o.death_levels = t.integer(t.raw, "death_levels")
	_reclaim(o, t, t.object(t.raw, "reclaim"))
	if not t.ok():
		Log.error("overclock", str(t.errors()))
	return o


static func _reclaim(o: OverclockTuning, t: DataTable, row: Dictionary) -> void:
	o.share = _levels(t, row, "share")
	o.per_hit = t.num(row, "per_hit")
	o.per_kill = t.num(row, "per_kill")
	o.hit_gap_ticks = CombatTuning.ticks(t.num(row, "hit_gap_s"))
	o.hold_ticks = CombatTuning.ticks(t.num(row, "hold_s"))
	o.fade_per_tick = t.num(row, "fade_per_s") * SimClock.TICK_DT


static func _levels(t: DataTable, row: Dictionary, key: String) -> Array[float]:
	var out: Array[float] = []
	for v: Variant in t.array(row, key):
		out.append(t.num({key: v}, key))
	while out.size() <= MAX_LEVEL:
		out.append(0.0)
	return out
