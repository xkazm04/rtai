class_name TorqueTuning
extends RefCounted
## Torque's own numbers (data/tables/torque.json, gtai.torque/1), seconds turned into 60 Hz
## ticks once here. Torque-only: the shared boss framework never reads this table.

const TABLE: String = "res://data/tables/torque.json"
const SCHEMA: String = "gtai.torque/1"

static var _shipped: TorqueTuning = null

## Parked kind -> its footprint (length, width), metres.
var cars: Dictionary[StringName, Vector2] = {}
var zig_mps: float = 0.0
var zig_half: int = 1
var hop_m: float = 0.0
var hop_mps: float = 1.0
var hop_cd: int = 0
var hop_hot_cd_k: float = 1.0
var hop_inside_m: float = 0.0
var hop_after: int = 0
var heat_per_attack: float = 0.0
var heat_per_dash: float = 0.0
var heat_phase_k: Array[float] = []
var cool_per_tick: float = 0.0
var hot_ticks: int = 0
var vent_ticks: int = 0
var hot_speed_k: float = 1.0
var hot_stance_k: float = 1.0
var hot_gap_k: float = 1.0
var kick_reach_m: float = 0.0
var kick_share: float = 0.5
var kick_skin_m: float = 0.0
var spin_short_m: float = 0.0
var size_k: float = 1.0
var card_k: float = 1.0
var pack_h_m: float = 0.0
## The phrase (TorquePhrase): per phase [least, most] blows and seconds of breath.
var phrase_blows: Array[Vector2i] = []
var phrase_breath: Array[Vector2] = []
var hot_breath_k: float = 1.0
var parry_breath_s: float = 0.0
var breath_keep_m: float = 3.0
var prowl_mps: float = 3.0
var prowl_strafe_k: float = 1.0
var duel_m: float = 6.0
var step_mps: float = 14.0
var step_min_m: float = 0.5
var detour_mps: float = 6.0
var enders: Array[StringName] = []


static func shipped() -> TorqueTuning:
	if _shipped == null:
		_shipped = from_table(DataTable.open(TABLE, SCHEMA))
	return _shipped


static func from_table(t: DataTable) -> TorqueTuning:
	var g: TorqueTuning = TorqueTuning.new()
	var cars_row: Dictionary = t.object(t.raw, "cars")
	for k: Variant in cars_row.keys():
		g.cars[StringName(str(k))] = t.vec(cars_row, str(k))
	var zig: Dictionary = t.object(t.raw, "zigzag")
	g.zig_mps = t.num(zig, "amp_mps")
	g.zig_half = maxi(BossAttack.ticks(t.num(zig, "period_s") * 0.5), 1)
	var hop: Dictionary = t.object(t.raw, "hop")
	g.hop_m = t.num(hop, "m")
	g.hop_mps = t.num(hop, "mps")
	g.hop_cd = BossAttack.ticks(t.num(hop, "cd_s"))
	g.hop_hot_cd_k = t.num(hop, "hot_cd_k")
	g.hop_inside_m = t.num(hop, "inside_m")
	g.hop_after = BossAttack.ticks(t.num(hop, "after_s"))
	_heat(g, t, t.object(t.raw, "heat"))
	var kick: Dictionary = t.object(t.raw, "wall_kick")
	g.kick_reach_m = t.num(kick, "reach_m")
	g.kick_share = t.num(kick, "share")
	g.kick_skin_m = t.num(kick, "skin_m")
	g.spin_short_m = t.num(t.object(t.raw, "spin"), "short_m")
	var view: Dictionary = t.object(t.raw, "view")
	g.size_k = t.num(view, "size_k")
	g.card_k = t.num(view, "card_k")
	g.pack_h_m = t.num(view, "pack_h_m")
	_phrase(g, t, t.object(t.raw, "phrase"))
	if not t.ok():
		Log.warn("bosses", "torque.json: %s" % ", ".join(t.errors()))
	return g


static func _phrase(g: TorqueTuning, t: DataTable, row: Dictionary) -> void:
	for v: Variant in t.array(row, "blows"):
		g.phrase_blows.append(Vector2i(_pair(v)))
	for v: Variant in t.array(row, "breath_s"):
		g.phrase_breath.append(_pair(v))
	g.hot_breath_k = t.num(row, "hot_breath_k")
	g.parry_breath_s = t.num(row, "parry_breath_s")
	g.breath_keep_m = t.num(row, "keep_m")
	g.prowl_mps = t.num(row, "prowl_mps")
	g.prowl_strafe_k = t.num(row, "strafe_k")
	g.duel_m = t.num(row, "duel_m")
	g.step_mps = t.num(row, "step_mps")
	g.step_min_m = t.num(row, "step_min_m")
	g.detour_mps = t.num(row, "detour_mps")
	for v: Variant in t.array(row, "enders"):
		g.enders.append(StringName(str(v)))


static func _heat(g: TorqueTuning, t: DataTable, heat: Dictionary) -> void:
	g.heat_per_attack = t.num(heat, "per_attack")
	g.heat_per_dash = t.num(heat, "per_dash")
	for v: Variant in t.array(heat, "phase_k"):
		g.heat_phase_k.append(v if v is float else 1.0)
	g.cool_per_tick = t.num(heat, "cool_per_s") * SimClock.TICK_DT
	g.hot_ticks = BossAttack.ticks(t.num(heat, "hot_s"))
	g.vent_ticks = BossAttack.ticks(t.num(heat, "vent_s"))
	g.hot_speed_k = t.num(heat, "speed_k")
	g.hot_stance_k = t.num(heat, "stance_k")
	g.hot_gap_k = t.num(heat, "gap_k")


## A [least, most] row of the table.
static func _pair(v: Variant) -> Vector2:
	var a: Array = v if v is Array else []
	var lo: float = a[0] if a.size() > 1 and a[0] is float else 1.0
	var hi: float = a[1] if a.size() > 1 and a[1] is float else lo
	return Vector2(lo, hi)


## The heat a tell or a dash is worth in `phase` (0-based).
func phase_k(phase: int) -> float:
	if heat_phase_k.is_empty():
		return 1.0
	return heat_phase_k[clampi(phase, 0, heat_phase_k.size() - 1)]


## The [least, most] blows of a phrase in `phase` (0-based).
func blows_of(phase: int) -> Vector2i:
	if phrase_blows.is_empty():
		return Vector2i(2, 2)
	return phrase_blows[clampi(phase, 0, phrase_blows.size() - 1)]


## The [least, most] seconds of a breath in `phase`.
func breath_of(phase: int) -> Vector2:
	if phrase_breath.is_empty():
		return Vector2.ONE
	return phrase_breath[clampi(phase, 0, phrase_breath.size() - 1)]
