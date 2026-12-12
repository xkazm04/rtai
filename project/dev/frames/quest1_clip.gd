extends SceneTree
## Clip recorder entry for the slice (boot/quest1.tscn). The work is in quest1_clip_rec.gd, loaded
## after the autoloads exist (a script compiled with the -s main script cannot see them).
## Needs a window (the headless display has no renderer); dev-only, never shipped.
## Usage: godot --path project --resolution 1920x1080 -s res://dev/frames/quest1_clip.gd
##   -- --out=<abs dir> [--ppm=32] [--stills=<tick,tick,...>] (stills only: no clip, no title)
##   [--still-lead=<ticks>] (n15 tools: steps drawn before each still, so the view is current;
##   default 120; 0 = the old jump: 6.3 % of t13708 hung on the stills list, now 1.1 %)
##   [--save=<abs file>] (the game writes its beat checkpoints there) [--view=<id>] (n8 street)
##   [--continue] (with --save: press Continue on the title, save the first frames, quit)
##   [--rigs] (rivet-arsenal: the quest drawn on the cast rigs, Quest1Game._dev_rigs)
##   [--cam=fight] (rivet-arsenal: the camera leans toward the cop Rivet fights, render only)
##   [--cam=dead] (n9-world: the camera leans toward the dead hostiles, render only)
##   [--ticks=<from>-<to>] (rivet-arsenal: clip only these ticks, e.g. Dock 9's 13600-13840)
##   [--quest-guns=off] (n7-ranged: the evening gun path, the before of the table guns)
##   [--weapon-fx=shapes] (n7-ranged it16: no weapon-art cells, e.g. the rifle's dashes: the before)
##   [--feel=off] (n7-ranged it26: no camera feel, HitFeel.feel_flag: the before of a feel row)
##   [--quest-blade=off|<id>] (n7-melee: no carried blade / another one)
##   [--blade=<from>-<to>] (n7-melee: the pad draws the blade on key 2 at <from>, closes and
##   swings at the bot's target, puts it away at <to>)
##   [--view=<id>] (n8-view: the view row ViewMode.shared reads, e.g. tilt70; default top)
##   [--rivet-walk=bob] [--rivet-height=<m>] (d9-rivet: CastFlags, the walk's before, his size)
##   [--quest-hit=off] (n15 combat: no drawn contractor stagger, StreetQuestHit: the before)
##   [--hud-weapon=off] (n17 rivet-strike: no bottom-right weapon slot, HudWeaponSlot: the before)

const KNOWN_FLAGS: PackedStringArray = [
	"--out",
	"--ppm",
	"--stills",
	"--still-lead",
	"--save",
	"--continue",
	"--ticks",
	"--blade",
]
const RECORDER: String = "res://dev/frames/quest1_clip_rec.gd"
const FLAG_TABLE: String = "res://data/tables/launch_flags.json"
const COUNTER: String = "res://tests/support/error_counter.gd"

## Counts engine/script errors during the capture; finish() exits 1 when there were any.
var _errors: Logger = null


func _initialize() -> void:
	var values: Dictionary[String, String] = {}
	var rows: PackedStringArray = _registry_flags()
	for arg: String in OS.get_cmdline_user_args():
		var flag: String = arg.get_slice("=", 0)
		if not KNOWN_FLAGS.has(flag) and not rows.has(flag):
			printerr("quest1_clip: unknown argument %s" % arg)
			quit(2)
			return
		values[flag] = arg.substr(flag.length() + 1)
	var out: String = values.get("--out", "")
	if out == "" or DirAccess.make_dir_recursive_absolute(out) != OK:
		printerr("quest1_clip: needs --out=<writable dir>")
		quit(2)
		return
	var counter: GDScript = load(COUNTER) as GDScript
	if counter != null and counter.can_instantiate():
		var made: Object = counter.new()
		if made is Logger:
			_errors = made
			OS.add_logger(_errors)
	var script: GDScript = load(RECORDER) as GDScript
	if script == null or not script.can_instantiate():
		printerr("quest1_clip: %s does not compile" % RECORDER)
		quit(1)
		return
	var rec: Node = script.new()
	rec.set("out_dir", out)
	_configure(rec, values)
	root.add_child(rec)


func _configure(rec: Node, values: Dictionary[String, String]) -> void:
	var ppm: String = values.get("--ppm", "32")
	rec.set("px_per_m", ppm.to_float())
	var stills: Array[int] = []
	var ticks: String = values.get("--stills", "")
	for t: String in ticks.split(",", false):
		stills.append(t.to_int())
	rec.set("stills", stills)
	if values.has("--still-lead"):
		rec.set("still_lead", values["--still-lead"].to_int())
	rec.set("save_path", values.get("--save", ""))
	rec.set("press_continue", values.has("--continue"))
	var cam: String = values.get("--cam", "")
	rec.set("fight_cam", cam == "fight" or cam == "dead")
	rec.set("dead_cam", cam == "dead")
	var window: String = values.get("--ticks", "")
	if window.contains("-"):
		var from: int = window.get_slice("-", 0).to_int()
		rec.set("tick_window", Vector2i(from, window.get_slice("-", 1).to_int()))
	var blade: String = values.get("--blade", "")
	if blade.contains("-"):
		var at: int = blade.get_slice("-", 0).to_int()
		rec.set("blade_ticks", Vector2i(at, blade.get_slice("-", 1).to_int()))


## Called by the recorder when it is done: 0, or 1 when any engine/script error was logged.
func finish() -> void:
	var count: int = 0
	if _errors != null:
		var n: Variant = _errors.call(&"count")
		count = n if n is int else 0
		OS.remove_logger(_errors)
	if count > 0:
		printerr("quest1_clip: %d engine/script error(s) during the capture" % count)
	quit(1 if count > 0 else 0)


## The registry's flags, read straight from the table: an -s main script compiles before the
## autoloads exist, so neither LaunchArgs nor FlagRegistry (it logs through Log) can be named here
## (n39 gfx: `film.mjs quest1` died on "Identifier not found: LaunchArgs" since wk 09 CH-01b).
static func _registry_flags() -> PackedStringArray:
	var out: PackedStringArray = []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FLAG_TABLE))
	if not parsed is Dictionary:
		return out
	var table: Dictionary = parsed
	var flags: Variant = table.get("flags", {})
	if not flags is Dictionary:
		return out
	var rows: Dictionary = flags
	for row: Variant in rows.values():
		if row is Dictionary:
			var d: Dictionary = row
			@warning_ignore("return_value_discarded")
			out.append(str(d.get("flag", "")))
	return out
