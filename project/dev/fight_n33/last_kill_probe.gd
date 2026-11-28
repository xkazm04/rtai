extends Node
## n33 fight 01a (dev only): how much of a wave's last death is played before the pick cards open.
## Drives the real gauntlet entry's _physics_process (manual picks, the bot, the shipped hold) for
## seeds 1..N and the first --waves wave ends. Run through node tools/dev/run.mjs
## res://dev/fight_n33/last_kill_probe.tscn -- --out=<abs path, no ext> [--pick-hold=<ticks>]
## [--seeds=10] [--waves=3] [--profile=average]. Writes <out>.json and <out>.md.

const KNOWN_FLAGS: PackedStringArray = ["--out", "--pick-hold", "--seeds", "--waves", "--profile"]
const BOT_PATH: String = "res://features/gauntlet/bot/gauntlet_bot.gd"
const Entry = preload("res://dev/gauntlet/gauntlet.gd")
const TICK_CAP: int = 36000


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var out: String = args.text("--out")
	var bad: bool = not args.values.keys().all(func(k: String) -> bool: return k in KNOWN_FLAGS)
	if bad or not out.is_absolute_path():
		printerr("last_kill_probe needs --out=<absolute path, no ext>")
		get_tree().quit(2)
		return
	var hold: int = int(args.number("--pick-hold", Entry.PICK_HOLD_TICKS))
	var waves: int = int(args.number("--waves", 3))
	var rows: Array[Dictionary] = []
	for seed_id: int in range(1, int(args.number("--seeds", 10)) + 1):
		var run: LastKillRun = LastKillRun.new()
		run.hold = hold
		run.view_parent = self
		rows.append_array(run.play(seed_id, StringName(args.text("--profile", "average")), waves))
		Log.info("fight-n33", "seed %d: %d wave ends" % [seed_id, rows.size()])
	var ok: bool = _write(out + ".json", JSON.stringify({"hold": hold, "ends": rows}, "  ", true))
	ok = ok and _write(out + ".md", LastKillTable.markdown(rows, hold))
	get_tree().quit(0 if ok else 1)


func _write(path: String, text: String) -> bool:
	if DirAccess.make_dir_recursive_absolute(path.get_base_dir()) != OK:
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	return file != null and file.store_string(text + "\n")
