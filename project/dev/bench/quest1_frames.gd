extends SceneTree
## Frame time of the slice on the city (dev-only, never shipped): boot/quest1.tscn in a window,
## vsync off, quest 1 fast-forwarded to `--from` by the scripted pad (default 5800: the Toner Room
## dialogue; Dock 9 is near 13000, handheld n9), then `--frames` one-tick frames, each frame's wall
## time recorded. Writes p50/p95/p99/max + wall_ms to `--out` (`ab.mjs` preset quest1).
## Usage: godot --rendering-driver d3d12 --path project --resolution 1920x1080
##   -s res://dev/bench/quest1_frames.gd -- --out=<f> [--from=5800] [--frames=1200] [--view=<id>]

const KNOWN_FLAGS: PackedStringArray = ["--out", "--from"]
const BODY: String = "res://dev/bench/quest1_frames_run.gd"


func _initialize() -> void:
	var values: Dictionary[String, String] = {}
	for arg: String in OS.get_cmdline_user_args():
		var flag: String = arg.get_slice("=", 0)
		if not KNOWN_FLAGS.has(flag) and not DevFlagRows.is_known(flag):
			printerr("quest1_frames: unknown argument %s" % arg)
			quit(2)
			return
		values[flag] = arg.substr(flag.length() + 1)
	if values.get("--out", "") == "":
		printerr("quest1_frames: needs --out=<file.json>")
		quit(2)
		return
	var script: GDScript = load(BODY) as GDScript
	if script == null or not script.can_instantiate():
		printerr("quest1_frames: %s does not compile" % BODY)
		quit(1)
		return
	var run: Node = script.new()
	run.set("out_path", values["--out"])
	var from: String = values.get("--from", "5800")
	var count: String = values.get("--frames", "1200")
	run.set("from_tick", from.to_int())
	run.set("frames", count.to_int())
	root.add_child(run)
