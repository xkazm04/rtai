extends SceneTree
## n39 vehicles: the handling numbers of one car profile, headless, on a bare VehicleBody (no walls,
## no traffic): 0 to top speed, the braking distance, the full-lock turn radius and slip angle at
## three speeds, and a handbrake turn at 20 m/s (ticks to swing 90 degrees, the peak slip angle,
## the exit speed, how far the car carried, and the heading it ends on). Before | after is the
## same script with --cars=off | on. Writes <out>.json (gtai.car-numbers/1) when --out is given.
## Usage: godot --headless --path project -s res://dev/n39_vehicles/car_numbers.gd --
##   [--cars=off|on] [--preset=<id>] [--profile=sedan] [--out=<abs path without extension>]

const KNOWN_FLAGS: Array[String] = ["--cars", "--preset", "--profile", "--out"]


func _initialize() -> void:
	var a: ArenaArgs = ArenaArgs.parse()
	for flag: String in a.values:
		if not KNOWN_FLAGS.has(flag):
			printerr("car_numbers: unknown arg %s" % flag)
			quit(2)
			return
	# loaded at run time: the runner names classes that need the autoloads
	var run: GDScript = load("res://dev/n39_vehicles/car_numbers_run.gd")
	var doc: Dictionary = run.call(
		"measure", a.text("--cars", "off"), a.text("--preset", ""), a.text("--profile", "sedan")
	)
	var out: String = a.text("--out")
	if out != "":
		var f: FileAccess = FileAccess.open(out + ".json", FileAccess.WRITE)
		if f != null:
			@warning_ignore("return_value_discarded")
			f.store_string(JSON.stringify(doc, " ", true) + "\n")
			f.close()
	printerr("car_numbers: %s" % JSON.stringify(doc))
	quit(0)
