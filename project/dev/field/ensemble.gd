extends Node
## Trigger prebuilt notes in a small voice pool. Only the field adapter owns a
## clock. The music bus retains its user gain, fades and ducking.
const VOICES := 20
var _voices: Array[AudioStreamPlayer] = []
var _next: int = 0


func _ready() -> void:
	RewireSamples09.prepare()
	for i: int in VOICES:
		var player := AudioStreamPlayer.new()
		player.bus = &"music"
		add_child(player)
		_voices.append(player)


func note(patch: int, semitones: int, gain: float) -> void:
	strike(RewireSamples09.at(patch), semitones, gain)


func strike(stream: AudioStream, semitones: int, gain: float) -> void:
	var player := _voices[_next]
	_next = (_next + 1) % VOICES
	player.stream = stream
	player.pitch_scale = pow(2., float(semitones) / 12.)
	player.volume_db = gain
	player.play()
