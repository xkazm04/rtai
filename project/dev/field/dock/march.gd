extends Node
## The occupying force's drum cadence breaks into syncopated metal and a
## minor-second warning as the robots take over the two pressure lines.
const SOUND = RewireSamples09.Sound
const BASS: Array[int] = [2, 2, 3, 0, 2, 5, -2, -3]
const ECHO: Array[int] = [9, 5, 3, 2, 12, 9, 5, 3]
var _band := preload("res://dev/field/ensemble.gd").new()
var _bell: AudioStreamWAV
var _online: int = 0
var _alarm: int = 0


func _ready() -> void:
	add_child(_band)
	_bell = _hammer()


func sync(s: DockFront08) -> void:
	var t: int = s.tick - 1
	var bar: int = floori(t / 120.) % 8
	var beat: int = t % 120
	var note: int = BASS[bar]
	var siege: bool = s.units[1].fraction() < .9 or s.END - t < 1400
	if _online != s.pumps.count(1):
		_online = s.pumps.count(1)
		_band.note(SOUND.CHIME, -10 + 7 * _online, -10.)
		_band.note(SOUND.CHIME, -3 + 7 * _online, -15.)
	if s.wave > _alarm:
		_alarm = s.wave
		_band.strike(_bell, -5, -15.)
		_band.strike(_bell, -4, -18.)
	_rhythm(beat, bar, siege)
	if beat in [0, 45, 75]:
		_band.note(SOUND.BASS, note + (7 if beat == 45 else 0), -11.)
	if beat == 0:
		_band.strike(_bell, note - 12, -16.)
	if _online > 0 and beat in [15, 75]:
		_band.note(SOUND.KEYS, ECHO[bar], -18.)
	if _online > 1 and beat in [23, 53, 105]:
		_band.strike(_bell, ECHO[(bar + 1) % 8], -22. if beat == 53 else -17.)
	if siege and beat % 30 == 0:
		_band.strike(_bell, note - 5, -16.)


func _rhythm(t: int, bar: int, siege: bool) -> void:
	if t in [0, 45, 60] or siege and t == 82:
		_band.note(SOUND.KICK, 1, -11.)
	if t in [30, 90]:
		_band.note(SOUND.THUD, 6, -13.)
		_band.note(SOUND.RIM, -6, -15.)
	if bar in [3, 7] and t in [75, 82, 98, 112]:
		_band.note(SOUND.RIM, 0, -19.)
	if t % 15 == 0:
		_band.note(SOUND.HAT, -3, -23. if t % 30 else -26.)
	if siege and t % 15 == 7:
		_band.note(SOUND.HAT, 3, -27.)


func _hammer() -> AudioStreamWAV:
	const RATE := 22050
	const COUNT := 20745
	var data := PackedByteArray()
	@warning_ignore("return_value_discarded")
	data.resize(COUNT * 2)
	for i: int in COUNT:
		var t: float = float(i) / RATE
		var cycle := t * TAU * 261.6256
		var attack := sin(2.71 * cycle) * 1.94 * exp(-18. * t)
		var blade := sin(cycle + attack) + .43 * sin(cycle * 1.003)
		var air := sin(cycle * 2.003) + .68 * sin(cycle * 3.983)
		var amp := smoothstep(.0, .003, t) * (1. - smoothstep(.59, .929, t))
		var sample := blade * exp(-5.41 * t) + .27 * air * exp(-7.3 * t)
		data.encode_s16(i * 2, roundi(sample * 14471. * amp))
	var out := AudioStreamWAV.new()
	out.format = AudioStreamWAV.FORMAT_16_BITS
	out.mix_rate = RATE
	out.data = data
	return out
