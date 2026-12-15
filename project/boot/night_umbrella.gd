class_name NightUmbrella
extends RefCounted
## Expand newest first so n41 also inherits n40's n39 defaults. Each earlier
## umbrella and each lane can be disabled independently for comparison.
const IMPLIES: Dictionary[String, String] = {"--n41": "--n40", "--n40": "--n39"}


static func expand(args: PackedStringArray) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray(args)
	for night: String in IMPLIES:
		var implied: String = IMPLIES[night]
		if _given(out, night) == "on" and _given(out, implied) == "":
			out += PackedStringArray([implied + "=on"])
	if _given(out, "--n41") == "on":
		_enable_lanes(out, FlagRegistry.shared())
	return out


## Limit the umbrella to live experiments. Never imply a dev, setting or capture flag.
static func _enable_lanes(args: PackedStringArray, registry: FlagRegistry) -> void:
	for flag: String in registry.known():
		if not flag.ends_with("-n41") or registry.row(flag).kind != "experiment":
			continue
		if _given(args, flag) == "":
			@warning_ignore("return_value_discarded")
			args.append(flag + "=on")


## "" when `flag` is absent, "on" for the bare flag, else its value.
static func _given(args: PackedStringArray, flag: String) -> String:
	for i: int in range(args.size() - 1, -1, -1):
		var arg: String = args[i]
		if arg == flag:
			return "on"
		if arg.begins_with(flag + "="):
			return arg.substr(flag.length() + 1)
	return ""
