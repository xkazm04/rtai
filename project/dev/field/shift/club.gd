extends Node
## A swung eight-bar minor blues in the Sump. C4 is key zero. The brass
## patch has its own pitch attack and valve flutter. The house rhythm
## section borrows the side-mission sample bank.

const PATCH = RewireSamples09.Sound
const REST: int = -99
const ROOTS: Array[int] = [5, 5, 10, 10, 5, 2, 7, 0]
const VOICING: Array[Vector3i] = [
	Vector3i(-4, 3, 7),
	Vector3i(-4, 3, 6),
	Vector3i(-8, -4, 2),
	Vector3i(-8, -4, 3),
	Vector3i(-4, 3, 7),
	Vector3i(-6, 0, 3),
	Vector3i(-5, 1, 5),
	Vector3i(-2, 4, 8)
]
const HORN: Array[int] = [
	REST,
	12,
	15,
	17,
	15,
	12,
	REST,
	11,
	10,
	REST,
	REST,
	8,
	7,
	5,
	REST,
	REST,
	REST,
	10,
	13,
	17,
	REST,
	20,
	17,
	15,
	13,
	REST,
	10,
	8,
	REST,
	7,
	8,
	REST,
	12,
	REST,
	8,
	7,
	5,
	REST,
	12,
	13,
	15,
	18,
	REST,
	15,
	12,
	10,
	REST,
	9,
	10,
	REST,
	REST,
	13,
	12,
	REST,
	10,
	REST,
	8,
	7,
	REST,
	4,
	5,
	REST,
	REST,
	REST,
]
var _voices: Array[AudioStreamPlayer] = []
var _reed: AudioStreamWAV
var _next := 0


func _ready() -> void:
	RewireSamples09.prepare()
	_reed = _mouthpiece()
	for i: int in 19:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_voices.append(player)


func _mouthpiece() -> AudioStreamWAV:
	const RATE := 22050
	const COUNT := 15560
	var out := AudioStreamWAV.new()
	out.mix_rate = RATE
	out.format = AudioStreamWAV.FORMAT_16_BITS
	var data := PackedByteArray()
	@warning_ignore("return_value_discarded")
	data.resize(COUNT * 2)
	var phase := .0
	for i: int in COUNT:
		var t := float(i) / RATE
		var flutter := sin(t * TAU * 4.4) * smoothstep(.096, .38, t)
		var bend := 1. - .037 * exp(-48. * t) + .0051 * flutter
		phase += TAU * 261.626 / RATE * bend
		var bite := .619 + .342 * sin(1.2 + 9. * t)
		var y := sin(phase) + bite * (sin(2. * phase) * .372 + sin(phase * 3. + .491) * .213)
		y += bite * .114 * sin(phase * 4. + .122)
		var envelope := smoothstep(.0, .043, t) * (1. - smoothstep(.217, .644, t))
		data.encode_s16(i * 2, roundi(y * envelope * 12743.))
	out.data = data
	return out


func advance(c: ShiftCase01) -> void:
	if c.aired >= 0 and c.aired < 90:
		if c.aired == 18:
			_play(PATCH.RIM, -11, -13.)
			_play(PATCH.KICK, -3, -15.)
		return
	if c.freed() and c.paid < 78:
		_fanfare(c.paid)
		return
	var tick := c.tick - 1
	var bar := floori(tick / 144.) % 8
	var beat := floori(tick / 36.) % 4
	var edge := tick % 36
	if edge == 0:
		_low(bar, beat)
	if edge == 0 or edge == 23:
		var note := HORN[bar * 8 + beat * 2 + int(edge != 0)]
		if note != REST and (floori(tick / 1152.) % 3 != 1 or beat == 3):
			_play(-1, note, -22. if c.aired < 0 else -27.)
	if edge == 23:
		_play(PATCH.HAT, 3, -23.)
	if (edge == 23 and beat in [0, 2]) or (beat == 2 and edge == 0):
		var voicing := VOICING[bar]
		for key: int in [voicing.x, voicing.y, voicing.z]:
			_play(PATCH.KEYS, key, -24.)
	if tick % 288 == 278:
		_play(PATCH.RIM, -1, -24.)


func _fanfare(tick: int) -> void:
	const CHORD: Array[int] = [5, 8, 12, 15]
	if tick >= 20 and tick <= 35 and tick % 5 == 0:
		_play(PATCH.KEYS, CHORD[floori((tick - 20) / 5.)], -18.)
	if tick == 59:
		_play(PATCH.RIM, 5, -18.)
		_play(-1, 17, -23.)


func _low(bar: int, beat: int) -> void:
	var line: Array[int] = [ROOTS[bar], ROOTS[bar] - 5, ROOTS[bar], ROOTS[(bar + 1) % 8] - 1]
	_play(PATCH.BASS, line[beat], -14.5 if beat % 2 == 0 else -17.)
	_play(PATCH.HAT, 7, -24.)
	if beat % 2 == 0:
		_play(PATCH.KICK, 2, -18.)
	else:
		_play(PATCH.RIM, -4, -20.)


func _play(patch: int, key: int, gain: float) -> void:
	var player := _voices[_next]
	_next = (_next + 1) % _voices.size()
	player.stream = _reed if patch < 0 else RewireSamples09.at(patch)
	player.pitch_scale = pow(2., float(key) / 12.)
	player.volume_db = gain
	player.play()
