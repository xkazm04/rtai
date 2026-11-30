class_name TakeLab
extends RefCounted
## n34 react (dev only): flags the gauntlet's own argument check does not list (--blast-ring=off,
## --chain-bite=off ...) reach the game's LaunchArgs through env GTAI_TAKE_LAB (comma separated),
## so a take can run the before arm. The gauntlet never sees them.


static func apply() -> void:
	var lab: String = OS.get_environment("GTAI_TAKE_LAB")
	if lab.is_empty():
		return
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for f: String in lab.split(",", false):
		@warning_ignore("return_value_discarded")
		args.append(f)
	LaunchArgs.parse(args)
