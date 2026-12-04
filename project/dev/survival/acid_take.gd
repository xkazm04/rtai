extends "res://dev/survival/survival_take.gd"
## Weekend lab look lane: the survival take with lossless stills at chosen ticks, so the acid look
## on and off compare one sim tick from one camera. GTAI_ACID_OUT = an absolute folder,
## GTAI_ACID_TICKS = comma list of ticks after the view opens (the last one quits; with none, the
## run plays on for a movie), GTAI_ACID_AT = "x,y" stands Rivet there first
## (m). Film at --fixed-fps 60: one sim tick per drawn frame.

var _out: String = OS.get_environment("GTAI_ACID_OUT")
var _ticks: PackedStringArray = OS.get_environment("GTAI_ACID_TICKS").split(",", false)
var _from: int = -1


func _open_view(args: ArenaArgs) -> void:
	ViewMode.select("tilt70")
	super(args)
	var at: PackedStringArray = OS.get_environment("GTAI_ACID_AT").split(",", false)
	if at.size() == 2:
		session.stage.arena.rivet.pos = Vector2(at[0].to_float(), at[1].to_float())
	_from = session.tick()


func _process(_delta: float) -> void:
	if _from < 0 or session == null or _ticks.is_empty():
		return
	if session.tick() - _from < _ticks[0].to_int():
		return
	var name: String = _ticks[0]
	_ticks.remove_at(0)
	await RenderingServer.frame_post_draw
	var path: String = _out.path_join("t%s.png" % name)
	var err: Error = get_viewport().get_texture().get_image().save_png(path)
	Log.info("acid-take", "%s (%s)" % [path, error_string(err)])
	if _ticks.is_empty():
		get_tree().quit()
