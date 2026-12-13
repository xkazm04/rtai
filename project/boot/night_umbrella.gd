class_name NightUmbrella
extends RefCounted
## A night's umbrella flag also turns on the shipped nights it builds on: `--n40=on` means
## `--n39=on` too, unless `--n39` is given (an explicit `--n39=off` wins).

const IMPLIES: Dictionary[String, String] = {"--n40": "--n39"}


static func expand(args: PackedStringArray) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray(args)
	for night: String in IMPLIES:
		var implied: String = IMPLIES[night]
		if _given(out, night) == "on" and _given(out, implied) == "":
			out += PackedStringArray([implied + "=on"])
	return out


## "" when `flag` is absent, "on" for the bare flag, else its value.
static func _given(args: PackedStringArray, flag: String) -> String:
	for arg: String in args:
		if arg == flag:
			return "on"
		if arg.begins_with(flag + "="):
			return arg.substr(flag.length() + 1)
	return ""
