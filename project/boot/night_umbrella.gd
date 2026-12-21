class_name NightUmbrella
extends RefCounted
## Expand newest first so each enabled night inherits earlier defaults. Each earlier
## umbrella and each lane can be disabled independently for comparison.
const IMPLIES: Dictionary[String, String] = {
	"--n43": "--n42", "--n42": "--n41", "--n41": "--n40", "--n40": "--n39"
}

## Override the implicit profile for historical fixtures. Explicit profiles still win.
static var comparison: bool = false


static func expand(args: PackedStringArray) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray(args)
	var registry: FlagRegistry = FlagRegistry.shared()
	# Night 43 is opt-in and builds on the promoted night 42.
	if _given(out, "--n43") == "on" and _given(out, "--n42") == "":
		out += PackedStringArray(["--n42=on"])
	# Explicit earlier profiles keep their original defaults. Disabling only n42
	# leaves the promoted n41 profile active on a normal launch.
	var older: bool = _given(out, "--n40") != "" or _given(out, "--n39") != ""
	if _given(out, "--n42") == "" and registry.on("--n42", false, ""):
		var prior: bool = older or comparison or _given(out, "--n41") != ""
		out += PackedStringArray(["--n42=off" if prior else "--n42=on"])
	if _given(out, "--n41") == "" and _given(out, "--n42") != "on":
		var enabled: bool = registry.on("--n41", false, "") and not (older or comparison)
		out += PackedStringArray(["--n41=on" if enabled else "--n41=off"])
	for night: String in IMPLIES:
		var implied: String = IMPLIES[night]
		if _given(out, night) == "on" and _given(out, implied) == "":
			out += PackedStringArray([implied + "=on"])
	_set_lanes(out, registry, _given(out, "--n41"), "-n41")
	_set_lanes(out, registry, _given(out, "--n42"), "-n42")
	if _given(out, "--n43") != "":
		_set_lanes(out, registry, _given(out, "--n43"), "-n43")
	return out


## Materialize both arms so a new tape records even the implicit simulation choices.
static func _set_lanes(
	args: PackedStringArray, registry: FlagRegistry, mode: String, suffix: String
) -> void:
	for flag: String in registry.known():
		if not flag.ends_with(suffix) or registry.row(flag).kind not in ["arm", "experiment"]:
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
