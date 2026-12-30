class_name NightUmbrella
extends RefCounted
## Expand newest first so each enabled night inherits earlier defaults. Each earlier
## umbrella and each lane can be disabled independently for comparison.
const IMPLIES: Dictionary[String, String] = {
	"--n45": "--n44",
	"--n44": "--n43",
	"--n43": "--n42",
	"--n42": "--n41",
	"--n41": "--n40",
	"--n40": "--n39",
}

## Kept by the owner but not shipped, a fallback, or unfinished art (n45: only the stand has the
## painted neck): only their own flag starts them.
const HELD: Array[String] = ["--light-n43", "--slide-n44", "--painted-neck-n45"]

## Override the implicit profile for historical fixtures. Explicit profiles still win.
static var comparison: bool = false


static func expand(args: PackedStringArray) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray(args)
	var registry: FlagRegistry = FlagRegistry.shared()
	# Explicit earlier profiles keep their original defaults. Disabling only the newest
	# night leaves the promoted one before it active on a normal launch.
	var older: bool = _given(out, "--n40") != "" or _given(out, "--n39") != ""
	var mends: bool = _unnamed(out)
	# Run 45 is opt-in and builds on the shipped day 44.
	if _given(out, "--n45") == "on" and _given(out, "--n44") == "":
		out += PackedStringArray(["--n44=on"])
	if _given(out, "--n44") == "" and registry.on("--n44", false, ""):
		var earlier: bool = older or comparison
		for night: String in ["--n43", "--n42", "--n41"]:
			earlier = earlier or _given(out, night) != ""
		out += PackedStringArray(["--n44=off" if earlier else "--n44=on"])
	if _given(out, "--n44") == "on" and _given(out, "--n43") == "":
		out += PackedStringArray(["--n43=on"])
	if _given(out, "--n43") == "" and registry.on("--n43", false, ""):
		var named: bool = _given(out, "--n42") != "" or _given(out, "--n41") != ""
		out += PackedStringArray(["--n43=off" if older or comparison or named else "--n43=on"])
	if _given(out, "--n43") == "on" and _given(out, "--n42") == "":
		out += PackedStringArray(["--n42=on"])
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
	_set_lanes(out, registry, _given(out, "--n43"), "-n43")
	_set_lanes(out, registry, _given(out, "--n44"), "-n44")
	if _given(out, "--n45") != "":
		_set_lanes(out, registry, _given(out, "--n45"), "-n45")
	_set_lanes(out, registry, "on" if mends else "off", "-n45", ["arm"])
	return out


## No night is named: the launch is the shipped game, with the mends of run 45 that are arms.
static func _unnamed(args: PackedStringArray) -> bool:
	for night: String in IMPLIES:
		if _given(args, IMPLIES[night]) != "":
			return false
	return not comparison


## Materialize both arms so a new tape records even the implicit simulation choices.
static func _set_lanes(
	args: PackedStringArray,
	registry: FlagRegistry,
	mode: String,
	suffix: String,
	kinds: Array[String] = ["arm", "experiment"]
) -> void:
	for flag: String in registry.known():
		if not flag.ends_with(suffix) or registry.row(flag).kind not in kinds:
			continue
		if _given(args, flag) == "":
			@warning_ignore("return_value_discarded")
			args.append(flag + "=" + ("off" if flag in HELD else mode))


## "" when `flag` is absent, "on" for the bare flag, else its value.
static func _given(args: PackedStringArray, flag: String) -> String:
	for i: int in range(args.size() - 1, -1, -1):
		var arg: String = args[i]
		if arg == flag:
			return "on"
		if arg.begins_with(flag + "="):
			return arg.substr(flag.length() + 1)
	return ""
