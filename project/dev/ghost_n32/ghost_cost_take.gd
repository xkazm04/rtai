extends "res://dev/ghost_n31/ghost_n31_take.gd"
## n32 ghost 09 (dev only): the n31 take with the live frame log attached (FightFrames, as the
## dev arena does), to price the signature kill feed in a wave 6 take. Flags: the take's, plus
## --frames=<abs json> and --frames-ticks=<n> (quit at that sim tick); --kill-feed=off is the
## gauntlet's own (every kill the generic fall). Same sim in both arms, only the death differs.

const OWN: PackedStringArray = ["--frames", "--frames-ticks"]

var _frames_args: Dictionary[String, String] = {}


func _invalid_arg(args: ArenaArgs) -> String:
	for own: String in OWN:
		if args.has(own):
			_frames_args[own] = args.text(own)
			@warning_ignore("return_value_discarded")
			args.values.erase(own)
	return super._invalid_arg(args)


func _open_view(film: bool) -> void:
	super._open_view(film)
	if _frames_args.has("--frames") and session != null:
		var probe: FightFrames = FightFrames.new()
		probe.out_path = _frames_args["--frames"]
		var until: String = _frames_args.get("--frames-ticks", "0")
		probe.quit_tick = until.to_int()
		probe.world = session.world
		add_child(probe)
