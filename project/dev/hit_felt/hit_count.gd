extends Node
## n45 hit-felt (dev, windowed): plays any scene as a child, unseen (the render loop is off), and
## writes every hit that cost Rivet hp beside what answered it within ANSWER_TICKS (HitAnswers).
## With GTAI_HIT_SHOTS it draws the frames after a hit and saves one SHOT_TICKS after it, the first
## SHOTS_EACH of a weapon. The sim steps 1/60 s a frame (--fixed-fps 60) as fast as it can.
## tools/hits/hit_count.mjs starts it and makes the table. Environment:
##   GTAI_HIT_SCENE res:// path   GTAI_HIT_OUT abs .json   GTAI_HIT_FRAMES how many
##   GTAI_HIT_SHOTS abs folder for the stills (optional)

const SCHEMA: String = "gtai.hit-count/1"
const LOOK_EVERY: int = 20
const SHOT_TICKS: int = 4
const SHOTS_EACH: int = 2

var _out: String = ""
var _shots: String = ""
var _frames: int = 0
var _frame: int = 0
var _answers: HitAnswers = HitAnswers.new()
var _taken: Dictionary[StringName, int] = {}
## The hit being filmed: its weapon and tick (-1: none).
var _film: StringName = &""
var _film_tick: int = -1
var _done: bool = false


func _ready() -> void:
	_out = OS.get_environment("GTAI_HIT_OUT")
	_shots = OS.get_environment("GTAI_HIT_SHOTS")
	_frames = OS.get_environment("GTAI_HIT_FRAMES").to_int()
	var packed: PackedScene = load(OS.get_environment("GTAI_HIT_SCENE")) as PackedScene
	if packed == null or _frames < 1 or not _out.is_absolute_path():
		Log.error("hit_count", "needs GTAI_HIT_SCENE, GTAI_HIT_OUT and GTAI_HIT_FRAMES")
		get_tree().quit(2)
		return
	process_priority = 1000  # after the scene: what answered this frame has answered
	RenderingServer.render_loop_enabled = false
	add_child(HandheldRumble.new(1.0))  # the pad a desktop has no row for: only its count is read
	add_child(packed.instantiate())
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_drawn)


func _process(_delta: float) -> void:
	if _done:
		return
	_frame += 1
	if not _answers.found() and _frame % LOOK_EVERY == 1:
		_answers.find(get_tree().root)
	_answers.step()
	if _shots != "" and _film_tick < 0 and _answers.fresh != &"":
		if _taken.get(_answers.fresh, 0) < SHOTS_EACH:
			_film = _answers.fresh
			_film_tick = _answers.arena.tick
			RenderingServer.render_loop_enabled = true
	if _frame >= _frames:
		_write()
		get_tree().quit(0)


func _drawn() -> void:
	if _film_tick < 0 or _answers.arena.tick < _film_tick + SHOT_TICKS:
		return
	var file: String = "%s_t%d.png" % [_film, _film_tick]
	@warning_ignore("return_value_discarded")
	get_viewport().get_texture().get_image().save_png(_shots.path_join(file))
	_taken[_film] = _taken.get(_film, 0) + 1
	_film_tick = -1
	RenderingServer.render_loop_enabled = false


## The scene ended by itself (the bot died, the waves are done): what was counted still counts.
func _exit_tree() -> void:
	if not _done:
		_write()


func _write() -> void:
	_done = true
	RenderingServer.render_loop_enabled = true
	var doc: Dictionary = _answers.summary()
	doc["schema"] = SCHEMA
	doc["scene"] = OS.get_environment("GTAI_HIT_SCENE")
	doc["frames"] = _frame
	var f: FileAccess = FileAccess.open(_out, FileAccess.WRITE)
	if f == null or not f.store_string(JSON.stringify(doc)):
		Log.error("hit_count", "cannot write %s" % _out)
		return
	Log.info("hit_count", "%d frames, %d hits -> %s" % [_frame, _answers.rows.size(), _out])
