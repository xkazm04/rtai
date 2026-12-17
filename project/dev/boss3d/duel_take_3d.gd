extends Node
## A workshop recording gets two registered IDs from its launcher. The pilot sets the duration.
const LIMIT: int = 10800
const TAIL: int = 318
var _stage: DuelStage3D
var _frames: int = 0
var _end: int = -1


func _ready() -> void:
	var boss := StringName(OS.get_environment("RTAI_DUEL_BOSS"))
	var art := StringName(OS.get_environment("RTAI_DUEL_STYLE"))
	var book: Dictionary[StringName, DuelScore3D] = DuelScore3D.catalog()
	if not book.has(boss) or not DuelCatalog3D.STYLES.has(art):
		Log.warn("boss3d", "Choose a registered opponent and style with tools/dev/boss3d.mjs film")
		get_tree().quit(2)
		return
	_stage = DuelStage3D.new()
	_stage.demo = true
	_stage.boss_id = boss
	_stage.weapon = StringName(OS.get_environment("RTAI_DUEL_WEAPON"))
	_stage.art = art
	add_child(_stage)
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_capture)


func _capture() -> void:
	_frames += 1
	if _end < 0:
		if _stage.duel.ended():
			_end = _frames + TAIL
		elif _frames >= LIMIT:
			Log.warn("boss3d", "Pilot timed out")
			get_tree().quit(1)
		return
	# Release streaming playbacks before the movie mixer shuts down.
	if _frames == _end - 12:
		_stage.set_physics_process(false)
		_stage.audio.queue_free()
	if _frames >= _end:
		get_tree().quit(0 if _stage.duel.hull <= 0 else 1)
