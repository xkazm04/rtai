class_name ArenaStation
extends RefCounted
## One arena station as data (gtai.arena-station/1, data/tables/arena_stations/<lane>.json): its
## area, what it spawns, the props it lays on the floor, the tuning keys it exposes to the live
## panel and the measurements its telemetry reports. Positions are metres from the arena hub.


class Spawn:
	extends RefCounted
	var id: String = ""
	var kind: String = ""
	var at: Vector2 = Vector2.ZERO
	var motion: String = "static"
	var speed_mps: float = 0.0
	var span_m: float = 0.0


class Prop:
	extends RefCounted
	var kind: String = ""
	var at: Vector2 = Vector2.ZERO
	var size: Vector2 = Vector2.ONE
	## n45 (YardShut): what stands here while a boss fights: another kind, "none", or "" = the same.
	var boss_kind: String = ""


class Knob:
	extends RefCounted
	var key: String = ""
	var min_value: float = 0.0
	var max_value: float = 1.0
	var step: float = 0.0


var id: String = ""
var name: String = ""
var area: String = ""
## The lane whose file this station came from.
var lane: String = ""
var spawns: Array[Spawn] = []
var props: Array[Prop] = []
var knobs: Array[Knob] = []
var measures: Array[String] = []
## The lane's ArenaHook script (res://features/...gd), or "" (ArenaHook.make).
var script_path: String = ""


static func from_row(t: DataTable, row: Dictionary, p_lane: String) -> ArenaStation:
	var s: ArenaStation = ArenaStation.new()
	s.id = t.text(row, "id")
	s.name = t.text(row, "name")
	s.area = t.text(row, "area")
	s.lane = p_lane
	s.script_path = t.text(row, "script") if row.has("script") else ""
	for v: Variant in _list(t, row, "spawns"):
		var d: Dictionary = v if v is Dictionary else {}
		var sp: Spawn = Spawn.new()
		sp.id = t.text(d, "id")
		sp.kind = t.text(d, "kind")
		sp.at = t.vec(d, "at")
		sp.motion = t.text(d, "motion")
		sp.speed_mps = t.num(d, "speed_mps")
		sp.span_m = t.num(d, "span_m")
		s.spawns.append(sp)
	for v: Variant in _list(t, row, "props"):
		var d: Dictionary = v if v is Dictionary else {}
		var p: Prop = Prop.new()
		p.kind = t.text(d, "kind")
		p.at = t.vec(d, "at")
		p.size = t.vec(d, "size")
		p.boss_kind = t.text(d, "boss_kind") if d.has("boss_kind") else ""
		s.props.append(p)
	for v: Variant in _list(t, row, "tuning"):
		var d: Dictionary = v if v is Dictionary else {}
		var k: Knob = Knob.new()
		k.key = t.text(d, "key")
		k.min_value = t.num(d, "min")
		k.max_value = t.num(d, "max")
		k.step = t.num(d, "step")
		s.knobs.append(k)
	for v: Variant in _list(t, row, "measures"):
		s.measures.append(str(v))
	return s


## A station's lists are optional (a hook-only station has none); present, they must be arrays.
static func _list(t: DataTable, row: Dictionary, key: String) -> Array:
	return t.array(row, key) if row.has(key) else []
