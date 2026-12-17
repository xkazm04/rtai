class_name RewireScore09
extends Node
## A lightly swung 112.5 bpm café groove. The same 60 Hz clock drives cue points
## and the score. No AudioServer changes, timers or independent game clock.
const SOUND = RewireSamples09.Sound
const STAGE = RewireClock09.Stage
const CARD = RewireShoe09.Card
const ROOT: Array[int] = [2, 7, 0, 9, 2, 7, 4, 9]
const CHORDS: Array[Vector4i] = [
	Vector4i(5, 9, 12, 16),
	Vector4i(5, 9, 11, 16),
	Vector4i(4, 7, 11, 14),
	Vector4i(4, 7, 13, 16),
	Vector4i(5, 9, 12, 16),
	Vector4i(5, 8, 11, 14),
	Vector4i(4, 7, 11, 14),
	Vector4i(4, 7, 11, 13)
]
const TUNE: Array[int] = [16, 19, 17, 14, 16, 12, 11, 9, 12, 16, 19, 21, 20, 19, 16, 13]
var voices: Array[AudioStreamPlayer] = []
var _next: int
var _picked: int = -1
var _taps: int
var _locks: int


func _ready() -> void:
	RewireSamples09.prepare()
	for i: int in 22:
		var actor := AudioStreamPlayer.new()
		add_child(actor)
		voices.append(actor)


func _play(patch: int, key: int, gain: float) -> void:
	var channel: AudioStreamPlayer = voices[_next]
	_next = (_next + 1) % voices.size()
	channel.stream = RewireSamples09.at(patch)
	channel.pitch_scale = pow(2., float(key) / 12.)
	channel.volume_db = gain
	channel.play()


func update(d: RewireClock09) -> void:
	if d.stage == STAGE.END:
		_finale(d)
		return
	_rhythm(d.tick - 1, d.shoe.night)
	if d.stage in [STAGE.HAND, STAGE.DRAFT] and d.pick != _picked:
		_play(SOUND.TICK, d.pick * 2, -17.)
	_picked = d.pick
	if d.stage == STAGE.STEP and d.age % d.grid.STRIDE == d.grid.STRIDE - 2:
		_play(SOUND.TICK, 5, -12.)
	if d.error == 34:
		_play(SOUND.ZAP, -17, -14.)
	if d.age == 0:
		_turn(d)
	if d.stage == STAGE.TAKE and d.pledge.paid >= 0 and d.age == 9:
		_play(SOUND.THUD, 3, -9.)
		_play(SOUND.ZAP, -12, -9.)
	if d.stage == STAGE.DRAW and d.age in [3, 7, 11, 15, 19]:
		_play(SOUND.CARD, 1 + d.age % 8, -19.)
	if d.stage in [STAGE.PLAY, STAGE.REPLY]:
		_cast(d)


func _turn(d: RewireClock09) -> void:
	match d.stage:
		STAGE.STEP:
			_play(SOUND.ZAP, 6, -21.)
			_play(SOUND.TICK, -9, -9.)
		STAGE.PLAY:
			_play(SOUND.CARD, 0, -12.)
			_play(SOUND.CHIME, -12 + 2 * d.slot, -20.)
		STAGE.DRAFT:
			_play(SOUND.CHIME, -5, -16.)
			_play(SOUND.CHIME, 2, -17.)
		STAGE.TAKE:
			_play(SOUND.CARD, -6, -12.)
			_play(SOUND.KEYS, 19, -16.)
		STAGE.REPLY:
			_play(SOUND.CARD, -9, -14.)


func _cast(d: RewireClock09) -> void:
	var t: int = d.age - d.contact
	if _locks != d.vault:
		_locks = d.vault
		_play(SOUND.CHIME, -5 + _locks * 4, -12.)
		_play(SOUND.RIM, -10, -15.)
	if d.taps != _taps:
		_taps = d.taps
		_play(SOUND.CHIME if d.precise else SOUND.TICK, 7 if d.precise else -22, -16.)
	if d.stage == STAGE.PLAY and d.card == CARD.ROLL and t == -20:
		_play(SOUND.ZAP, 8, -11.)
		_play(SOUND.THUD, -6, -12.)
	if t == -15 and not d.tapped and not (d.stage == STAGE.REPLY and d.flipped):
		_play(SOUND.TICK, 3, -15.)
	if d.stage == STAGE.REPLY:
		if t >= 0 and t % d.AGAIN == 0 and t < d.AGAIN * d.HITS[d.index()]:
			_play(SOUND.THUD, 4 if d.flipped or d.absorbed else -3, -9.)
			if d.absorbed or d.flipped:
				_play(SOUND.CHIME, 2, -13.)
		if t == -19:
			_play(SOUND.CARD, 9, -11.)
	elif t == 0:
		if RewireShoe09.attacks(d.card):
			_play(SOUND.THUD, -6 if d.card == CARD.BREAKER else 0, -7.)
			_play(SOUND.RIM, -3, -12.)
		else:
			_play(SOUND.ZAP, 4 if d.card == CARD.REWIRE else -10, -14.)
			_play(SOUND.CHIME, -5, -15.)


func _rhythm(t: int, night: bool) -> void:
	if night:
		t += 768
	var bar: int = (t >> 7) % 8
	var beat: int = t % 128
	var root: int = ROOT[bar]
	var keys: Vector4i = CHORDS[bar]
	if night and beat in [27, 89, 116]:
		_play(SOUND.HAT, -3, -26.)
	if beat in [0, 50, 80]:
		_play(SOUND.KICK, 0, -16.)
	if beat in [0, 42, 65, 99]:
		var offset: int = 7 if beat == 65 else 0
		_play(SOUND.BASS, root + offset, -16.)
	if beat in [34, 98]:
		_play(SOUND.RIM, 0, -18.)
	if beat in [2, 59, 84]:
		for i: int in 4:
			_play(SOUND.KEYS, keys[i], -25. if beat != 2 else -22.)
	if beat % 32 in [0, 18]:
		_play(SOUND.HAT, 1 if beat % 32 else 4, -24. if beat % 32 else -29.)
	if (t >> 10) % 2 and beat in [18, 81]:
		_play(SOUND.CHIME, TUNE[bar * 2 + int(beat == 81)] - 12, -24.)


func _finale(d: RewireClock09) -> void:
	if d.hp > 0 and d.dealer == 0 and d.vault < 3 and d.age in [8, 24, 50, 67]:
		_play(SOUND.THUD, 7 - (d.age >> 1), -10.)
		_play(SOUND.CARD, -12 + (d.age >> 2), -15.)
	if d.age in [1, 9, 17, 25, 33, 49]:
		var phrase: Array[int] = [0, 4, 7, 11, 14, 19]
		if d.hp <= 0:
			phrase = [9, 7, 4, 3, 2, 0]
		var step: int = mini(5, d.age >> 3)
		_play(SOUND.KEYS, phrase[step], -13.)
		if d.hp > 0:
			_play(SOUND.CHIME, phrase[step] - 12, -16.)
	if d.age == 1:
		_play(SOUND.THUD, -11, -13.)
