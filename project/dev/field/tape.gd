extends Node
## Play a developer-authored stream of discrete actions through the viewport.
## No pilot, direct card indices, scene paths or domain state come from the tape.
const ROSTER := preload("res://dev/field/roster.gd")
const ALLOWED: Array[String] = ["ui_left", "ui_right", "ui_up", "ui_down", "ui_accept", "interact"]
var _run := FieldSession.new()
var _taps: Dictionary = {}
var _stills: Array[int] = []
var _dir: String
var _tail: int
var _movie: bool
var _saved: int
var _last: int


func _ready() -> void:
	set_physics_process(false)
	var parsed: Variant = JSON.parse_string(OS.get_environment("RTAI_FIELD_TAPE"))
	var packet: Dictionary = parsed if parsed is Dictionary else {}
	if not _read(packet):
		get_tree().quit(2)
		return
	if not _stills.is_empty():
		@warning_ignore("return_value_discarded")
		RenderingServer.frame_post_draw.connect(_photo)
	set_physics_process(true)


func _read(packet: Dictionary) -> bool:
	var id: String = str(packet.get("id", ""))
	if not ROSTER.available(id) or not packet.get("taps") is Dictionary:
		return false
	_last = clampi(str(packet.get("ticks", 0)).to_int(), 1, 10800)
	_taps = packet["taps"]
	for key: String in _taps:
		if int(key) < 1 or int(key) > _last or not ALLOWED.has(str(_taps[key])):
			return false
	for stamp: Variant in packet.get("frames", []):
		_stills.append(str(stamp).to_int())
	_movie = packet.get("film", false)
	_tail = 90 if _movie else 1
	_dir = "res://../build/studio/alternate/%s/" % id
	PlayerActions.shipped(true).install()
	PlayerSettings.shared().apply()
	@warning_ignore("return_value_discarded")
	PlayerActions.install_menu_pad()
	InputTap.mount(get_tree())
	Loc.joke = true
	var scene: PackedScene = load(ROSTER.path(id))
	var game: Node = scene.instantiate()
	if not _run.begin(id, game, false):
		game.free()
		return false
	add_child(game)
	return true


func _physics_process(_dt: float) -> void:
	if not _run.outcome.is_empty() or _run.ticks >= _last:
		_tail -= 1
		if _tail == 0:
			_finish()
		return
	var action: String = _taps.get(str(_run.ticks + 1), "")
	if not action.is_empty():
		_tap(action)
	var final: StringName = _run.advance(false)
	if _movie and not final.is_empty():
		_run.release_movie_audio()


func _tap(key: String) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = StringName(key)
		event.pressed = down
		get_viewport().push_input(event, true)


func _photo() -> void:
	if _run.ticks not in _stills or _run.ticks == _saved:
		return
	var path: String = ProjectSettings.globalize_path(_dir + "device-%d.png" % _run.ticks)
	if get_viewport().get_texture().get_image().save_png(path) != OK:
		get_tree().quit(2)
	_saved = _run.ticks


func _finish() -> void:
	set_physics_process(false)
	if _run.outcome.is_empty():
		_run.cancel()
	var file := FileAccess.open(_dir + "receipt.json", FileAccess.WRITE)
	var ok: bool = file != null and file.store_string(JSON.stringify(_run.receipt()))
	get_tree().quit(0 if ok else 2)
