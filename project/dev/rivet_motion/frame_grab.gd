extends Node
## n39 rivet: films any dev scene as stills, frame by frame (a movie is slow to write here; a png
## per frame is not, and ffmpeg turns the run into an mp4). The scene runs as always, with its own
## flags after `--`; this node only reads the viewport. Environment:
##   GTAI_GRAB_SCENE=<res:// scene>   the scene to run (the gauntlet, the arena, ...)
##   GTAI_GRAB_OUT=<abs dir>          f<frame>.png go there
##   GTAI_GRAB_FRAMES=<a-b>           the frames to save (--fixed-fps 60: one frame = one tick)
##   GTAI_GRAB_EVERY=<n>              save every nth frame of the range (default 1)
##   GTAI_GRAB_OPEN=<frame>           staging: at this frame Rivet is told a foe was opened (the
##                                    counter stance, which no bot ever stands still for)

const NEEDS_WINDOW: bool = true

var out_dir: String = OS.get_environment("GTAI_GRAB_OUT")
var _from: int = 0
var _to: int = -1
var _every: int = 1
var _frame: int = 0


func _ready() -> void:
	process_priority = 2000
	var span: String = OS.get_environment("GTAI_GRAB_FRAMES")
	_from = span.get_slice("-", 0).to_int()
	_to = span.get_slice("-", 1).to_int() if span.contains("-") else _from
	_every = maxi(OS.get_environment("GTAI_GRAB_EVERY").to_int(), 1)
	if out_dir != "":
		@warning_ignore("return_value_discarded")
		DirAccess.make_dir_recursive_absolute(out_dir)
	var scene: PackedScene = load(OS.get_environment("GTAI_GRAB_SCENE"))
	if scene == null:
		Log.error("grab", "GTAI_GRAB_SCENE names no scene")
		get_tree().quit(2)
		return
	add_child(scene.instantiate())
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_drawn)


func _process(_delta: float) -> void:
	_frame += 1
	if _frame == OS.get_environment("GTAI_GRAB_OPEN").to_int():
		for n: Node in find_children("*", "RivetBeatsView", true, false):
			(n as RivetBeatsView).feel.on_opening(false, Vector2.RIGHT)


func _drawn() -> void:
	if out_dir == "" or _frame < _from or _frame > _to or (_frame - _from) % _every != 0:
		return
	var image: Image = get_viewport().get_texture().get_image()
	var err: Error = image.save_png(out_dir.path_join("f%05d.png" % _frame))
	if err != OK:
		Log.error("grab", "frame %d: %s" % [_frame, error_string(err)])
