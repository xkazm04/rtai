extends "res://dev/gauntlet/gauntlet.gd"
## Plays a saved gauntlet tape in the gauntlet's own scene. tools/fuzz/fuzz.mjs launches it with
## the tape's launch flags.

var reel: TapeReel


func _bot() -> GauntletPilot:
	return GauntletPilot.new()


func _invalid_arg(args: ArenaArgs) -> String:
	return invalid_flag(args, KNOWN_FLAGS + TapeReel.FLAGS)


func _arrange(args: ArenaArgs) -> void:
	reel = TapeReel.mount(args, session, run)


func _run_headless() -> void:
	if TapeReel.wants_view():
		_open_view(false)
	else:
		reel.run_now()


func _open_view(film: bool) -> void:
	super._open_view(film)
	session.world.set_process(false)
	set_physics_process(false)
	add_child(reel)


func _process(_delta: float) -> void:
	pass
