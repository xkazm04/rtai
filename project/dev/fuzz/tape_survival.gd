extends "res://dev/survival/survival.gd"
## Plays a saved survival tape in the yard's own scene (see tape_gauntlet.gd).

var reel: TapeReel


func _own_flags() -> PackedStringArray:
	return KNOWN_FLAGS + TapeReel.FLAGS


func _arrange() -> void:
	reel = TapeReel.mount(ArenaArgs.parse(), session, run)


func _simulate() -> void:
	if TapeReel.wants_view():
		_open_view(ArenaArgs.parse())
	else:
		reel.run_now()


func _open_view(args: ArenaArgs) -> void:
	super._open_view(args)
	session.world.set_process(false)
	set_physics_process(false)
	add_child(reel)
