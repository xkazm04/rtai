extends "res://dev/survival/survival.gd"
## Movie Maker opens on the selected wave with the real bot's earned loadout and HP.
## GTAI_TAKE_WAVE and GTAI_TAKE_PPM match the gauntlet film runner.


func _open_view(args: ArenaArgs) -> void:
	var target: int = maxi(1, OS.get_environment("GTAI_TAKE_WAVE").to_int())
	while run.wave < target - 1 or (run.wave == target - 1 and waves.live_wave_count() > 0):
		if waves.done or session.tick() >= RUN_TICKS:
			Log.error("survival-take", "seed did not clear the preceding wave")
			get_tree().quit(1)
			return
		session.step()
	session.stage.arena.rivet.pos = session.plan.rivet_start
	var ppm: int = OS.get_environment("GTAI_TAKE_PPM").to_int()
	camera_ppm = 64.0 if ppm == 64 else 32.0
	super._open_view(args)
	Log.info(
		"survival-take",
		"wave %d from centre, seed %d, tick %d" % [target, run.seed, session.tick()]
	)
