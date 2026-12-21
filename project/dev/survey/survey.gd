extends Node
## Survey capture (tools/survey/survey.mjs): an area's real level content seen straight down (the
## `top` view, 90 degrees, orthographic), with no combat: tiles at a fixed px/m stitched into one
## image of the whole area, plus a half-size-or-less webp. Two kinds of target:
##   stage  a scene (the prologue, the dev arena under --boss) is a child of this node; after
##          SETTLE frames the tree is paused (no tick, AI or spawn runs again), the fighters, fx,
##          markers and HUD are hidden (SurveyStage), and the camera visits each tile.
##   city   the generated city alone (SurveyCity): no crowd, no traffic, no player; the world never
##          ticks, the chunks round each tile are stamped and drawn before its frame.
## Environment (a wrapped scene refuses flags it does not know, so nothing here is a flag):
##   GTAI_SURVEY_JOB  absolute path of the job (gtai.survey-job/1, written by survey.mjs); the
##                    results go to its `result` path (gtai.survey-result/1).

const NEEDS_WINDOW: bool = true
const FIXED_FPS: int = 60
const JOB_SCHEMA: String = "gtai.survey-job/1"
const SETTLE: int = 30

var _job: Dictionary = {}
var _results: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_job = _read_job(OS.get_environment("GTAI_SURVEY_JOB"))
	if _job.is_empty() or DisplayServer.get_name() == "headless":
		Log.error("survey", "needs a window and GTAI_SURVEY_JOB (an absolute job path)")
		get_tree().quit(2)
		return
	var view: int = _job["view"]
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	get_window().size = Vector2i(view, view)
	ViewMode.select("top")
	_run.call_deferred()


func _read_job(path: String) -> Dictionary:
	if not path.is_absolute_path() or not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return {}
	var job: Dictionary = parsed
	return job if str(job.get("schema", "")) == JOB_SCHEMA else {}


func _run() -> void:
	var targets: Array = _job["targets"]
	var scene: String = str(_job.get("scene", ""))
	var ok: bool = true
	if scene == "":
		var city: SurveyCity = SurveyCity.new()
		add_child(city)
		await city.build()
		for t: Dictionary in targets:
			ok = _keep(t, await city.survey(t, _canvas(t))) and ok
	else:
		var stage: SurveyStage = await _open_stage(scene)
		if stage == null:
			ok = false
		for t: Dictionary in targets if stage != null else []:
			ok = _keep(t, await stage.survey(t, _canvas(t))) and ok
	_write_results()
	get_tree().quit(0 if ok else 1)


## The scene under this node, SETTLE frames of play (the arena places its boss and parked cars,
## the prologue builds its yard), then frozen.
func _open_stage(scene: String) -> SurveyStage:
	var packed: PackedScene = load(scene) as PackedScene if ResourceLoader.exists(scene) else null
	if packed == null:
		Log.error("survey", "cannot load %s" % scene)
		return null
	var root: Node = packed.instantiate()
	root.process_mode = Node.PROCESS_MODE_PAUSABLE  # this node runs paused; the scene must not
	add_child(root)
	for f: int in SETTLE:
		await get_tree().process_frame
	var with_player: bool = _job.get("with_player", false)
	var stage: SurveyStage = SurveyStage.new(self, with_player)
	if not stage.freeze():
		Log.error("survey", "%s has no printed CollectCallView to survey" % scene)
		return null
	return stage


func _canvas(t: Dictionary) -> SurveyCanvas:
	return SurveyCanvas.new(Vector2i(SurveyStage.vec(t["image"]).round()))


func _keep(t: Dictionary, result: Dictionary) -> bool:
	var name: String = str(t["name"])
	var ok: bool = result.get("ok", false)
	if ok:
		var canvas: SurveyCanvas = result["canvas"]
		var quality: float = _job.get("quality", 0.82)
		var max_bytes: float = _job.get("max_bytes", 0)
		ok = canvas.save(
			str(t["png"]),
			str(t["webpFile"]),
			Vector2i(SurveyStage.vec(t["webp"]).round()),
			quality,
			roundi(max_bytes)
		)
		result["ok"] = ok
		if not ok:
			result["error"] = "could not save %s" % t["png"]
	@warning_ignore("return_value_discarded")
	result.erase("canvas")
	_results[name] = result
	Log.info("survey", "%s: %s" % [name, "ok" if ok else str(result.get("error", "?"))])
	return ok


func _write_results() -> void:
	var file: FileAccess = FileAccess.open(str(_job["result"]), FileAccess.WRITE)
	if file == null:
		Log.error("survey", "cannot write %s" % _job["result"])
		return
	var out: Dictionary = {"schema": "gtai.survey-result/1", "targets": _results}
	@warning_ignore("return_value_discarded")
	file.store_string(JSON.stringify(out, "  ", true) + "\n")
	file.close()
