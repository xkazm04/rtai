class_name Quest1ControlsText
extends RefCounted
## Quest 1's title and pause cards use the same translated controls and device glyphs.

const LEGACY: String = (
	"WASD / arrows move    mouse aims    left click fires\n"
	+ "[melee] / right click: electroshock    E: use (phones, hiding, allies, torch)\n"
	+ "[car]: car    Esc: pause    Gamepad: sticks, RT fire, A use, X shock"
)
const LEGACY_PAD: String = (
	"[move] move    [aim] aims    [fire] fires\n"
	+ "[melee]: electroshock    [use]: use (phones, hiding, allies, torch)    [pause]: pause"
)
const WHEEL: String = (
	"WASD / arrows move    mouse aims    Left mouse: swing or fire    Right mouse: guard\n"
	+ "Mouse wheel: change weapon    [melee]: quick claw    "
	+ "E: use (phones, hiding, allies, torch)    Esc: pause\n"
	+ "Gamepad: left stick move, right stick aim, RT swing or fire, LT guard\n"
	+ "Back change weapon, X quick claw, A use"
)
const WHEEL_PAD: String = (
	"[move] move    [aim] aims    [fire]: swing or fire\n"
	+ "[guard]: guard    [weapon_next]: change weapon    [melee]: quick claw\n"
	+ "[use]: use (phones, hiding, allies, torch)    [pause]: pause"
)


static func source(glyphs: bool, wheel: bool = ControlsMode.wheel()) -> String:
	var english: String = _template(glyphs, wheel)
	return english if glyphs else ObjectiveHint.with_keys(english, false)


static func resolve(text: QuestText) -> String:
	var pad: bool = DeviceProfile.shared().is_handheld()
	var glyphs: bool = PadGlyphArt.active()
	var wheel: bool = ControlsMode.wheel()
	var key: StringName = &"SLICE__CONTROLS_PAD" if glyphs else &"SLICE__CONTROLS"
	if wheel:
		key = &"SLICE__CONTROLS_WHEEL_PAD" if glyphs else &"SLICE__CONTROLS_WHEEL"
	var prompt: String = text.resolve(key, _template(glyphs, wheel))
	if not glyphs:
		return ObjectiveHint.with_keys(prompt, false)
	if wheel:
		var guard: String = (
			ObjectiveHint.pad_name(&"guard") if pad else ObjectiveHint.key_name(&"guard")
		)
		var cycle: String = (
			"[%s]" % ObjectiveHint.pad_name(&"weapon_next")
			if pad
			else text.resolve(&"SLICE__MOUSE_WHEEL", "Mouse wheel")
		)
		prompt = prompt.replace("[guard]", "[%s]" % guard).replace("[weapon_next]", cycle)
	return ObjectiveHint.with_keys(prompt, pad)


static func _template(glyphs: bool, wheel: bool) -> String:
	if glyphs:
		return WHEEL_PAD if wheel else LEGACY_PAD
	return WHEEL if wheel else LEGACY


## The line as a node for the card: a Label, or on a handheld row the drawn pad glyphs.
static func line_node(text: String) -> Control:
	if not PadGlyphArt.active():
		var l: Label = Label.new()
		l.text = text
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override(&"font_size", 20)
		l.add_theme_color_override(&"font_color", Ink.INK)
		return l
	var r: RichTextLabel = RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_OFF
	r.add_theme_font_size_override(&"normal_font_size", 20)
	r.add_theme_color_override(&"default_color", Ink.INK)
	r.text = "[center]%s[/center]" % PadGlyphArt.bbcode(text, 30)
	return r
