extends SceneTree
## Parity gate runner (NAT-06, TST-03): native CitySim vs the GDScript reference, then the same
## run under the n45 tidy traffic, the n45 free-spot, swing-back and city-spell rules, then with
## a planted mutation and with each of the last two on one side only, which must all be caught.
## Exits 0 only when the real runs are exact AND the planted ones fail; 2 when the native
## library is not loaded, or on an unknown argument.
## Usage: godot --headless --path project -s res://tests/parity/run_parity.gd
##        [-- --steps=1200 --out=<json path>]

const KNOWN_FLAGS: PackedStringArray = ["--steps", "--out"]


func _initialize() -> void:
	var steps: int = 1200
	var out: String = ""
	for arg: String in OS.get_cmdline_user_args():
		var flag: String = arg.get_slice("=", 0)
		if not KNOWN_FLAGS.has(flag):
			printerr("run_parity: unknown argument %s" % arg)
			quit(2)
			return
		var value: String = arg.substr(flag.length() + 1)
		steps = value.to_int() if flag == "--steps" else steps
		out = value if flag == "--out" else out
	quit(_run(steps, out))


func _run(steps: int, out: String) -> int:
	var native_script: GDScript = load("res://features/city/sim/city_sim_native.gd")
	var ref_script: GDScript = load("res://features/city/sim/city_sim_ref.gd")
	var parity_script: GDScript = load("res://tests/parity/city_parity.gd")
	if not ClassDB.class_exists(&"CitySim"):
		printerr("run_parity: native CitySim not loaded (build native/ first)")
		_write(out, {"error": "native library not loaded", "exact": false})
		return 2
	var real: Object = parity_script.new()
	var exact: bool = real.call("run", ref_script.new(), native_script.new(), steps, -1)
	var tidy: Object = parity_script.new()  # n45: the tidy traffic's own rules
	tidy.set("traffic", 1)
	var tidy_exact: bool = tidy.call("run", ref_script.new(), native_script.new(), steps, -1)
	var crews: Object = parity_script.new()  # n45: the free-spot rules over the tidy traffic
	crews.set("traffic", 1)
	crews.set("free_spot", 1)
	var crews_exact: bool = crews.call("run", ref_script.new(), native_script.new(), steps, -1)
	crews_exact = crews_exact and crews.get("got_out") > 0
	var planted: Object = parity_script.new()
	var caught: bool = not planted.call(
		"run", ref_script.new(), native_script.new(), steps, steps >> 1
	)
	var res: Dictionary = real.get("result")
	res["planted_mutation_caught"] = caught
	res["tidy_traffic_exact"] = tidy_exact
	res["free_spot_exact"] = crews_exact
	var scripts: Array[GDScript] = [ref_script, native_script, parity_script]
	var rules_ok: bool = _rule("swing_back", scripts, steps, res)
	rules_ok = _rule("city_spell", scripts, steps, res) and rules_ok
	res["free_spot_out_ticks"] = crews.get("got_out")
	var crews_res: Dictionary = crews.get("result")
	res["free_spot_first_mismatch_step"] = crews_res.get("first_mismatch_step", -1)
	var tidy_res: Dictionary = tidy.get("result")
	res["tidy_first_mismatch_step"] = tidy_res.get("first_mismatch_step", -1)
	var planted_res: Dictionary = planted.get("result")
	res["planted_first_mismatch_step"] = planted_res.get("first_mismatch_step", -1)
	printerr("run_parity: %s" % JSON.stringify(res))
	_write(out, res)
	return 0 if exact and tidy_exact and crews_exact and rules_ok and caught else 1


## An n45 rule (swing_back, city_spell): exact with it on both sides, a mismatch with it on one.
func _rule(name: String, scripts: Array[GDScript], steps: int, into: Dictionary) -> bool:
	var out: PackedInt32Array = PackedInt32Array()
	for sides: Vector2i in [Vector2i(1, 1), Vector2i(0, 1)]:
		var side: Object = scripts[2].new()
		side.set("traffic", 1)
		side.set(name, sides)
		side.call("run", scripts[0].new(), scripts[1].new(), steps, -1)
		var res: Dictionary = side.get("result")
		var step: int = res.get("first_mismatch_step", -1)
		out += PackedInt32Array([step])
	into[name + "_exact"] = out[0] < 0
	into[name + "_fault_caught"] = out[1] >= 0
	into[name + "_first_mismatch_steps"] = out
	return out[0] < 0 and out[1] >= 0


func _write(out: String, res: Dictionary) -> void:
	if out == "":
		return
	var f: FileAccess = FileAccess.open(out, FileAccess.WRITE)
	if f != null:
		var ok: bool = f.store_string(JSON.stringify(res, "  ", true))
		f.close()
		assert(ok)
