class_name RingsideEventMap
extends RefCounted
## data/tables/ringside_events.json (gtai.ringside-events/1): which Events signals become a
## protocol v1 `world_event`, with what kind, rating (0..3, the bridge's content gate), urgency
## (1..5), summary and oblique templates over the signal's parameter names, and how long it
## stays news. `min_args` drops an emit below a value (wanted_changed under 3); `min_gap_s`
## keeps a noisy signal to one event per gap. Event ids: `<kind>-s<session>-t<tick>` (`-<n>` for
## another on the same tick), so a session's events are unique and stable.

const TABLE: String = "res://data/tables/ringside_events.json"
const SCHEMA: String = "gtai.ringside-events/1"


class Row:
	extends RefCounted
	var id: String = ""
	var signal_name: String = ""
	var kind: String = ""
	var rating: int = 0
	var urgency: int = 1
	var summary: String = ""
	var oblique: String = ""
	var involved: Array[String] = []
	var expires_hours: int = 0
	var min_args: Dictionary = {}
	var gap_ticks: int = 0


var rows: Array[Row] = []
var _last: Dictionary[String, int] = {}
var _used: Dictionary[String, bool] = {}
var _bound: Array[Array] = []


static func shipped() -> RingsideEventMap:
	return from_table(DataTable.open(TABLE, SCHEMA))


static func from_table(t: DataTable) -> RingsideEventMap:
	var out: RingsideEventMap = RingsideEventMap.new()
	for raw: Variant in t.array(t.raw, "events"):
		var d: Dictionary = raw if raw is Dictionary else {}
		var row: Row = Row.new()
		row.id = t.text(d, "id")
		row.signal_name = t.text(d, "signal")
		row.kind = t.text(d, "kind")
		row.rating = t.integer(d, "rating")
		row.urgency = t.integer(d, "urgency")
		row.summary = t.text(d, "summary")
		row.oblique = str(d.get("oblique", ""))
		row.involved.assign(t.array(d, "involved").map(func(v: Variant) -> String: return str(v)))
		row.expires_hours = t.integer(d, "expires_hours")
		var limits: Variant = d.get("min_args", {})
		row.min_args = limits if limits is Dictionary else {}
		var gap: float = t.num(d, "min_gap_s") if d.has("min_gap_s") else 0.0
		row.gap_ticks = ceili(gap * SimClock.TICK_RATE)
		out.rows.append(row)
	if not t.ok():
		Log.error("ringside", str(t.errors()))
	return out


## The signal names the table maps.
func signals() -> PackedStringArray:
	var out: PackedStringArray = []
	for row: Row in rows:
		if not out.has(row.signal_name):
			@warning_ignore("return_value_discarded")
			out.append(row.signal_name)
	return out


## world_event bodies for one emit (`args` by parameter name) on `tick` of `session`; `now_unix`
## dates expires_at (wire only). Empty when no row passes.
func map(
	signal_name: String, args: Dictionary, session: int, tick: int, now_unix: float
) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row: Row in rows:
		if row.signal_name != signal_name or not _passes(row, args, tick):
			continue
		_last[row.id] = tick
		var involved: Array = []
		involved.assign(row.involved)
		var body: Dictionary = {
			"id": _event_id(row.kind, session, tick),
			"kind": row.kind,
			"involved": involved,
			"summary": row.summary.format(args),
			"rating": row.rating,
			"urgency": row.urgency,
			"expires_at": RingsideEnvelope.now_iso(now_unix + row.expires_hours * 3600.0),
		}
		if row.oblique != "":
			body["oblique"] = row.oblique.format(args)
		out.append(body)
	return out


## A new session restarts the ids' tick count: forget the last ticks and the ids used.
func new_session() -> void:
	_last.clear()
	_used.clear()


## Calls `sink(signal_name, args by name)` on every mapped signal of `bus` until unlisten().
func listen(bus: EventBus, sink: Callable) -> void:
	var wanted: PackedStringArray = signals()
	var script: Script = bus.get_script()
	for info: Dictionary in script.get_script_signal_list():
		var signal_name: String = info["name"]
		if not wanted.has(signal_name):
			continue
		var names: Array[String] = []
		for arg: Dictionary in info["args"]:
			names.append(str(arg["name"]))
		var bound: Callable = _heard.bind(signal_name, names, sink)
		if bus.connect(signal_name, bound) == OK:
			_bound.append([bus, signal_name, bound])


func unlisten() -> void:
	for b: Array in _bound:
		var bus: EventBus = b[0]
		var signal_name: String = b[1]
		var bound: Callable = b[2]
		if is_instance_valid(bus) and bus.is_connected(signal_name, bound):
			bus.disconnect(signal_name, bound)
	_bound.clear()


func _passes(row: Row, args: Dictionary, tick: int) -> bool:
	for key: Variant in row.min_args:
		var at_least: int = RingsideEnvelope.as_int(row.min_args[key], 0)
		if RingsideEnvelope.as_int(args.get(key), -1) < at_least:
			return false
	return not (row.gap_ticks > 0 and _last.has(row.id) and tick - _last[row.id] < row.gap_ticks)


func _event_id(kind: String, session: int, tick: int) -> String:
	var base: String = "%s-s%d-t%d" % [kind, session, tick]
	var id: String = base
	var n: int = 1
	while _used.has(id):
		id = "%s-%d" % [base, n]
		n += 1
	_used[id] = true
	return id


## Bound args arrive last: the sink, the parameter names, the signal name.
func _heard(...args: Array) -> void:
	var sink: Callable = args.pop_back()
	var names: Array[String] = args.pop_back()
	var signal_name: String = args.pop_back()
	var named: Dictionary = {}
	for i: int in mini(names.size(), args.size()):
		named[names[i]] = args[i]
	sink.call(signal_name, named)
