extends Node
## n40 gfx: a gauntlet street take that starts late. Runs dev/gauntlet/gauntlet.tscn as a child (all
## of its flags apply), hurries the sim (Engine.time_scale) until shortly before tick <from>, then
## saves the rendered frame every <every> ticks up to <to> into <dir> and quits:
##   --street-take=<from>,<to>,<every>,<abs dir>[,<res:// scene>]   (a flag registry capture row)
## With a scene (e.g. the car reel) it runs that instead and counts drawn frames, not sim ticks.
## Encode the PNGs with ffmpeg and delete them (gtai-cap rules). Dev only.

const GAUNTLET: String = "res://dev/gauntlet/gauntlet.tscn"
const FLAG: String = "--street-take"
## Physics steps per rendered frame while hurrying (Engine.max_physics_steps_per_frame caps it).
const HURRY: float = 8.0
## Ticks before <from> at which the run slows back to one tick a frame (the camera settles).
const SETTLE: int = 120

var _from: int = 0
var _to: int = 0
var _every: int = 1
var _dir: String = ""
var _game: Node = null
var _last: int = -1
var _saved: int = 0
var _scene: String = GAUNTLET


func _ready() -> void:
	var parts: PackedStringArray = LaunchArgs.value(FLAG).split(",")
	if parts.size() < 4:
		Log.error("street_take", "%s=<from>,<to>,<every>,<abs dir> is required" % FLAG)
		get_tree().quit(2)
		return
	_from = parts[0].to_int()
	_to = parts[1].to_int()
	_every = maxi(parts[2].to_int(), 1)
	_dir = parts[3]
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(_dir)
	Engine.max_physics_steps_per_frame = int(HURRY)
	_scene = parts[4] if parts.size() > 4 else GAUNTLET
	_game = (load(_scene) as PackedScene).instantiate()
	add_child(_game)
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_after_draw)


func _tick() -> int:
	if _scene != GAUNTLET:
		return Engine.get_frames_drawn()
	var session: GauntletSession = _game.get(&"session") if _game != null else null
	return session.tick() if session != null else -1


func _process(_delta: float) -> void:
	var t: int = _tick()
	var hurry: bool = _scene == GAUNTLET and t >= 0 and t < _from - SETTLE
	Engine.time_scale = HURRY if hurry else 1.0


func _after_draw() -> void:
	var t: int = _tick()
	if t < _from or t == _last:
		return
	if t > _to:
		Log.info("street_take", "saved %d frames, ticks %d-%d" % [_saved, _from, _to])
		RenderingServer.frame_post_draw.disconnect(_after_draw)
		get_tree().quit(0)
		return
	_last = t
	if (t - _from) % _every != 0:
		return
	var img: Image = get_viewport().get_texture().get_image()
	if img.save_png(_dir.path_join("f_%06d.png" % t)) == OK:
		_saved += 1
