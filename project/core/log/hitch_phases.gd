class_name HitchPhases
extends Node
## TEL-03 v2 (PF-02): where a long frame's time went, as FightFrames splits it (perf-city): `script`
## = the previous frame's whole _process pass (first-priority mark -> last-priority mark), `flush` =
## its end -> frame_pre_draw (deferred calls and script `_draw`), `draw` = pre -> post draw (render
## CPU and the swap), `pump` = post draw -> this frame's first _process minus the physics frames
## (the OS event pump, input, timers), `physics` = the physics frames' own span. Ints only: the
## recorder reads them on a frame over its threshold, nothing is built per frame.

var first_us: int = 0
var prev_first_us: int = 0
var last_us: int = 0
var pre_us: int = 0
var post_us: int = 0
var prev_phys_us: int = 0
var _phys_acc_us: int = 0
var _first: First = null


func _ready() -> void:
	process_priority = 4096  # after every other node: the frame's script work is in
	process_physics_priority = 4096
	_first = First.new()
	_first.phases = self
	_first.process_priority = -4096  # before every other node
	_first.process_physics_priority = -4096
	add_child(_first)
	var err: int = RenderingServer.frame_pre_draw.connect(_on_pre_draw)
	err |= RenderingServer.frame_post_draw.connect(_on_post_draw)
	if err != OK:
		Log.warn("hitch", "draw marks unavailable (%d)" % err)


func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_on_pre_draw):
		RenderingServer.frame_pre_draw.disconnect(_on_pre_draw)
		RenderingServer.frame_post_draw.disconnect(_on_post_draw)


func _process(_delta: float) -> void:
	last_us = Time.get_ticks_usec()


func _physics_process(_delta: float) -> void:
	_phys_acc_us += Time.get_ticks_usec() - _first.phys_us


## The previous frame's phases in ms, read during this frame's _process (after the first mark).
func split_ms() -> Dictionary:
	var script_us: int = last_us - prev_first_us if last_us >= prev_first_us else 0
	var pump_us: int = first_us - post_us - prev_phys_us if post_us > 0 else 0
	return {
		"script_ms": snappedf(script_us / 1000.0, 0.01),
		"flush_ms": snappedf(maxi(0, pre_us - last_us) / 1000.0, 0.01),
		"draw_ms": snappedf(maxi(0, post_us - pre_us) / 1000.0, 0.01),
		"pump_ms": snappedf(maxi(0, pump_us) / 1000.0, 0.01),
		"physics_ms": snappedf(prev_phys_us / 1000.0, 0.01),
	}


func _on_first() -> void:
	prev_first_us = first_us
	first_us = Time.get_ticks_usec()
	prev_phys_us = _phys_acc_us
	_phys_acc_us = 0


func _on_pre_draw() -> void:
	pre_us = Time.get_ticks_usec()


func _on_post_draw() -> void:
	post_us = Time.get_ticks_usec()


## Stamps the start of the frame's _process pass and of each physics frame.
class First:
	extends Node
	var phases: HitchPhases = null
	var phys_us: int = 0

	func _process(_delta: float) -> void:
		phases._on_first()

	func _physics_process(_delta: float) -> void:
		phys_us = Time.get_ticks_usec()
