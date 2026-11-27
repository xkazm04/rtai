extends Node
## n32 ghost call 03 (dev only): does Dent's drop deploy open a path? Headless, one process for
## every case. Run through node tools/dev/run.mjs res://dev/ghost_n32/dent_path.tscn --
## --out=<abs path, no ext> [--label=main] [--seeds=10] [--foes=patrol_cop,riot_cop,swat,robot_thug]
## Each foe kind is one group of cases: patrol_cop is the brief's bar (1 hp, a jab kills it);
## the others are the kinds a 1 hp jab may not kill (robot_thug 6 hp), so they measure the shove.
## Writes <out>.json (gtai.ghost-n32-dent-path/1, per case: clear_k, left, dead, damage dealt,
## the scripted walk's contacts and damage taken) + <out>.md (the table and the bars).

const KNOWN_FLAGS: PackedStringArray = ["--out", "--label", "--seeds", "--foes"]


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var out: String = args.text("--out")
	var unknown: bool = not args.values.keys().all(func(k: String) -> bool: return k in KNOWN_FLAGS)
	if unknown or not out.is_absolute_path():
		printerr("dent_path needs --out=<absolute path, no ext> [--label=main] [--seeds=10]")
		get_tree().quit(2)
		return
	var attacks: GhostAttacks = GhostAttacks.shipped()
	var dent: Dictionary = attacks.block(DentStage.GHOST).duplicate()
	@warning_ignore("return_value_discarded")
	dent.erase("doc")
	var report: Dictionary = {
		"schema": "gtai.ghost-n32-dent-path/1",
		"label": args.text("--label", "run"),
		"lane_half_m": DentPathCase.LANE_HALF_M,
		"window_ticks": DentPathCase.WINDOW,
		"dent": dent,
		"deploy_dent": _row(attacks.deploy[DentStage.GHOST]),
		"groups": {},
	}
	var groups: Dictionary = report.groups
	for kind: String in args.text("--foes", "patrol_cop,riot_cop,swat,robot_thug").split(
		",", false
	):
		var cases: Array = []
		for seed_id: int in range(1, int(args.number("--seeds", 10)) + 1):
			var case: DentPathCase = DentPathCase.new(seed_id, StringName(kind))
			var row: Dictionary = case.stand()
			row.merge(case.walk())
			cases.append(row)
			Log.info("dent-path", "%s case %d: %s" % [kind, seed_id, JSON.stringify(row)])
		groups[kind] = {"cases": cases, "summary": DentPathTable.summary(cases)}
	var ok: bool = _write(out + ".json", JSON.stringify(report, "  ", true) + "\n")
	ok = ok and _write(out + ".md", DentPathTable.markdown(report))
	get_tree().quit(0 if ok else 1)


static func _row(row: GhostAttacks.DeployRow) -> Dictionary:
	var out: Dictionary = {"ram_half_m": row.ram_half_m, "charge_ticks": row.charge_ticks}
	for key: String in ["shove_dir", "shove_m", "stagger_ticks"]:
		if key in row:
			out[key] = row.get(key)
	return out


func _write(path: String, text: String) -> bool:
	if DirAccess.make_dir_recursive_absolute(path.get_base_dir()) != OK:
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	return file != null and file.store_string(text)
