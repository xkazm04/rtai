extends "res://dev/gauntlet/gauntlet.gd"
## Movie Maker also accepts the product's wide-plasma switch. MeleeHit reads the original
## engine arguments; leave all gauntlet-specific options to the gauntlet's own validator.


func _invalid_arg(args: ArenaArgs) -> String:
	if args.has("--plasma-wide"):
		if args.text("--plasma-wide") not in ["", "off"]:
			return "--plasma-wide=" + args.text("--plasma-wide")
		@warning_ignore("return_value_discarded")
		args.values.erase("--plasma-wide")
	return super(args)
