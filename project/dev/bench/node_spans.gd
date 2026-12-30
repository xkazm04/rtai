class_name NodeSpans
extends Node
## perf-city: what each processing node costs in the live fight (dev arena `--spans=<json>`).
## Every RESCAN_FRAMES frames it lists the tree's processing nodes in their own process order
## (priority, then tree order), gives them strictly increasing priorities in that same order and
## puts a SpanMark right before each one, so the time between two marks is one node's _process.
## The order is unchanged, so the fight is too. Nodes spawned between scans keep priority 0 and
## run before the first mark: their time is the "(new since last scan)" row. Costs are summed per
## script (or engine class) per frame. Measurement only: the marks and the re-sort add their own
## cost, so take frame times from a run without --spans.
## The flush after _process (deferred calls, tweens, timers and every queued CanvasItem redraw)
## is split on the CanvasItem `draw` signal. Godot emits it right BEFORE the script's _draw, so
## the time from one item's signal to the next one's is that first item's "draw:" row (its _draw,
## plus the next item's canvas clear and any deferred call queued between them); the last item's
## row runs to the render server's pre-draw (tweens and timers included). The time before the
## first signal is the FLUSH_HEAD row.

const RESCAN_FRAMES: int = 30
const SEQ_FRAME: int = 900
const NEW_LABEL: String = "(new since last scan)"
const FLUSH_HEAD: String = "flush: before the first queued call (engine work)"
const WORST_FRAMES: int = 12
const WORST_LABELS: int = 6

## n45: keep every row of every frame too (`<out>.series.json`, some MB). Set before attach().
static var keep_series: bool = false

var out_path: String = ""
var tick_of: Callable  # whose tick a frame shows, for the series (-1 without)
var _marks: Array[SpanMark] = []
var _labels: PackedStringArray = PackedStringArray()
var _start: SpanMark = SpanMark.new()
var _series: Dictionary[String, PackedFloat32Array] = {}
var _nodes: Dictionary[String, int] = {}
var _frames: int = 0
var _frame: Dictionary[String, float] = {}
var _ref_us: int = 0
var _open: String = FLUSH_HEAD
var _hooked: Dictionary[int, bool] = {}
## One frame's flush in order (label, ms since the previous stamp): SEQ_FRAME's, in the json.
var _seq: Array[String] = []
var _written: bool = false
var _hits: Dictionary[String, int] = {}  # keep_series: redraws a label sent this frame
var _series_hits: Dictionary[String, PackedInt32Array] = {}
var _ticks: PackedInt32Array = PackedInt32Array()


static func attach(parent: Node, args: ArenaArgs) -> void:
	if not args.has("--spans"):
		return
	var probe: NodeSpans = NodeSpans.new()
	probe.out_path = args.text("--spans")
	parent.add_child(probe)


func _ready() -> void:
	process_priority = 8192  # after every node, FightFrames' probe included
	_start.process_priority = -8000
	_start.head = _flush_head  # queued first, so the flush's own head is split off the redraws
	add_child(_start)
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_pre_draw.connect(_on_pre_draw)
	@warning_ignore("return_value_discarded")
	get_tree().node_added.connect(_hook)


func _process(_delta: float) -> void:
	if not _marks.is_empty():
		_collect()
	if _frames % RESCAN_FRAMES == 0:
		_rescan()
	_ref_us = Time.get_ticks_usec()


func _add(label: String, ms: float) -> void:
	_frame[label] = _frame.get(label, 0.0) + ms


func _flush_head() -> void:
	if _ref_us != 0:
		var now: int = Time.get_ticks_usec()
		_add(FLUSH_HEAD, (now - _ref_us) / 1000.0)
		_ref_us = now
	_open = FLUSH_HEAD


func _on_draw(label: String) -> void:
	if _ref_us == 0:
		return
	var now: int = Time.get_ticks_usec()
	_add(_open, (now - _ref_us) / 1000.0)
	if _frames == SEQ_FRAME:
		_seq.append("%s %.3f" % [_open, (now - _ref_us) / 1000.0])
	_open = label
	_ref_us = now
	if keep_series:
		_hits[label] = _hits.get(label, 0) + 1


func _on_pre_draw() -> void:
	if _ref_us != 0:
		_add(_open, (Time.get_ticks_usec() - _ref_us) / 1000.0)
	_ref_us = 0
	_open = FLUSH_HEAD


func _collect() -> void:
	var frame: Dictionary[String, float] = _frame
	_add(NEW_LABEL, (_marks[0].us - _start.us) / 1000.0)
	for k: int in _marks.size() - 1:
		_add(_labels[k], (_marks[k + 1].us - _marks[k].us) / 1000.0)
	_frame = {}
	for label: String in frame:
		if not _series.has(label):
			var pad: PackedFloat32Array = PackedFloat32Array()
			@warning_ignore("return_value_discarded")
			pad.resize(_frames)
			_series[label] = pad
		@warning_ignore("return_value_discarded")
		_series[label].append(frame[label])
	if keep_series:
		_keep_hits()
	_frames += 1
	for label: String in _series:  # labels absent this frame get a zero
		if _series[label].size() < _frames:
			@warning_ignore("return_value_discarded")
			_series[label].append(0.0)


func _keep_hits() -> void:
	var tick: int = tick_of.call() if tick_of.is_valid() else -1
	@warning_ignore_start("return_value_discarded")
	_ticks.append(tick)
	for label: String in _hits:
		if not _series_hits.has(label):
			_series_hits[label] = PackedInt32Array()
		_series_hits[label].resize(_frames)
		_series_hits[label].append(_hits[label])
	@warning_ignore_restore("return_value_discarded")
	_hits.clear()


func _rescan() -> void:
	var found: Array[Array] = []
	_walk(get_tree().root, found)
	found.sort_custom(_before)
	while _marks.size() < found.size() + 1:
		var m: SpanMark = SpanMark.new()
		add_child(m)
		_marks.append(m)
	while _marks.size() > found.size() + 1:
		var gone: SpanMark = _marks.pop_back()
		gone.queue_free()
	_labels.clear()
	_nodes.clear()
	for k: int in found.size():
		var node: Node = found[k][2]
		_marks[k].process_priority = 1 + 2 * k  # mark, then its node, all above the new nodes' 0
		node.process_priority = 2 + 2 * k
		var label: String = _label(node)
		@warning_ignore("return_value_discarded")
		_labels.append(label)
		_nodes[label] = _nodes.get(label, 0) + 1
	_marks[found.size()].process_priority = 2 + 2 * found.size()


func _walk(node: Node, found: Array[Array]) -> void:
	var mine: bool = node == self or node is SpanMark or node is FightFrames
	mine = mine or node.get_parent() is FightFrames
	if not mine and (node.is_processing() or node.is_processing_internal()):
		found.append([node.process_priority, found.size(), node])
	_hook(node)
	for child: Node in node.get_children():
		_walk(child, found)


## Every CanvasItem's redraw is timed from the moment it joins the tree (node_added), so a
## short-lived FX node's first frames are its own and do not land on the next redraw.
func _hook(node: Node) -> void:
	if node is CanvasItem and not _hooked.has(node.get_instance_id()):
		_hooked[node.get_instance_id()] = true
		var label: String = "draw: " + _label(node)
		if not label.ends_with(".gd") and node.get_parent() != null:
			label += " in " + _label(node.get_parent())
		@warning_ignore("return_value_discarded")
		(node as CanvasItem).draw.connect(_on_draw.bind(label))


## Process order: priority, then tree order.
static func _before(a: Array, b: Array) -> bool:
	return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1])


static func _label(node: Node) -> String:
	var script: Object = node.get_script()
	if script is Script and str(script.get(&"resource_path")) != "":
		return str(script.get(&"resource_path")).get_file()
	return node.get_class()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		write()


func write() -> void:
	if _written or out_path == "" or _frames == 0:
		return
	_written = true
	var rows: Array[Dictionary] = []
	for label: String in _series:
		rows.append(_row(label, _series[label]))
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["mean_ms"] > b["mean_ms"])
	var doc: Dictionary = {
		"schema": "gtai.node-spans/1",
		"frames": _frames,
		"rows": rows,
		"flush_order": _seq,
		"worst_frames": _worst(WORST_FRAMES, WORST_LABELS),
	}
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(out_path.get_base_dir())
	var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if f == null:
		Log.warn("bench", "node spans: cannot write %s" % out_path)
		return
	@warning_ignore("return_value_discarded")
	f.store_string(JSON.stringify(doc, "  "))
	f.close()
	Log.info("bench", "node spans -> %s (%d frames, %d rows)" % [out_path, _frames, rows.size()])
	if keep_series:
		_write_series()


## Rows' microseconds and redraws a frame, and the tick each frame showed.
func _write_series() -> void:
	var us: Dictionary[String, Array] = {}
	for label: String in _series:
		us[label] = Array(_series[label]).map(func(ms: float) -> int: return roundi(ms * 1000.0))
	var f: FileAccess = FileAccess.open(out_path + ".series.json", FileAccess.WRITE)
	var doc: Dictionary = {"redraws": _series_hits, "ticks": _ticks, "us": us}
	if f == null or not f.store_string(JSON.stringify(doc)):
		Log.warn("bench", "node spans: no series beside %s" % out_path)


## n12: the `count` frames with the most span time in all, each with its `top` labels, so a
## spike names its node (frame = the span series' index, about FightFrames' frame index).
func _worst(count: int, top: int) -> Array[Dictionary]:
	var sums: PackedFloat32Array = PackedFloat32Array()
	@warning_ignore("return_value_discarded")
	sums.resize(_frames)
	for label: String in _series:
		var s: PackedFloat32Array = _series[label]
		for i: int in mini(s.size(), _frames):
			sums[i] += s[i]
	var order: Array[int] = []
	for i: int in _frames:
		order.append(i)
	order.sort_custom(func(a: int, b: int) -> bool: return sums[a] > sums[b])
	var out: Array[Dictionary] = []
	for i: int in order.slice(0, count):
		var at: Dictionary[String, float] = {}
		for label: String in _series:
			if i < _series[label].size() and _series[label][i] > 0.0:
				at[label] = _series[label][i]
		var labels: Array[String] = at.keys()
		labels.sort_custom(func(a: String, b: String) -> bool: return at[a] > at[b])
		var named: Dictionary[String, float] = {}
		for label: String in labels.slice(0, top):
			named[label] = snappedf(at[label], 0.001)
		out.append({"frame": i, "sum_ms": snappedf(sums[i], 0.001), "top": named})
	return out


func _row(label: String, s: PackedFloat32Array) -> Dictionary:
	var total: float = 0.0
	for v: float in s:
		total += v
	var sorted: PackedFloat32Array = s.duplicate()
	sorted.sort()
	var n: int = sorted.size()
	return {
		"label": label,
		"nodes_last_scan": _nodes.get(label, 0),
		"mean_ms": snappedf(total / maxf(1.0, n), 0.001),
		"p99_ms": snappedf(sorted[mini(n - 1, floori(n * 0.99))], 0.001),
		"max_ms": snappedf(sorted[n - 1], 0.001),
	}


## Stamps the moment the node after it starts its _process.
class SpanMark:
	extends Node
	var us: int = 0
	var head: Callable = Callable()

	func _process(_delta: float) -> void:
		us = Time.get_ticks_usec()
		if head.is_valid():
			head.call_deferred()
