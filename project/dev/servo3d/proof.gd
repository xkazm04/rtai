extends Node
## Opt-in developer capture node for repeatable comparison frames on the same input sequence.
@export var frames: PackedInt32Array = [20, 160, 215, 265, 350, 490, 720, 1080]
var _frame: int = 0


func _ready() -> void:
	var dir: String = ProjectSettings.globalize_path("res://../build/servo3d")
	var err: Error = DirAccess.make_dir_recursive_absolute(dir)
	if err != OK:
		Log.warn("servo3d", error_string(err))
		get_tree().quit(2)
		return
	var stage: DeliveryStage = get_parent() as DeliveryStage
	stage.demo = true
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_capture)


func _physics_process(_delta: float) -> void:
	_frame += 1


func _capture() -> void:
	if _frame in frames:
		var file: String = "res://../build/servo3d/frame_%04d.png" % _frame
		var err: Error = get_viewport().get_texture().get_image().save_png(
			ProjectSettings.globalize_path(file)
		)
		if err != OK:
			Log.warn("servo3d", error_string(err))
			get_tree().quit(2)
	if _frame >= frames[-1]:
		get_tree().quit()
