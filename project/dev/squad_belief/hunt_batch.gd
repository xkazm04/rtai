extends Node
## n43 hunters: many gauge runs in one engine (the night shares three). `--hunt-batch=<abs json>`
## is a list of argument lists, one per run, each as hunt_gauge.tscn takes them. All of them are
## played in the first frame: a gauge asks for the end of the program when its run is over.

const KNOWN_FLAGS: PackedStringArray = ["--hunt-batch"]
const GAUGE: String = "res://dev/squad_belief/hunt_gauge.tscn"


func _ready() -> void:
	var path: String = ArenaArgs.parse().text("--hunt-batch")
	var rows: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if rows is not Array:
		Log.error("hunt", "no batch in %s" % path)
		get_tree().quit(2)
		return
	var gauge: PackedScene = load(GAUGE)
	var list: Array = rows
	for row: Array in list:
		var args: PackedStringArray = PackedStringArray(row)
		LaunchArgs.parse(args)
		TestModeLaunch.scene = GAUGE
		TestModeLaunch.flags = args
		var from: int = Time.get_ticks_msec()
		var run: Node = gauge.instantiate()
		add_child(run)
		run.queue_free()
		Log.info("hunt", "batch: %d ms %s" % [Time.get_ticks_msec() - from, " ".join(args)])
