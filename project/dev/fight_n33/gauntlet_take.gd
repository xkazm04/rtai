extends Node
## n33 fight 01b (dev only): the real gauntlet entry at a 1920x1080 window with a chosen px/m,
## for the Movie Maker takes of tools/fight_n33/gauntlet_take.mjs (the gauntlet never sizes it).
## px/m comes from env GTAI_TAKE_PPM (gauntlet.gd rejects unknown flags). Every flag (--seed, --bot,
## --pick-view, --pick-hold ...) goes on to gauntlet.gd.

const PPM_ENV: String = "GTAI_TAKE_PPM"
const Entry = preload("res://dev/gauntlet/gauntlet.gd")


func _ready() -> void:
	var entry: Node = Entry.new()
	var ppm: float = 32.0
	if OS.has_environment(PPM_ENV):
		ppm = float(OS.get_environment(PPM_ENV))
	entry.set("camera_ppm", ppm)
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	get_window().size = Vector2i(1920, 1080)
	add_child(entry)
