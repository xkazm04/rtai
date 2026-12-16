extends Node
## A chime is an actual port signal. All playback shares the game mixer.
var _service: AudioService
var _tread: int = 0


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_service = AudioService.new(AudioTables.shipped(), BossMusic.SEED)
	add_child(_service)
	_service.loops.set_on(&"city_ambience", true, -12.)


func sync(s: SilentRun06) -> void:
	if not _service:
		return
	var step: int = floori(s.runner.travelled / .783)
	var cue: StringName = s.sound
	if cue.is_empty() and step != _tread:
		cue = &"servo" if s.runner.loud and step % 3 == 0 else &"footstep"
	if not cue.is_empty():
		@warning_ignore("return_value_discarded")
		_service.cue(cue, Vector2(.0, 2.), s.tick)
	_tread = step
