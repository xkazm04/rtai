extends Node
## n45 stop-turn (dev): the average bot's gauntlet, five seeds with a pistol and five with bare
## hands, in one engine. What is drawn of Rivet on every tick goes to <out>/<gun>_<seed>.tsv
## (StopLog), the state each fight ends in to <out>/hashes.txt. Counted by tools/art/rivet_stops.py.
## node tools/dev/run.mjs res://dev/rivet_motion/stop_count.tscn --stops=<folder>
##   [--gun=pistol|bare] [--ticks=3000]

const KNOWN_FLAGS: PackedStringArray = ["--stops", "--ticks", "--seeds", "--gun"]
const FIXED_FPS: int = 60
const FIGHT: GDScript = preload("res://dev/rivet_motion/stop_fight.gd")
const GUNS: Dictionary[String, String] = {"pistol": "weapon_pistol", "bare": ""}

var _hashes: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var out: String = args.text("--stops")
	var only: String = args.text("--gun")
	for gun: String in GUNS if only.is_empty() else {only: GUNS.get(only, "")}:
		for number: int in range(1, int(args.number("--seeds", 5.0)) + 1):
			var fight: Node = FIGHT.new()
			fight.set("case_seed", number)
			fight.set("case_gun", GUNS[gun])
			fight.set("max_ticks", int(args.number("--ticks", 3000.0)))
			fight.set("log_path", out.path_join("%s_%d.tsv" % [gun, number]))
			add_child(fight)
			var told: Array = await Signal(fight, &"over")
			var line: String = "%s %d tick %s hash %s" % [gun, number, told[0], told[1]]
			Log.info("stop_count", line)
			@warning_ignore("return_value_discarded")
			_hashes.append(line)
			fight.queue_free()
			await get_tree().process_frame
	var file: FileAccess = FileAccess.open(out.path_join("hashes%s.txt" % only), FileAccess.WRITE)
	var ok: bool = file != null and file.store_string("\n".join(_hashes) + "\n")
	get_tree().quit(0 if ok else 1)
