extends Node
## Exercise the same pilot and poses as a movie take. Draw only the selected milestones.
const ROOT: String = "res://../build/boss3d/"
const FIXED: Dictionary[int, String] = {51: "opener", 149: "orbit", 175: "reveal", 208: "tell"}
const ACTIONS: Dictionary[StringName, int] = {
	&"drop": 0, &"sort": 17, &"sweep": 12, &"clamp": 12, &"vent": 11, &"pulse": 8, &"rush": 10
}
var _folder: String = ROOT + "review/"
var _training: bool = false
var _runs: Array[Dictionary] = []
var _failed: bool = false
var _anchors: Dictionary[String, Dictionary] = {}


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
	_anchors.clear()
	var outcome: int = await _play(stage, dir, frames)
	var file: FileAccess = FileAccess.open(dir + "anchors.json", FileAccess.WRITE)
	var data: Dictionary = {"schema": "gtai.boss3d_anchors/1", "frames": _anchors}
	if not file or not file.store_string(JSON.stringify(data, "  ")):
		_error("Cannot write review anchors for %s" % dir)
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
				_save(stage, dir, mark, i, frames)
		if win >= 0 and i == win + 12:
			break
	return win


func _save(
	stage: DuelStage3D, dir: String, mark: String, frame: int, frames: Dictionary[String, int]
) -> void:
	if frames.has(mark):
		return
	var image: Image = get_viewport().get_texture().get_image()
	var file: String = dir + mark + ".png"
	if image.save_png(ProjectSettings.globalize_path(file)) != OK:
		_error(file)
	frames[mark] = frame
	_anchors[mark] = _locate(stage, frame)


## Leave normalized boxes unclipped to expose framing errors.
func _locate(stage: DuelStage3D, frame: int) -> Dictionary:
	var d: DuelState3D = stage.duel
	var rig: DuelRig3D = stage.rig
	var lens: Camera3D = stage.camera
	var boxes: Dictionary[String, Array] = {}
	var r: float = d.score.opener_radius if d.approach else d.move.reach
	boxes["target"] = _patch(lens, d.target, r)
	if rig.visible:
		boxes["helmet"] = _mesh(lens, stage.worker.helmet)
		boxes["chest"] = _mesh(lens, stage.worker.coat)
		boxes["body"] = _mesh(lens, rig.body)
		for i: int in rig.impacts.size():
			boxes["tool_%d" % i] = _mesh(lens, rig.impacts[i])
		for i: int in rig.vents.size():
			boxes["vent_%d" % i] = _mesh(lens, rig.vents[i])
		for i: int in rig.drones.size():
			if rig.drones[i].visible:
				boxes["drone_%d" % i] = _mesh(lens, rig.drones[i])
		if rig.projectile and rig.projectile.visible:
			boxes["parcel"] = _mesh(lens, rig.projectile)
		if d.move.id == &"sort":
			for i: int in 3:
				boxes["slot_%d" % i] = _patch(lens, d.pattern.marks[i], r)
	return {
		"step": frame,
		"move": d.move.id,
		"left": d.approach if d.approach else d.left,
		"phase": d.phase,
		"side": d.pattern.side,
		"boxes": boxes
	}


func _mesh(lens: Camera3D, part: MeshInstance3D) -> Array[float]:
	return _project(lens, part.get_aabb(), part.global_transform)


func _patch(lens: Camera3D, mark: Vector2, width: float) -> Array[float]:
	var span := Vector3(width, 0., width)
	return _project(lens, AABB(DuelKit3D.at(mark) - span, span * 2.), Transform3D.IDENTITY)


func _project(lens: Camera3D, bounds: AABB, pose: Transform3D) -> Array[float]:
	var lo := Vector2(INF, INF)
	var hi := -lo
	var size: Vector2 = get_viewport().get_visible_rect().size
	for i: int in 8:
		var point: Vector3 = pose * bounds.get_endpoint(i)
		if lens.is_position_behind(point):
			return []
		var uv: Vector2 = lens.unproject_position(point) / size
		lo = lo.min(uv)
		hi = hi.max(uv)
	return [lo.x, lo.y, hi.x, hi.y]


func _error(message: String) -> void:
	Log.warn("boss3d", message)
	_failed = true
