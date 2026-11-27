class_name RoundProbeStills
extends RefCounted
## n32 melee 01a: round_probe's lossless frames. `ref.png` on REF_TICK (before the first round),
## `r<tick>.png` on each tick `want` named. A frame is read after the tick's draw.

const REF_TICK: int = 62

var _owner: Node = null
var _dir: String = ""
var _ticks: Dictionary[int, bool] = {}


func _init(owner: Node, dir: String) -> void:
	_owner = owner
	_dir = dir
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(dir)


func want(tick: int) -> void:
	_ticks[tick] = true


func step(tick: int) -> void:
	if tick == REF_TICK:
		_save("ref")
	elif _ticks.has(tick):
		_save("r%d" % tick)


func _save(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = _owner.get_viewport().get_texture().get_image()
	var path: String = "%s/%s.png" % [_dir, name]
	var err: Error = img.save_png(path)
	Log.info("round_probe", "still %s %s" % [path, error_string(err)])
