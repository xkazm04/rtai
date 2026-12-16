class_name NightUmbrella
extends RefCounted
## Expand newest first so n41 also inherits n40's n39 defaults. Each earlier
## umbrella and each lane can be disabled independently for comparison.
const IMPLIES: Dictionary[String, String] = {"--n41": "--n40", "--n40": "--n39"}

## Override the implicit profile for historical fixtures. Explicit profiles still win.
static var comparison: bool = false


static func expand(args: PackedStringArray) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray(args)
	var registry: FlagRegistry = FlagRegistry.shared()
	# An explicit older profile remains a reproducible comparison.
	if _given(out, "--n41") == "" and registry.on("--n41", false, ""):
		var older: bool = _given(out, "--n40") != "" or _given(out, "--n39") != ""
		out += PackedStringArray(["--n41=off" if older or comparison else "--n41=on"])
	for night: String in IMPLIES:
		var implied: String = IMPLIES[night]
		if _given(out, night) == "on" and _given(out, implied) == "":
			out += PackedStringArray([implied + "=on"])
	_set_lanes(out, registry, _given(out, "--n41"))
	return out


## Materialize both arms so a new tape records even the implicit simulation choices.
static func _set_lanes(args: PackedStringArray, registry: FlagRegistry, mode: String) -> void:
	for flag: String in registry.known():
		if not flag.ends_with("-n41") or registry.row(flag).kind not in ["arm", "experiment"]:
			continue
		if _given(args, flag) == "":
			@warning_ignore("return_value_discarded")
			args.append(flag + "=" + mode)


## "" when `flag` is absent, "on" for the bare flag, else its value.
static func _given(args: PackedStringArray, flag: String) -> String:
	for i: int in range(args.size() - 1, -1, -1):
		var arg: String = args[i]
		if arg == flag:
			return "on"
		if arg.begins_with(flag + "="):
			return arg.substr(flag.length() + 1)
	return ""
