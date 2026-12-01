class_name GlyphPolicy
extends RefCounted
## The prompt glyph policy (UX-07, STM-09), the `input_glyphs` setting:
## - legacy (the before): today's rule, drawn pad glyphs on handheld rows only, a session's own
##   pad_last for which labels a prompt names;
## - auto: every row follows InputDevice (the last-used device, 0.5 s hold): the pad set while a
##   pad is in hand, the keyboard set while keys or the mouse are, never a keyboard glyph while
##   the pad is active.


static func auto() -> bool:
	return SettingsStore.shared().s(&"input_glyphs") == "auto"


## Whether a prompt names pad buttons: InputDevice under auto, else the caller's own flag.
static func pad_prompts(legacy_pad_last: bool) -> bool:
	return InputDevice.shared().pad if auto() else legacy_pad_last


## The glyph set to draw (GlyphCells.PAD / KB, or &"" for bracketed text) given the legacy pick.
static func glyph_set(legacy: StringName) -> StringName:
	if not auto():
		return legacy
	return GlyphCells.PAD if InputDevice.shared().pad else GlyphCells.KB
