extends SceneTree
## w07 VC-10 drive course (dev tool, dev/ is not exported): VehicleAutopilot drives a sedan
## through VehicleService on DriveCourseWorld: one clockwise lap around a 2 x 2-block square (four
## junction turns, the north-east one entered fast, a slalom between two parked cars on the south
## street), then a sweep of single right turns at entry speeds 8..20 m/s without the handbrake.
## Writes <out>.json (gtai.drive-course/1): lap ticks, wall contacts, hp lost, handbrake ticks,
## junction entry speeds, max slip, and the highest clean entry (no contact, turn completed).
## Usage: godot --headless --path project -s res://dev/sim/drive_course.gd -- --out=<abs path
## without extension> [--arm=<label>] [--preset=shipped|tight|loose] [--steer=car|screen]

const KNOWN_FLAGS: Array[String] = ["--out", "--arm", "--preset", "--steer"]
const LAP_LIMIT: int = 120 * SimClock.TICK_RATE
const SWEEP_TICKS: int = 8 * SimClock.TICK_RATE
const PROFILE: StringName = &"sedan"


func _initialize() -> void:
	var a: ArenaArgs = ArenaArgs.parse()
	for flag: String in a.values:
		if not KNOWN_FLAGS.has(flag):
			printerr("drive_course: unknown arg %s" % flag)
			quit(2)
			return
	if a.text("--out") == "":
		printerr("drive_course: --out=<path without extension> is required")
		quit(2)
		return
	# loaded at run time: the runner names World, which needs the autoloads this script compiles before
	var run: GDScript = load("res://dev/sim/drive_course_run.gd")
	run.call("configure", a.text("--preset", "shipped"), a.text("--steer", "car"))
	var doc: Dictionary = {
		"schema": "gtai.drive-course/1",
		"arm": a.text("--arm", "shipped-car"),
		"profile": str(PROFILE),
		"preset": a.text("--preset", "shipped"),
		"steer": a.text("--steer", "car"),
		"lap": run.call("lap", PROFILE, LAP_LIMIT),
		"sweep": run.call("sweep", PROFILE, SWEEP_TICKS),
	}
	var out: String = a.text("--out")
	var f: FileAccess = FileAccess.open(out + ".json", FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(doc, " ", true) + "\n")
	if f != null:
		f.close()
	printerr("drive_course: %s" % JSON.stringify(doc))
	quit(0 if ok else 1)
