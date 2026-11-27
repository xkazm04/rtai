extends SceneTree
## n32 foes b6: enemy melee strike geometry against a sidestepping / straight-on Rivet.
## node tools/dev/run.mjs foe_sidestep --out=<absolute.json> [--foes=riot_cop,robot_thug] [--step=3]
## [--widths=baton:<m>,claw:<m>] forces hit_half_width_m on those rows (0 = the legacy test).

const KNOWN_FLAGS: PackedStringArray = ["--out", "--foes", "--step", "--widths"]
const SIDE_SPEEDS: Array[float] = [3.0, 5.0, 6.75]
const ON_SPEEDS: Array[float] = [0.0, 3.0]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var path: String = args.text("--out")
	var known: bool = args.values.keys().all(func(key: String) -> bool: return key in KNOWN_FLAGS)
	if not known or not path.is_absolute_path():
		printerr("foe_sidestep needs --out=<absolute.json> [--foes=a,b] [--step=<ticks>]")
		quit(2)
		return
	var runner: Object = (load("res://dev/foes_n32/foe_sidestep_trial.gd") as GDScript).new()
	var ids: PackedStringArray = args.text("--foes", "riot_cop,robot_thug").split(",", false)
	var step: int = maxi(1, args.text("--step", "3").to_int())
	for pair: String in args.text("--widths").split(",", false):
		runner.get("widths")[pair.get_slice(":", 0)] = pair.get_slice(":", 1).to_float()
	var foes: Array[Dictionary] = []
	for id: String in ids:
		foes.append(_foe(runner, StringName(id), step))
	var out: Dictionary = {
		"schema": "gtai.foe-sidestep/1",
		"tick_hz": 60,
		"step_ticks": step,
		"rivet_radius_m": runner.call("rivet_radius"),
		"foes": foes
	}
	var dir_error: Error = DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE) if dir_error == OK else null
	if file == null or not file.store_string(JSON.stringify(out, "  ", true) + "\n"):
		printerr("foe_sidestep: could not write ", path)
		quit(1)
		return
	file.close()
	quit(0)


func _foe(runner: Object, id: StringName, step: int) -> Dictionary:
	var out: Dictionary = runner.call("geometry", id)
	var tell: int = out["telegraph_ticks"]
	var trials: Array[Dictionary] = []
	for mode: String in ["side", "straight_on"]:
		var speeds: Array[float] = SIDE_SPEEDS if mode == "side" else ON_SPEEDS
		for speed: float in speeds:
			for delay: int in range(0, tell + 1, step):
				var row: Dictionary = runner.call("run", id, delay, speed, mode)
				row["mode"] = mode
				row["speed_mps"] = speed
				row["delay"] = delay
				trials.append(row)
	out["trials"] = trials
	return out
