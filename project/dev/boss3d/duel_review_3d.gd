extends Node
## Exercise the same pilot and poses as a movie take. Draw only the selected milestones.
const ROOT: String = "res://../build/boss3d/"
const FIXED: Dictionary[int, String] = {80: "opener", 235: "orbit", 310: "reveal", 365: "tell"}
const ACTIONS: Dictionary[StringName, int] = {
	&"drop": 0, &"sort": 17, &"sweep": 12, &"clamp": 12, &"vent": 11, &"pulse": 8, &"rush": 10
}
var _folder: String = ROOT + "review/"
var _training: bool = false
var _runs: Array[Dictionary] = []
var _failed: bool = false


func _ready() -> void:
	_training = OS.get_environment("RTAI_DUEL_TRAINING") == "1"
	if _training:
		_folder = ROOT + "training/"
	_review.call_deferred()


func _review() -> void:
	var book: Dictionary[StringName, DuelScore3D] = DuelScore3D.catalog()
	for boss: StringName in book:
		if (
			not DuelCatalog3D.RIGS.has(book[boss].rig)
			or not DuelCatalog3D.STYLES.has(book[boss].style)
		):
			_error("Unregistered rig or style for %s" % boss)
			continue
		var outcome: int = -1
		for art: StringName in DuelCatalog3D.STYLES:
			var result: int = await _take(boss, art)
			if outcome != -1 and outcome != result:
				_error("Style changed fight outcome for %s" % boss)
			outcome = result
	if _runs.is_empty() or _failed:
		get_tree().quit(1)
		return
	var file: FileAccess = FileAccess.open(_folder + "runs.json", FileAccess.WRITE)
	var data: Dictionary = {"schema": "gtai.boss3d_review/1", "runs": _runs}
	if not file or not file.store_string(JSON.stringify(data, "  ")):
		_error("Cannot write review index")
	get_tree().quit(1 if _failed else 0)


func _take(boss: StringName, art: StringName) -> int:
	var dir: String = _folder + String(boss) + "/" + String(art) + "/"
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir)) != OK:
		_error(dir)
		return -1
	var stage: DuelStage3D = DuelStage3D.new()
	stage.demo = true
	stage.boss_id = boss
	stage.art = art
	add_child(stage)
	stage.set_physics_process(false)
	var d: DuelState3D = stage.duel
	d.show_areas = _training
	d.show_timing = _training
	var frames: Dictionary[String, int] = {}
	var outcome: int = await _play(stage, dir, frames)
	if d.hull > 0 or d.phase != 2 or not d.caught or not frames.has("finish"):
		_error("%s did not complete both phases with the pilot" % dir)
	_runs.append(
		{
			"boss": boss,
			"art": art,
			"title": tr(d.score.label(&"BOSS")),
			"style": tr(DuelCatalog3D.TITLES[art]),
			"frames": frames,
			"hp": d.hp,
			"returns": d.returns,
			"finish": outcome
		}
	)
	remove_child(stage)
	stage.queue_free()
	await get_tree().process_frame
	return outcome


func _play(stage: DuelStage3D, dir: String, frames: Dictionary[String, int]) -> int:
	var events: Dictionary[StringName, String] = {
		&"counter": "counter",
		&"break": "break",
		&"phase": "phase",
		&"slam": "slam",
		&"slip": "slip",
		&"punish": "punish",
		&"win": "finish"
	}
	var pending: Dictionary[String, int] = {}
	var win: int = -1
	for i: int in range(1, 10801):
		stage.advance_pilot()
		var duel: DuelState3D = stage.duel
		if duel.hp <= 0:
			break
		for cue: StringName in duel.cues:
			if events.has(cue) and duel.tick >= duel.INTRO and not frames.has(events[cue]):
				if not pending.has(events[cue]):
					pending[events[cue]] = i + (4 if cue == &"slip" else 12)
				if cue == &"win":
					win = i
		var move: StringName = duel.move.id
		if &"lock" in duel.cues and duel.tick >= duel.INTRO:
			pending[String(move) + "_tell"] = i
		if duel.tick >= duel.INTRO and -duel.left == ACTIONS.get(move, 0):
			pending[String(move)] = i
		if FIXED.has(i):
			pending[FIXED[i]] = i
		if i % 60 == 0 or pending.values().has(i):
			await RenderingServer.frame_post_draw
		for mark: String in pending:
			if pending[mark] == i:
				_save(dir, mark, i, frames)
		if win >= 0 and i == win + 12:
			break
	return win


func _save(dir: String, mark: String, frame: int, frames: Dictionary[String, int]) -> void:
	if frames.has(mark):
		return
	var image: Image = get_viewport().get_texture().get_image()
	var file: String = dir + mark + ".png"
	if image.save_png(ProjectSettings.globalize_path(file)) != OK:
		_error(file)
	frames[mark] = frame


func _error(message: String) -> void:
	Log.warn("boss3d", message)
	_failed = true
