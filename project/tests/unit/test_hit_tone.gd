extends GutTest
## n36 hudfx: Rivet's red hit tone (HitTone): the peak by the share of hp lost, the rise and fade,
## a small hit never dims a big one, the vignette clear in the middle and blood red at the corners.


func test_red_tone_peaks_by_share_and_fades() -> void:
	assert_almost_eq(HitTone.peak_of(1.0, 100.0), 0.235, 1e-5)
	assert_almost_eq(HitTone.peak_of(10.0, 100.0), 0.37, 1e-5)
	assert_almost_eq(HitTone.peak_of(80.0, 100.0), HitTone.MAX_PEAK, 1e-5, "capped")
	assert_almost_eq(HitTone.alpha_at(0.3, 0), 0.1, 1e-5, "rises")
	assert_almost_eq(HitTone.alpha_at(0.3, HitTone.RISE_TICKS), 0.3, 1e-5, "peak")
	assert_eq(HitTone.alpha_at(0.3, HitTone.RISE_TICKS + HitTone.FADE_TICKS), 0.0, "gone")
	assert_eq(HitTone.alpha_at(0.3, -1), 0.0)
	var span_s: float = (HitTone.RISE_TICKS + HitTone.FADE_TICKS) * SimClock.TICK_DT
	assert_almost_eq(span_s, 0.383, 0.01, "about 0.35 s")
	var tone: HitTone = HitTone.new()
	var now: Array[int] = [100]
	tone.tick_of = func() -> int: return now[0]
	tone.hit(80.0, 100.0)
	now[0] = 103
	var fading: float = HitTone.alpha_at(tone.peak, 3)
	assert_almost_eq(fading, 0.55 * 400.0 / 441.0, 1e-5, "a tick into the fade")
	tone.hit(1.0, 100.0)
	assert_almost_eq(tone.peak, fading, 1e-5, "a small hit never dims a big one")
	assert_almost_eq(
		HitTone.alpha_at(0.3, HitTone.RISE_TICKS + 7), 0.3 * 4.0 / 9.0, 1e-5, "a third out"
	)
	tone.free()


func test_vignette_is_clear_in_the_middle_and_red_at_the_corners() -> void:
	var tex: GradientTexture2D = HitTone.vignette()
	assert_eq(tex.fill, GradientTexture2D.FILL_RADIAL)
	assert_eq(tex.fill_from, Vector2(0.5, 0.5))
	assert_eq(tex.fill_to, Vector2(1.0, 1.0))
	var g: Gradient = tex.gradient
	assert_eq(g.sample(0.0).a, 0.0, "the middle stays clear")
	assert_eq(g.sample(HitTone.CLEAR_K).a, 0.0, "up to CLEAR_K")
	assert_eq(g.sample(1.0), HitTone.RED, "the corners are the blood red")
	assert_almost_eq(g.sample(0.82).a, 0.55, 1e-4)
	var tone: HitTone = HitTone.new()
	assert_eq(tone.modulate.a, 0.0, "starts unseen")
	assert_eq(tone.mouse_filter, Control.MOUSE_FILTER_IGNORE, "never eats a click")
	var now: Array[int] = [10]
	tone.tick_of = func() -> int: return now[0]
	tone.hit(10.0, 100.0)
	now[0] = 10 + HitTone.RISE_TICKS
	tone._process(0.0)
	assert_almost_eq(tone.modulate.a, 0.37, 1e-5, "the peak shows on the screen")
	tone.free()
