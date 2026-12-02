extends Control
## Area 06 stills (dev only, windowed): every new menu page (pause, confirm, results, the five
## options tabs, the title) on the cream backdrop at 1280x800, 1920x1080 and 2560x1080, as PNGs
## in `--out=<abs dir>`, then quits.
##   godot --path project --position 0,1440 res://dev/test_menu/menu_stills.tscn -- --out=<dir>

const KNOWN_FLAGS: PackedStringArray = ["--out"]
const SIZES: Array[Vector2i] = [Vector2i(1280, 800), Vector2i(1920, 1080), Vector2i(2560, 1080)]
const BACKDROP: Texture2D = preload("res://features/menus/art/d5/loading_rivet.png")
const RESULT: Dictionary = {
	"seed": 1,
	"wave_reached": 5,
	"death": {"wave": 5, "by": "war_cannon"},
	"picks": [{"taken": "ghost_tonnage"}, {"taken": "weapon_chainsaw"}],
	"waves": [{"seconds": 21.0}, {"seconds": 14.0}, {"seconds": 18.0}, {"seconds": 17.0}],
}

var _stack: MenuStack = MenuStack.new()
var _out: String = ""


func _ready() -> void:
	_out = ArenaArgs.parse(OS.get_cmdline_user_args()).text("--out", "")
	if _out == "":
		_out = OS.get_user_data_dir().path_join("menu_stills")
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(_out)
	var back: TextureRect = TextureRect.new()
	back.texture = BACKDROP
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	add_child(_stack)
	PlayerActions.shipped().install()  # the Controls tab lists the game's bindings
	_run.call_deferred()


func _run() -> void:
	var shots: int = 0
	for size: Vector2i in SIZES:
		get_window().size = size
		for name: String in pages():
			_stack.push(page(name))
			await get_tree().create_timer(0.3).timeout
			var file: String = _out.path_join("%s_%dx%d.png" % [name, size.x, size.y])
			if get_viewport().get_texture().get_image().save_png(file) == OK:
				shots += 1
			_stack.clear()
	Log.info("stills", "menu stills: %d PNGs in %s" % [shots, _out])
	get_tree().quit(0 if shots == SIZES.size() * pages().size() else 1)


func pages() -> PackedStringArray:
	var out: Array[String] = ["pause", "confirm", "results", "title"]
	for t: String in SettingsKeys.shipped().tabs:
		out.append("options_" + t)
	return PackedStringArray(out)


func page(name: String) -> MenuPage:
	match name:
		"pause":
			return PausePage.new(Loc.t(&"MENU__BACK_TO_TEST_MENU"))
		"confirm":
			return ConfirmPage.new(Loc.t(&"MENU__LEAVE_ASK"))
		"results":
			return ResultsPage.new(RESULT, Loc.t(&"MENU__MODE_SURVIVAL"))
		"title":
			return TitlePage.new(
				{"quest": "collect-call", "beat": "b3-toner-room", "playtime_s": 720.0}, true
			)
	var o: OptionsPage = OptionsPage.new(SettingsStore.shared())
	o.show_tab(SettingsKeys.shipped().tabs.find(name.trim_prefix("options_")))
	return o
