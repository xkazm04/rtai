extends Node
## A continuous reel, one identical play sequence per style. Render at --fixed-fps 60.
const IDS: Array[String] = ["carbon", "night", "signal_lost", "express", "edition"]
const SHOTS: Array[int] = [80, 142, 170, 235, 310, 365, 415, 430, 500, 640, 780, 870]
const LENGTH: int = 900
var _index: int = 0
var _frame: int = 0
var _stage: DeliveryStage
var _out: String


func _ready() -> void:
	_out = ProjectSettings.globalize_path("res://../build/servo3d/reel")
	var err: Error = DirAccess.make_dir_recursive_absolute(_out)
	if err != OK:
		Log.warn("servo3d", error_string(err))
		get_tree().quit(2)
		return
	_next()
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_capture)


func _next() -> void:
	if _stage:
		remove_child(_stage)
		_stage.queue_free()
	if _index == IDS.size():
		get_tree().quit()
		return
	var scene: PackedScene = load("res://dev/servo3d/%s.tscn" % IDS[_index])
	_stage = scene.instantiate() as DeliveryStage
	_stage.demo = true
	add_child(_stage)
	_frame = 0


func _capture() -> void:
	if _index >= IDS.size():
		return
	_frame += 1
	if _frame in SHOTS:
		var file: String = "%s/%s_%04d.png" % [_out, IDS[_index], _frame]
		var err: Error = get_viewport().get_texture().get_image().save_png(file)
		if err != OK:
			Log.warn("servo3d", error_string(err))
			get_tree().quit(2)
	if _frame == LENGTH:
		_index += 1
		_next.call_deferred()
