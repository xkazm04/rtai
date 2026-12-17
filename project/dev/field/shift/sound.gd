extends Node
## Cues go through the project's shared mixer.
const Club = preload("res://dev/field/shift/club.gd")
var _band: Club
var _service: AudioService
var _step: int


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_service = AudioService.new(AudioTables.shipped(), BossMusic.SEED)
	add_child(_service)
	_service.loops.set_on(&"city_ambience", true, -18.)
	_band = Club.new()
	add_child(_band)


func sync(c: ShiftCase01) -> void:
	if not _service:
		return
	_band.advance(c)
	var step: int = floori(c.quay.travelled / .776)
	if c.sound != &"":
		_play(c.sound, c.tick)
	elif step != _step:
		_play(&"servo" if c.leader == 2 and step % 4 == 0 else &"footstep", c.tick)
	elif c.seal == 24:
		_play(&"servo_horn", c.tick)
	_step = step


func _play(id: StringName, tick: int) -> void:
	@warning_ignore("return_value_discarded")
	_service.cue(id, Vector2(0, 2.), tick)
