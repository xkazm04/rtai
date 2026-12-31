extends Node
## n45 sound-gaps (dev, windowed): plays any scene as a child, unseen (the render loop is off), and
## writes what happened in it beside what was asked of the audio: SoundEyes lists the blows, shots,
## dodges, steps and crashes, SoundEars every cue with the voice it got. The sim steps 1/60 s a
## frame (--fixed-fps 60) and a frame lasts 1/60 s of the clock too, so a voice lasts as many
## frames as a player hears it. tools/audio/sound_count.mjs starts it and makes the table.
## Environment (a wrapped entry refuses flags it does not know):
##   GTAI_SOUND_SCENE res:// path   GTAI_SOUND_OUT abs .json   GTAI_SOUND_FRAMES how many

const SCHEMA: String = "gtai.sound-count/1"
const FRAME_US: int = 16667

var _out: String = ""
var _frames: int = 0
var _frame: int = 0
var _late: int = 0
var _start_us: int = 0
var _ears: SoundEars = SoundEars.new()
var _eyes: SoundEyes = SoundEyes.new()
var _done: bool = false


func _ready() -> void:
	_out = OS.get_environment("GTAI_SOUND_OUT")
	_frames = OS.get_environment("GTAI_SOUND_FRAMES").to_int()
	var packed: PackedScene = load(OS.get_environment("GTAI_SOUND_SCENE")) as PackedScene
	if packed == null or _frames < 1 or not _out.is_absolute_path():
		Log.error("sound_count", "needs GTAI_SOUND_SCENE, GTAI_SOUND_OUT and GTAI_SOUND_FRAMES")
		get_tree().quit(2)
		return
	process_priority = 1000  # after the scene: what it did this frame has been done
	RenderingServer.render_loop_enabled = false
	_ears.listen(get_tree())
	_eyes.watch_bus(Events)
	add_child(packed.instantiate())


func _process(_delta: float) -> void:
	if _done:
		return
	if _start_us == 0:
		_start_us = Time.get_ticks_usec()
	_frame += 1
	_ears.frame = _frame
	_eyes.frame = _frame
	_eyes.look(get_tree().root)
	_ears.hear_from(_eyes.rivet_m())
	if _frame % 60 == 0:
		_ears.hear_beds(get_tree().root)
	if _frame >= _frames:
		_finish()
		return
	var spare: int = _start_us + _frame * FRAME_US - Time.get_ticks_usec()
	if spare > 0:
		OS.delay_usec(spare)
	else:
		_late += 1


## The scene ended by itself (the bot died, the waves are done): what was heard still counts.
func _exit_tree() -> void:
	if not _done:
		_write()


func _finish() -> void:
	_write()
	get_tree().quit(0)


func _write() -> void:
	_done = true
	RenderingServer.render_loop_enabled = true
	var wall_s: float = float(Time.get_ticks_usec() - _start_us) / 1000000.0
	var doc: Dictionary = {
		"schema": SCHEMA,
		"scene": OS.get_environment("GTAI_SOUND_SCENE"),
		"frames": _frame,
		"late_frames": _late,
		"wall_s": wall_s,
		"hash": _eyes.state_hash(),
		"events": _eyes.rows,
		"sounds": _ears.rows,
		"services": _ears.services(),
		"beds": _ears.beds,
	}
	var f: FileAccess = FileAccess.open(_out, FileAccess.WRITE)
	if f == null or not f.store_string(JSON.stringify(doc)):
		Log.error("sound_count", "cannot write %s" % _out)
		return
	Log.info("sound_count", "%d frames, %.1f s -> %s" % [_frame, wall_s, _out])
