extends GutTest
## UX-07: input_glyphs=legacy keeps today's prompts; auto follows the device in hand on every row
## (the pad set with a pad, the keyboard set with keys, never a kb glyph while the pad is active).

var _pad_before: bool = false


func before_each() -> void:
	_pad_before = InputDevice.shared().pad


func after_each() -> void:
	InputDevice.shared().pad = _pad_before
	SettingsStore.shared().override(&"input_glyphs", "legacy")


func test_legacy_keeps_the_sessions_flag_and_the_row_set() -> void:
	SettingsStore.shared().override(&"input_glyphs", "legacy")
	InputDevice.shared().pad = true
	assert_false(GlyphPolicy.pad_prompts(false))
	assert_eq(GlyphPolicy.glyph_set(&""), &"")
	var live: LiveInput = LiveInput.new(PlayerActions.shipped())
	live.pad_last = false
	assert_false(live.pad_last)


func test_auto_follows_the_device_in_hand() -> void:
	SettingsStore.shared().override(&"input_glyphs", "auto")
	InputDevice.shared().pad = true
	assert_true(GlyphPolicy.pad_prompts(false))
	assert_eq(GlyphPolicy.glyph_set(&""), GlyphCells.PAD)
	assert_eq(PadGlyphArt.glyph_set(), GlyphCells.PAD, "no kb glyph while the pad is active")
	var live: LiveInput = LiveInput.new(PlayerActions.shipped())
	live.pad_last = false
	assert_true(live.pad_last, "the session's prompts follow the app-wide device")
	InputDevice.shared().pad = false
	assert_eq(PadGlyphArt.glyph_set(), GlyphCells.KB)
	assert_false(live.pad_last)
