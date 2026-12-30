extends Node
## The scene doctor (tools/doctor/doctor.mjs): plays any scene as its child, puts everything the
## picture holds in one list every second tick, asks the rules of that list and writes each fault
## once, with a still. The scene's own flags stand after `--` as in a normal launch; what the
## doctor needs comes by environment, because an entry refuses flags it does not know:
##   GTAI_DOCTOR_SCENE  res:// path         GTAI_DOCTOR_OUT   absolute folder
##   GTAI_DOCTOR_TICKS  how long (1800)     GTAI_DOCTOR_WALK  "on": Rivet stands, then walks
##                                          the city; "brawl": he runs and claws in a fight
##   GTAI_DOCTOR_SEED   the scene's --seed again: which way he walks, and for the report

const NEEDS_WINDOW: bool = true
const EVERY: int = 2
const MAX_STILLS: int = 120
## Give up when the scene shows no world after so many frames.
const WAIT_FRAMES: int = 1200

var _out: String = ""
var _ticks: int = 1800
var _eyes: DoctorEyes = DoctorEyes.new()
var _findings: DoctorFindings = DoctorFindings.new()
var _solid: DoctorSolidRules = DoctorSolidRules.new(_findings)
var _motion: DoctorMotionRules = DoctorMotionRules.new(_findings)
var _torn: DoctorTorn = DoctorTorn.new(_findings)
## The sim's hash every second: two runs that share it went the same way.
var _course: PackedStringArray = []
var _stills: DoctorStills = DoctorStills.new()
var _open: bool = false
var _frames: int = 0
var _first: int = -1
var _last: int = -1
var _sampled: bool = false
var _taken: int = 0
var _done: bool = false


func _ready() -> void:
	var scene: String = OS.get_environment("GTAI_DOCTOR_SCENE")
	_out = OS.get_environment("GTAI_DOCTOR_OUT")
	if OS.has_environment("GTAI_DOCTOR_TICKS"):
		_ticks = maxi(OS.get_environment("GTAI_DOCTOR_TICKS").to_int(), 60)
	var packed: PackedScene = load(scene) as PackedScene if ResourceLoader.exists(scene) else null
	if packed == null or not _out.is_absolute_path():
		Log.error("doctor", "needs GTAI_DOCTOR_SCENE (a scene) and GTAI_DOCTOR_OUT (abs dir)")
		get_tree().quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(_out) != OK:
		get_tree().quit(2)
		return
	process_priority = 1000  # after the scene: the list is what this frame draws
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_drawn)
	add_child(packed.instantiate())


func _process(_delta: float) -> void:
	_sampled = false
	_frames += 1
	if _done:
		return
	if not _open:
		_open = _eyes.open(self)
		if _open:
			_begin()
		elif _frames > WAIT_FRAMES:
			Log.error("doctor", "no world with a view after %d frames" % _frames)
			_finish(1)
		return
	if not is_instance_valid(_eyes.world):
		_finish(0)
		return
	var tick: int = _eyes.tick()
	if tick - _first >= _ticks:
		_finish(0)
	elif tick - _last >= EVERY:
		_last = tick
		_sampled = true
		var s: DoctorSample = _eyes.sample(self)
		_solid.check(s)
		_motion.check(s)
		_torn.check(s)
		if s.tick - _first >= _course.size() * 60:
			@warning_ignore("return_value_discarded")
			_course.append(_eyes.world.loop().state_hash())
		_findings.retake(s.seen, s.tick)


func _begin() -> void:
	_first = _eyes.tick()
	_last = _first
	var walk: String = OS.get_environment("GTAI_DOCTOR_WALK")
	if walk == "brawl" and _eyes.stage != null and _eyes.stage.pilot != null:
		var strike: int = _eyes.stage.pilot.actions.bit(&"melee")
		_eyes.world.loop().set_input(DoctorBrawl.new(strike))
	if walk == "on" and _eyes.city != null:
		var city: CitySystem = _eyes.city
		var at: Callable = func() -> Vector2: return city.target
		_eyes.world.loop().set_input(DoctorWalk.new(at, _seed()))


static func _seed() -> int:
	var given: String = OS.get_environment("GTAI_DOCTOR_SEED")
	return given.to_int() if given.is_valid_int() else 1


func _drawn() -> void:
	if not _sampled or _done:
		return
	_stills.take(get_viewport().get_texture().get_image(), _findings.fresh, _eyes)
	_findings.fresh.clear()


## The scene ended by itself: what was seen until then is still a report.
func _exit_tree() -> void:
	if not _done and _open:
		_done = true
		_write()


func _finish(code: int) -> void:
	_done = true
	_write()
	get_tree().quit(code)


func _write() -> void:
	var rows: Array[Dictionary] = []
	for f: DoctorFinding in _findings.worst_first():
		var file: String = ""
		if f.still != null and _taken < MAX_STILLS:
			file = "%03d_%s.jpg" % [_taken, f.rule]
			_taken += 1
			if f.still.save_jpg(_out.path_join(file), 0.9) != OK:
				file = ""
		rows.append(f.to_dict(file))
	var doc: Dictionary = {
		"schema": "gtai.scene-doctor/1",
		"scene": OS.get_environment("GTAI_DOCTOR_SCENE"),
		"seed": _seed(),
		"ticks": maxi(_last - _first, 0),
		"course": _course,
		"looks": _findings.looks,
		"unread": _findings.unread,
		"findings": rows,
	}
	var file: FileAccess = FileAccess.open(_out.path_join("findings.json"), FileAccess.WRITE)
	if file == null or not file.store_string(JSON.stringify(doc, " ", true)):
		Log.error("doctor", "cannot write to %s" % _out)
	Log.info("doctor", "%d findings in %d ticks" % [rows.size(), maxi(_last - _first, 0)])
