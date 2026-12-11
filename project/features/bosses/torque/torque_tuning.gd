class_name TorqueTuning
extends RefCounted
## Torque's own numbers (data/tables/torque.json), seconds turned into ticks once; Torque-only.

const TABLE: String = "res://data/tables/torque.json"
const SCHEMA: String = "gtai.torque/1"

static var _shipped: TorqueTuning = null

var cars: Dictionary[StringName, Vector2] = {}
var zig_mps: float = 0.0
var zig_half: int = 1
var hop_m: float = 0.0
var hop_mps: float = 1.0
var hop_cd: int = 0
var hop_hot_cd_k: float = 1.0
var hop_inside_m: float = 0.0
var hop_after: int = 0
var hop_side_p: float = 0.0
var hop_side_deg: float = 0.0
var heat_per_attack: float = 0.0
var heat_per_dash: float = 0.0
var heat_per_parry: float = 0.0
var vent_k: float = 1.0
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
var breath_takes: int = 2
var intro_ticks: int = 0
var hold_p: Array[float] = []
var hold_s: Vector2 = Vector2.ZERO
var ward_k: float = 1.0
var ward_deg: float = 70.0
var read_window: int = 8
var read_least: int = 4
var read_floor: float = 1.0
var read_proven: float = 1.0
var read_proven_tries: int = 1
var read_fade: Vector3 = Vector3(1.0, 0.0, 1.0)  # min, tries, full (TorqueRead.fade)
var enders: Array[StringName] = []
var _read_vs: Dictionary[StringName, Array] = {}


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
	g.hop_side_p = t.num(hop, "side_p")
	g.hop_side_deg = t.num(hop, "side_deg")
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
	var ward: Dictionary = t.object(t.raw, "ward")
	g.ward_k = t.num(ward, "k")
	g.ward_deg = t.num(ward, "deg")
	_read(g, t, t.object(t.raw, "read"))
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
	g.breath_takes = roundi(t.num(row, "takes"))
	g.intro_ticks = BossAttack.ticks(t.num(row, "intro_s"))
	for v: Variant in t.array(row, "hold_p"):
		g.hold_p.append(v if v is float else 0.0)
	g.hold_s = _pair(t.array(row, "hold_s"))
	for v: Variant in t.array(row, "enders"):
		g.enders.append(StringName(str(v)))


static func _heat(g: TorqueTuning, t: DataTable, heat: Dictionary) -> void:
	g.heat_per_attack = t.num(heat, "per_attack")
	g.heat_per_dash = t.num(heat, "per_dash")
	g.heat_per_parry = t.num(heat, "per_parry")
	g.vent_k = t.num(heat, "vent_k")
	for v: Variant in t.array(heat, "phase_k"):
		g.heat_phase_k.append(v if v is float else 1.0)
	g.cool_per_tick = t.num(heat, "cool_per_s") * SimClock.TICK_DT
	g.hot_ticks = BossAttack.ticks(t.num(heat, "hot_s"))
	g.vent_ticks = BossAttack.ticks(t.num(heat, "vent_s"))
	g.hot_speed_k = t.num(heat, "speed_k")
	g.hot_stance_k = t.num(heat, "stance_k")
	g.hot_gap_k = t.num(heat, "gap_k")


static func _read(g: TorqueTuning, t: DataTable, row: Dictionary) -> void:
	g.read_window = roundi(t.num(row, "window"))
	g.read_least = roundi(t.num(row, "least"))
	g.read_floor = t.num(row, "floor")
	g.read_proven = t.num(row, "proven")
	g.read_proven_tries = roundi(t.num(row, "proven_tries"))
	var fade: Dictionary = row.get("fade", {"min": 1.0, "tries": 0.0, "full": 1.0})
	g.read_fade = Vector3(t.num(fade, "min"), t.num(fade, "tries"), t.num(fade, "full"))
	var vs: Dictionary = t.object(row, "vs")
	for k: Variant in vs.keys():
		var ids: Array[StringName] = []
		for v: Variant in t.array(vs, str(k)):
			ids.append(StringName(str(v)))
		g._read_vs[StringName(str(k))] = ids


static func _pair(v: Variant) -> Vector2:  # a [least, most] row
	var a: Array = v if v is Array else []
	var lo: float = a[0] if a.size() > 1 and a[0] is float else 1.0
	var hi: float = a[1] if a.size() > 1 and a[1] is float else lo
	return Vector2(lo, hi)


## The heat a tell or a dash is worth in `phase` (0-based).
func phase_k(phase: int) -> float:
	return _of(heat_phase_k, phase, 1.0)


## The chance a string's next beat is delayed in `phase` (0-based).
func hold_p_of(phase: int) -> float:
	return _of(hold_p, phase, 0.0)


static func _of(list: Array[float], phase: int, fallback: float) -> float:
	return fallback if list.is_empty() else list[clampi(phase, 0, list.size() - 1)]


## The [least, most] blows of a phrase in `phase` (0-based).
func blows_of(phase: int) -> Vector2i:
	var last: int = phrase_blows.size() - 1
	return Vector2i(2, 2) if last < 0 else phrase_blows[clampi(phase, 0, last)]


## The [least, most] seconds of a breath in `phase`.
func breath_of(phase: int) -> Vector2:
	var last: int = phrase_breath.size() - 1
	return Vector2.ONE if last < 0 else phrase_breath[clampi(phase, 0, last)]


## The rows that answer `answer` (TorqueRead: parry, block, roll), best first.
func read_vs(answer: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	out.assign(_read_vs[answer] if _read_vs.has(answer) else [])
	return out
