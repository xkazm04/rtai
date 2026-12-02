class_name HitchRecorder
extends RefCounted
## TEL-03: every frame over THRESHOLD_MS is recorded to this session's hitch log (HitchSession:
## `user://logs/hitches/<utc>-<pid>.jsonl`, a header line first) with the engine's own timings, the
## game's and the frame's phases (HitchPhases), and attributed: `outside` (the whole process
## stalled: the FrameCanary woke late too), `pipeline` (a shader/pipeline compile happened), `game`
## (our sim, streaming and draw work), `render` (render-server CPU/GPU), `present` (the draw phase,
## which ends in the swap, waited far longer than the render server worked: the driver /
## compositor held the swap chain), `script` (other nodes' _process, or that pass and its flush
## together), `flush` (deferred calls and script `_draw`), `pump` (the OS event pump, input and
## timers before the frame), else `unexplained` (no phase holds half the wall time).
## attribute_v1 is the rule before PF-02.

const THRESHOLD_MS: float = 25.0
const KEEP: int = 256
const PIPELINE_MONITORS: Array[Performance.Monitor] = [
	Performance.PIPELINE_COMPILATIONS_CANVAS,
	Performance.PIPELINE_COMPILATIONS_MESH,
	Performance.PIPELINE_COMPILATIONS_SURFACE,
	Performance.PIPELINE_COMPILATIONS_DRAW,
	Performance.PIPELINE_COMPILATIONS_SPECIALIZATION,
]

var records: Array[Dictionary] = []
var frames: int = 0
## Where records go: "" = this session's file under HitchSession.DIR (rotated); a path = there.
var log_path: String = ""
var phases: HitchPhases = null
var _canary: FrameCanary = FrameCanary.new()
var _viewport: RID
var _last_pipelines: int = 0
var _tick_source: Callable
var _bytes: int = 0


## `host` (optional, the World) gets the phase marks as a child; without it the phases read 0.
func start(viewport: RID, tick_source: Callable, host: Node = null) -> void:
	_viewport = viewport
	_tick_source = tick_source
	if log_path == "" and LaunchArgs.has("--hitch-log"):  # PF-02: a tool run names its file
		log_path = LaunchArgs.value("--hitch-log")
	RenderingServer.viewport_set_measure_render_time(viewport, true)
	_last_pipelines = _pipelines()
	_canary.start()
	if host != null:
		phases = HitchPhases.new()
		phases.name = "HitchPhases"
		host.add_child(phases)


func stop() -> void:
	_canary.stop()
	if phases != null and is_instance_valid(phases) and not phases.is_queued_for_deletion():
		phases.queue_free()
	phases = null


## Called once per frame with the wall time of the previous frame and our own work in it.
func frame(wall_ms: float, game_ms: float) -> void:
	frames += 1
	var pipes: int = _pipelines()
	var compiled: int = pipes - _last_pipelines if pipes >= _last_pipelines else pipes
	_last_pipelines = pipes
	var gap_ms: float = _canary.take_max_gap_ms()
	if wall_ms <= THRESHOLD_MS:
		return
	var rec: Dictionary = {
		"session": HitchSession.id(),
		"frame": frames,
		"tick": _tick_source.call() if _tick_source.is_valid() else -1,
		"wall_ms": snappedf(wall_ms, 0.01),
		"game_ms": snappedf(game_ms, 0.01),
		"process_ms": snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.01),
		"render_cpu_ms": snappedf(_render_cpu_ms(), 0.01),
		"render_gpu_ms":
		snappedf(RenderingServer.viewport_get_measured_render_time_gpu(_viewport), 0.01),
		"pipelines": compiled,
		"canary_gap_ms": snappedf(gap_ms, 0.01),
	}
	rec.merge(_split())
	rec["cause"] = attribute(rec)
	records.append(rec)
	if records.size() > KEEP:
		records.remove_at(0)
	_write(rec)


## The cause of one hitch record (see the class doc). Pure, so tests pin the rule.
static func attribute(rec: Dictionary) -> String:
	var v1: String = attribute_v1(rec)
	if v1 != "unexplained":
		return v1
	var half: float = rec["wall_ms"] * 0.5
	var script: float = rec.get("script_ms", 0.0)
	var flush: float = rec.get("flush_ms", 0.0)
	var pump: float = rec.get("pump_ms", 0.0)
	var physics: float = rec.get("physics_ms", 0.0)
	if script >= half:
		return "script"
	if flush >= half:
		return "flush"
	if pump + physics >= half:
		return "pump"
	if script + flush >= half:
		return "script"  # split across the process pass and its flush: script work either way
	return "unexplained"


## The rule before PF-02 (TEL-03 v1): outside, pipeline, game, render, present, else unexplained.
static func attribute_v1(rec: Dictionary) -> String:
	var wall: float = rec["wall_ms"]
	var canary: float = rec["canary_gap_ms"]
	var pipelines: int = rec["pipelines"]
	var game: float = rec["game_ms"]
	var render_cpu: float = rec["render_cpu_ms"]
	var render_gpu: float = rec["render_gpu_ms"]
	var render: float = render_cpu + render_gpu
	if canary >= wall * 0.5:
		return "outside"
	if pipelines > 0:
		return "pipeline"
	if game >= wall * 0.5:
		return "game"
	if render >= wall * 0.5:
		return "render"
	var draw: float = rec.get("draw_ms", 0.0)
	if draw - render_cpu >= wall * 0.5:
		return "present"
	return "unexplained"


func _split() -> Dictionary:
	if phases != null and is_instance_valid(phases) and phases.is_inside_tree():
		return phases.split_ms()
	return {"script_ms": 0.0, "flush_ms": 0.0, "draw_ms": 0.0, "pump_ms": 0.0, "physics_ms": 0.0}


func _render_cpu_ms() -> float:
	var vp: float = RenderingServer.viewport_get_measured_render_time_cpu(_viewport)
	return vp + RenderingServer.get_frame_setup_time_cpu()


static func _pipelines() -> int:
	var n: int = 0
	for m: Performance.Monitor in PIPELINE_MONITORS:
		n += int(Performance.get_monitor(m))
	return n


## Appends one line (the session header first when the file is new); opened and closed per
## record: only frames over the threshold write, and two processes never share a file.
func _write(rec: Dictionary) -> void:
	var path: String = log_path
	if path == "":
		path = HitchSession.default_path()
		HitchSession.rotate_once()
	if _bytes >= HitchSession.SESSION_BYTES:
		return
	if DirAccess.make_dir_recursive_absolute(path.get_base_dir()) != OK:
		return
	var exists: bool = FileAccess.file_exists(path)
	var file: FileAccess = FileAccess.open(
		path, FileAccess.READ_WRITE if exists else FileAccess.WRITE
	)
	if file == null:
		return
	file.seek_end()
	var ok: bool = true
	if not exists:
		ok = file.store_line(JSON.stringify(HitchSession.header(), "", true))
	ok = file.store_line(JSON.stringify(rec, "", true)) and ok
	_bytes = file.get_length()
	file.close()
	if not ok:
		Log.warn("hitch", "could not write %s" % path)
