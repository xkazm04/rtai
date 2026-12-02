extends GutTest
## UX-14: subtitle_size=large scales the subtitle's fitting sizes by 1.25 and still fits the box;
## the damage numbers' floor is 13 px on the desktop row and 16 px on handheld rows.


func after_each() -> void:
	SettingsStore.shared().override(&"subtitle_size", "normal")


func test_large_subtitles_scale_and_fit() -> void:
	var font: Font = ThemeDB.fallback_font
	var words: String = "Patch: the line is open. Walk to the dock and keep your head down."
	assert_eq(HudDialogue.fit_size(font, words, 900.0, 1000.0), 30)
	SettingsStore.shared().override(&"subtitle_size", "large")
	assert_eq(HudDialogue.fit_size(font, words, 900.0, 1000.0), 38)
	var room: float = HudDialogue.BOX_H - HudDialogue.WORDS_TOP
	var size: int = HudDialogue.fit_size(font, words, 900.0, room)
	var h: float = font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, 900.0, size).y
	assert_lte(h, room, "large still fits the box")


func test_number_floor_per_row() -> void:
	var want: float = (
		DamageNumberFeed.COMPACT_MIN_PX
		if DeviceProfile.shared().is_handheld()
		else DamageNumberFeed.MIN_PX
	)
	assert_eq(DamageNumberFeed.min_px(), want)
	assert_gte(DamageNumberFeed.font_px(0.01, TypeHint.POOR, false), want)
