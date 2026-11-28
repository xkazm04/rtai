extends "res://dev/gauntlet/gauntlet.gd"
## Movie Maker forwards product switches to their readers. The gauntlet validates its own options.


func _invalid_arg(args: ArenaArgs) -> String:
	if args.has("--claw-graze"):
		if args.text("--claw-graze") not in ["", "on", "off"]:
			return "--claw-graze=" + args.text("--claw-graze")
		@warning_ignore("return_value_discarded")
		args.values.erase("--claw-graze")
	if args.has("--plasma-wide"):
		if args.text("--plasma-wide") not in ["", "off"]:
			return "--plasma-wide=" + args.text("--plasma-wide")
		@warning_ignore("return_value_discarded")
		args.values.erase("--plasma-wide")
	return super(args)
