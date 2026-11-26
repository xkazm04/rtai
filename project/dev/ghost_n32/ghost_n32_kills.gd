extends Node
## n32 ghost call 01 (dev only): which death every kill plays in the gauntlet street, all four
## ghosts deployable. Run through node tools/dev/run.mjs
## res://dev/ghost_n32/ghost_n32_kills.tscn -- --out=<abs path, no ext> [--label=main]
## [--seeds=10] [--waves=6] [--ticks=36000] [--profile=average] [--fit=relaxed|shipped]
## Writes <out>.json (gtai.ghost-n32-kills/1: every kill's weapon, kind and played row) + <out>.md.

const KNOWN_FLAGS: PackedStringArray = [
	"--out", "--label", "--seeds", "--waves", "--ticks", "--profile", "--fit"
]


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var out: String = args.text("--out")
	var unknown: bool = not args.values.keys().all(func(k: String) -> bool: return k in KNOWN_FLAGS)
	var fit: String = args.text("--fit", "relaxed")
	if unknown or not out.is_absolute_path() or fit not in ["relaxed", "shipped"]:
		printerr("ghost_n32_kills needs --out=<absolute path, no ext> [--fit=relaxed|shipped]")
		get_tree().quit(2)
		return
	var started: int = Time.get_ticks_msec()
	var recorder: GhostN32KillLog = GhostN32KillLog.new()
	recorder.fit = StringName(fit)
	var report: Dictionary = {
		"schema": "gtai.ghost-n32-kills/1",
		"label": args.text("--label", "run"),
		"profile": args.text("--profile", "average"),
		"waves": int(args.number("--waves", 6)),
		"tick_cap": int(args.number("--ticks", 36000)),
		"fit": fit,
		"tick_hz": SimClock.TICK_RATE,
		"rows": [],
	}
	var seeds: int = int(args.number("--seeds", 10))
	var profile: StringName = StringName(args.text("--profile", "average"))
	var waves: int = report.waves
	var cap: int = report.tick_cap
	var rows: Array = report.rows
	for seed_id: int in range(1, seeds + 1):
		var row: Dictionary = recorder.run_seed(seed_id, profile, waves, cap)
		rows.append(row)
		var kills: Array = row.get("kills", [])
		Log.info(
			"ghost-n32", "seed %d: %d kills, wave %d" % [seed_id, kills.size(), row.get("wave", 0)]
		)
	report.seeds_run = seeds
	report.totals = GhostN32KillTable.fold(rows)
	report.wall_s = (Time.get_ticks_msec() - started) / 1000.0
	var ok: bool = _write(out + ".json", JSON.stringify(report, "  ", true) + "\n")
	ok = ok and _write(out + ".md", GhostN32KillTable.markdown(report))
	get_tree().quit(0 if ok else 1)


func _write(path: String, text: String) -> bool:
	if DirAccess.make_dir_recursive_absolute(path.get_base_dir()) != OK:
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	return file != null and file.store_string(text)
