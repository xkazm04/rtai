extends Node
## Opt-in developer capture node for repeatable comparison frames on the same input sequence.
@export var frames: PackedInt32Array = [2820]
var _frame: int = 0
var _dir: String = ProjectSettings.globalize_path("res://../build/servo3d")
@onready var _stage: DeliveryStage = get_parent() as DeliveryStage


func _ready() -> void:
	var err: Error = DirAccess.make_dir_recursive_absolute(_dir)
	if err != OK:
		Log.warn("servo3d", error_string(err))
		get_tree().quit(2)
		return
	_stage.demo = true
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_capture)


func _capture() -> void:
	_frame += 1
	# Allow the movie mixer to release the two streaming playbacks before shutdown.
	if _frame == frames[-1] - 12:
		_stage.set_physics_process(false)
		_stage.audio.queue_free()
	if _frame in frames:
		var file: String = "%s/frame_%04d.png" % [_dir, _frame]
		var err: Error = get_viewport().get_texture().get_image().save_png(file)
		if err != OK:
			Log.warn("servo3d", error_string(err))
			get_tree().quit(2)
	if _frame >= frames[-1]:
		get_tree().quit()
