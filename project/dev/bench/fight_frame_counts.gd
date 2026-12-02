class_name FightFrameCounts
extends RefCounted
## PF-03 / PF-05: the load-independent counts beside FightFrames' wall times. Every sampled frame:
## texture and video MB (the series), nodes, objects and orphans (max and the last sampled frame:
## a log written at teardown would read a half-freed tree). After mark_play() (the first frame at
## or past WARM_TICKS of sim time, or a caller's mark) a frame whose texture MB rose by more than
## UPLOAD_MB is an upload after warm-up: first-use work on the frame. tools/perf/check.mjs reads
## `counts`; the series are for the reader.

const UPLOAD_MB: float = 0.25
const WARM_TICKS: int = 60
const MB: float = 1048576.0

var tex_mb: PackedFloat32Array = PackedFloat32Array()
var video_mb: PackedFloat32Array = PackedFloat32Array()
## PF-11 (the soak reads these per wave): nodes, objects and static memory MB every sampled frame.
var nodes: PackedInt32Array = PackedInt32Array()
var objects: PackedInt32Array = PackedInt32Array()
var static_mb: PackedFloat32Array = PackedFloat32Array()
var uploads_after_warm: int = 0
var upload_ticks: PackedInt32Array = PackedInt32Array()
var _played: bool = false
var _first_tick: int = -1
var _nodes_max: int = 0
var _end: Array[int] = [0, 0, 0]


## Marks the end of warm-up now (a scene that knows when play starts may call it).
func mark_play() -> void:
	_played = true


func sample(tick: int) -> void:
	if _first_tick < 0:
		_first_tick = tick
	if not _played and tick - _first_tick >= WARM_TICKS:
		mark_play()
	var tex: float = Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / MB
	if _played and not tex_mb.is_empty() and tex - tex_mb[-1] > UPLOAD_MB:
		uploads_after_warm += 1
		if upload_ticks.size() < 64:
			@warning_ignore("return_value_discarded")
			upload_ticks.append(tick)
	@warning_ignore_start("return_value_discarded")
	tex_mb.append(tex)
	video_mb.append(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / MB)
	static_mb.append(Performance.get_monitor(Performance.MEMORY_STATIC) / MB)
	_end[0] = _mon(Performance.OBJECT_NODE_COUNT)
	_end[1] = _mon(Performance.OBJECT_COUNT)
	_end[2] = _mon(Performance.OBJECT_ORPHAN_NODE_COUNT)
	nodes.append(_end[0])
	objects.append(_end[1])
	@warning_ignore_restore("return_value_discarded")
	_nodes_max = maxi(_nodes_max, _end[0])


## The fields FightFrames writes beside its series.
func doc() -> Dictionary:
	return {
		"counts":
		{
			"nodes_max": _nodes_max,
			"nodes_end": _end[0],
			"objects_end": _end[1],
			"orphans_end": _end[2],
			"uploads_after_warm": uploads_after_warm,
			"upload_ticks": Array(upload_ticks),
		},
		"tex_mb": Array(tex_mb),
		"video_mb": Array(video_mb),
		"nodes": Array(nodes),
		"objects": Array(objects),
		"static_mb": Array(static_mb),
	}


static func _mon(k: Performance.Monitor) -> int:
	return int(Performance.get_monitor(k))
