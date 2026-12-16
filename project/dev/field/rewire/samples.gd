class_name RewireSamples09
extends RefCounted
## Short original mono patches, reused at different pitches by the sequencer.
enum Sound { KEYS, BASS, CHIME, HAT, RIM, KICK, CARD, ZAP, THUD, TICK }
const RATE: int = 22050
const SECONDS: Array[float] = [.937, .609, .542, .093, .173, .319, .242, .295, .316, .065]
static var _cache: Array[AudioStreamWAV] = []


static func prepare() -> void:
	if _cache.is_empty():
		for patch: int in SECONDS.size():
			_cache.append(_make(patch))


static func at(patch: int) -> AudioStreamWAV:
	return _cache[patch]


static func _make(patch: int) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	var data := PackedByteArray()
	var samples: int = ceili(SECONDS[patch] * RATE)
	@warning_ignore("return_value_discarded")
	data.resize(samples * 2)
	var prev: float = 0.
	var bright: float = 0.
	var noise: float = 0.
	for i: int in samples:
		var t: float = float(i) / RATE
		var point: float = sin((i + 139.) * 972.91) * 131137.
		var sample: float = fposmod(point, 2.) - 1.
		bright = (sample - prev) * .55
		noise = lerpf(noise, sample, .64)
		prev = sample
		var fade: float = minf(1., t * 641.) * minf(1., (samples - i) * .0027)
		var value: float = _voice(patch, t, noise, bright)
		data.encode_s16(i * 2, roundi(clampf(value, -1., 1.) * fade * 30444.))
	stream.data = data
	return stream


static func _voice(patch: int, t: float, n: float, h: float) -> float:
	var x: float = t * TAU
	var value: float = 0.
	match patch:
		Sound.KEYS:
			var a: float = x * 261.626
			var modulator: float = sin(a * 2.013) * (.193 + 1.49 * exp(-17. * t))
			var bell: float = sin(a + .67 * modulator) + .241 * sin(a * 1.006)
			value = bell * .538 * exp(-3.9 * t) + .113 * sin(a * 4.9) * exp(-23. * t)
		Sound.BASS:
			var a: float = 65.406 * x
			value = (.655 * sin(a + .19 * sin(a * 2.)) + .142 * sin(a * 2.)) * exp(-5.6 * t)
		Sound.CHIME:
			var a: float = 523.25 * x
			value = (.589 * sin(a) + .21 * sin(a * 3.018) + .09 * sin(a * 4.)) * exp(-9.1 * t)
		Sound.HAT:
			value = h * exp(-44. * t)
		Sound.RIM:
			var tone: float = .36 * sin(x * 219.) + .259 * sin(x * 371.) + .157 * sin(x * 697.)
			value = .49 * h * exp(-22. * t) + tone * exp(-52. * t)
		Sound.KICK:
			value = .917 * sin(x * 48. + 10. * (1. - exp(-83. * t))) * exp(-13.1 * t)
		Sound.CARD:
			var paper: float = sin(PI * t / .242)
			value = (n * .67 + h * .225) * paper * paper + .529 * h * exp(-91. * t)
		Sound.ZAP:
			var wave: float = x * (292. + t * 619.) + 3. * sin(19. * x)
			value = (sin(wave) * .477 + n * .249) * exp(-8. * t)
		Sound.THUD:
			var body: float = sin(x * 69. + 9.7 * (1. - exp(-81. * t)))
			value = .732 * exp(-16. * t) * body + 1.047 * n * exp(-28. * t)
		Sound.TICK:
			value = (.63 * sin(x * 1051.) + .233 * sin(x * 1731.) + h * .45) * exp(-68. * t)
	return value
