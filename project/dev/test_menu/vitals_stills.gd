extends SceneTree
## UX-13 stills (dev only, windowed): the range opened as the test menu opens it, with
## hud_vitals on in memory, at --ppm 32 and 48 (1920x1080); after Rivet has walked and taken a
## scripted hurt, one PNG per scale in $GTAI_STILLS_OUT. Exit 0 with both PNGs.
##   GTAI_STILLS_OUT=<dir> godot --path project --position 0,1440 -s <this script>

const KNOWN_FLAGS: PackedStringArray = []
const SCALES: Array[int] = [32, 48]
const SETTLE: int = 150

var _out: String = ""
var _i: int = 0
var _frame: int = 0
var _shots: int = 0


func _initialize() -> void:
	_out = OS.get_environment("GTAI_STILLS_OUT")  # not a flag: the range checks every flag
	SettingsStore.shared().override(&"hud_vitals", true)
	root.size = Vector2i(1920, 1080)
	_open()


func _open() -> void:
	TestModeLaunch.choose(TestModeLaunch.RANGE, 1)
	TestModeLaunch.flags = TestModeLaunch.flags + PackedStringArray(["--ppm=%d" % SCALES[_i]])
	_frame = 0
	@warning_ignore("return_value_discarded")
	change_scene_to_file(TestModeLaunch.RANGE)


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == SETTLE / 2:
		_hurt()
	if _frame < SETTLE:
		return false
	var file: String = _out.path_join("vitals_%dppm_1920x1080.png" % SCALES[_i])
	if root.get_texture().get_image().save_png(file) == OK:
		_shots += 1
	_i += 1
	if _i >= SCALES.size():
		printerr("vitals stills: %d PNGs in %s" % [_shots, _out])
		quit(0 if _shots == SCALES.size() else 1)
	else:
		_open()
	return false


## A third of Rivet's hp gone, so the bar and its pale tail both show.
func _hurt() -> void:
	var session: Object = current_scene.get(&"session") if current_scene != null else null
	var stage: Object = session.get(&"stage") if session != null else null
	var arena: Object = stage.get(&"arena") if stage != null else null
	var rivet: Object = arena.get(&"rivet") if arena != null else null
	if rivet != null:
		var max_hp: float = rivet.get(&"max_hp")
		rivet.set(&"hp", max_hp * 0.66)
