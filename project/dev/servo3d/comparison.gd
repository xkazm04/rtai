extends Node
## A continuous reel, one identical play sequence per style. Render at --fixed-fps 60.
const SHOTS: Array[int] = [80, 142, 170, 235, 310, 365, 415, 430, 454, 500, 583, 640, 780, 870]
const LENGTH: int = 900
var _ids: Array = DuelCatalog3D.STYLES.keys()
var _index: int = 0
var _frame: int = 0
var _stage: DuelStage3D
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
	if _index == _ids.size():
		get_tree().quit()
		return
	_stage = DuelStage3D.new()
	_stage.boss_id = &"servo"
	_stage.art = _ids[_index]
	_stage.demo = true
	add_child(_stage)
	_frame = 0


func _capture() -> void:
	if _index >= _ids.size():
		return
	_frame += 1
	if _frame in SHOTS:
		var file: String = "%s/%s_%04d.png" % [_out, _ids[_index], _frame]
		var err: Error = get_viewport().get_texture().get_image().save_png(file)
		if err != OK:
			Log.warn("servo3d", error_string(err))
			get_tree().quit(2)
	if _frame == LENGTH:
		_index += 1
		_next.call_deferred()
