extends "res://dev/gauntlet/gauntlet.gd"
## n34 chores C2 proof (dev only): opens the gauntlet pick view with a chosen card row and saves
## one still. GTAI_PICK_STILL = absolute .png path; GTAI_PICK_IDS = comma list of bonus ids
## (default: the two Overkill Carry ranks and a weapon card).

const DEFAULT_IDS: String = "effect_overkill_carry,effect_overkill_carry_2,weapon_katana"


func _ready() -> void:
	var out: String = OS.get_environment("GTAI_PICK_STILL")
	if not out.is_absolute_path():
		Log.error("pick-still", "set GTAI_PICK_STILL to an absolute .png path")
		get_tree().quit(2)
		return
	ViewMode.select("tilt70")
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	super._ready()
	if session == null or pick_view == null:
		Log.error("pick-still", "open the windowed human entry")
		get_tree().quit(1)
		return
	set_physics_process(false)
	await get_tree().process_frame
	var ids: Array[StringName] = []
	for id: String in OS.get_environment("GTAI_PICK_IDS").split(",", false):
		ids.append(StringName(id))
	if ids.is_empty():
		for id: String in DEFAULT_IDS.split(","):
			ids.append(StringName(id))
	waves.pick_offered.emit(ids)
	for i: int in 6:
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
	var shot: Image = get_viewport().get_texture().get_image()
	var saved: Error = shot.save_png(out)
	Log.info("pick-still", "saved %s %s %s" % [out, shot.get_size(), error_string(saved)])
	get_tree().quit(0 if saved == OK else 1)
