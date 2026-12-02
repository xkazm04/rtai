extends Node
## PF-03: the `windows-perf` export's main scene. A release template refuses a scene argument
## (docs/decisions.md DEVIATION EXP-04 windows-bench), so
## `--open=<arena|street|survival|range|quest1>` picks the fight to measure; the opened scene
## reads the same command line (its own flags,
## --frames, --spans, --warm-kills), so nothing is handed over but the scene. `--open` is a registry
## row, so the opened entry accepts it.

const SCENES: Dictionary[String, String] = {
	"arena": "res://dev/arena/arena.tscn",
	"street": "res://dev/gauntlet/gauntlet.tscn",
	"survival": "res://dev/survival/survival.tscn",
	"range": "res://dev/range/range.tscn",
	"quest1": "res://boot/quest1.tscn",
}


## The scene `--open` names ("" when it names none).
static func scene_of(open: String) -> String:
	return SCENES.get(open, "")


func _ready() -> void:
	var open: String = ArenaArgs.parse().text("--open", "arena")
	var path: String = scene_of(open)
	if path.is_empty():
		Log.error("perf", "--open=%s: one of %s" % [open, ", ".join(SCENES.keys())])
		get_tree().quit(2)
		return
	Log.info("perf", "perf entry opens %s (%s)" % [open, path])
	get_tree().change_scene_to_file.call_deferred(path)
