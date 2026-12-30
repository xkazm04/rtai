class_name StreetShots
extends Node
## Stills of a run at fixed ticks, to lay two builds' pictures over one another
## (tools/perf/same_shots.mjs). A still costs a tenth of a second, a filmed frame costs three.

var dir: String = ""
var every: int = 40
var tick_of: Callable = Callable()
var _last: int = -1


func _ready() -> void:
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(dir)
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_shoot)


func _shoot() -> void:
	var tick: int = tick_of.call()
	if tick == _last or tick % every != 0:
		return
	_last = tick
	var image: Image = get_viewport().get_texture().get_image()
	if image.save_png(dir.path_join("t%05d.png" % tick)) != OK:
		Log.error("bench", "cannot write a still to %s" % dir)
