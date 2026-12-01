class_name FooterHints
extends Label
## A page's footer (UX-01): "[A] Select   [B] Back" with the labels of the device in hand
## (ActionLabels; GlyphPolicy / InputDevice under input_glyphs=auto, else keys unless a handheld
## row), refreshed when the device switches.


func _init() -> void:
	add_theme_font_size_override(&"font_size", UiTheme.SMALL_PX)
	add_theme_color_override(&"font_color", Color(UiTheme.PAPER, 0.8))
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	refresh()
	@warning_ignore("return_value_discarded")
	InputDevice.shared().changed.connect(func(_pad: bool) -> void: refresh())


func refresh() -> void:
	text = line(GlyphPolicy.pad_prompts(DeviceProfile.shared().is_handheld()))


static func line(pad: bool) -> String:
	var select: String = ActionLabels.name_of(&"ui_accept", pad)
	var back: String = ActionLabels.name_of(&"ui_cancel", pad)
	return "[%s] %s   [%s] %s" % [select, Loc.t(&"MENU__SELECT"), back, Loc.t(&"MENU__BACK")]
