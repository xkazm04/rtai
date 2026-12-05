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
	if not t.ok():
		Log.warn("bosses", "torque.json: %s" % ", ".join(t.errors()))
	return g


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


## The heat a tell or a dash is worth in `phase` (0-based).
func phase_k(phase: int) -> float:
	if heat_phase_k.is_empty():
		return 1.0
	return heat_phase_k[clampi(phase, 0, heat_phase_k.size() - 1)]
