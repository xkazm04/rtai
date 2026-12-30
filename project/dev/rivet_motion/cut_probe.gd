extends Node
## n45 blade-swing (dev): the angle between the blade a player sees and the sim's, a tick at a time.
## The halves course's street (HalvesRun), one katana cut in each of eight facings, standing or
## running (`--speed`), at each pitch (`--view`): the sim's blade off the aim (MeleeSweep.drawn),
## the drawn blade's tip about the arc's centre, and the painted arc (trail, lead). Writes JSON
## rows to `--out` and quits. Runs headless.
## node tools/dev/run.mjs res://dev/rivet_motion/cut_probe.tscn --out=<abs.json> --speed=0
##   --blade-swing-n45=on
## With GTAI_CUT_SCENE=<res path> it plays that scene instead (a gauntlet, an arena; their flags)
## and writes to GTAI_CUT_OUT as it goes: film it with tools/film/take.mjs for a take and its table.
## GTAI_CUT_HAND=1: the bot swings the blade he holds (BladeHand).

const KNOWN_FLAGS: PackedStringArray = [
	"--out", "--speed", "--view", "--weapon", "--waves", "--boss-blade"
]
const LEAD: int = 26
const SPAN: int = 30

var _args: ArenaArgs
var _scene: String
var _views: PackedStringArray = []
var _run: HalvesRun
var _swipe: RivetSwipeView
var _age: int = -LEAD
var _row: int = 0
var _out: Array[Dictionary] = []


func _ready() -> void:
	_args = ArenaArgs.parse()
	process_priority = 900  # after the scene posed this frame, before a take keeps it
	_scene = OS.get_environment("GTAI_CUT_SCENE")
	if _scene != "":
		var played: Node = (load(_scene) as PackedScene).instantiate()
		add_child(played)
		if OS.has_environment("GTAI_CUT_HAND"):
			var session: ArenaSession = played.get("session")
			BladeHand.wrap(session)
		return
	_views = _args.text("--view", "tilt70,tilt").split(",")


func _process(_delta: float) -> void:
	if _scene != "":
		_watch()
		return
	if _run == null:
		if _views.is_empty():
			_save()
			return
		_open()
	elif _age > -LEAD:
		_read()
	if _age > SPAN:
		_age = -LEAD
		_row += 1
		if _row == 8:
			_row = 0
			_views.remove_at(0)
			_run.close()
			_run.free()
			_run = null
			return
	_run.speed = _args.number("--speed", 0.0)
	_run.step(_row * PI * 0.25, _age, _age == -LEAD)
	_age += 1


func _watch() -> void:
	if not is_instance_valid(_swipe):
		_swipe = _find(self)
	if _swipe == null or _swipe._pilot == null or _swipe._pilot.melee == null:
		return
	var before: int = _out.size()
	_age = 1
	_read()
	if _out.size() > before:
		_out[-1]["frame"] = Engine.get_process_frames()
		_out[-1]["hit"] = _swipe._pilot.melee.combo.hit_index
		_out[-1]["start"] = _swipe._pilot.melee.combo.starts
		_out[-1]["oct"] = RivetFrames.oct_of(_swipe._rigs.rig_for(_swipe._rivet_id))
	if _out.size() % 40 == 0 and _out.size() > before:
		@warning_ignore("return_value_discarded")
		_write(OS.get_environment("GTAI_CUT_OUT"))


func _open() -> void:
	ViewMode.select(_views[0])
	_run = HalvesRun.new()
	add_child(_run)
	if not _run.open("fire:" + _args.text("--weapon", "katana"), 40):
		Log.error("cut", "no street, or no weapon")
	_swipe = _find(_run)


func _find(at: Node) -> RivetSwipeView:
	if at is RivetSwipeView:
		return at as RivetSwipeView
	for node: Node in at.get_children():
		var got: RivetSwipeView = _find(node)
		if got != null:
			return got
	return null


## What this frame shows of the last step.
func _read() -> void:
	var c: MeleeCombo = _swipe._pilot.melee.combo
	var rig: CutRig = _swipe._rigs.rig_for(_swipe._rivet_id)
	var h: MeleeHit = c.current()
	if h == null or rig == null or rig.head_card == null or _age < 1:
		return
	var row: Dictionary = {
		"view": ViewMode.shared().art,
		"oct": _row,
		"age": _age - 1,
		"strip": str(rig.head_card.get_meta(RivetFrames.ON, "")).get_file(),
		"tick": c.tick_in
	}
	row["cuts"] = MeleeSweep.cuts(h, c.tick_in)
	row["sim"] = snappedf(rad_to_deg(MeleeSweep.drawn(c, h, c.tick_in)), 0.1)
	row["clip"] = snappedf(rig.clips.strike_t / SimClock.TICK_DT, 0.01)
	var tip: Vector2 = RivetSwipeTip.tip_of(rig.head_card)
	if tip.is_finite():
		row["drawn"] = _off(rig, (_swipe.to_local(tip) - _swipe.arc_root()).angle())
	if RivetCut.shows(rig.head_card):
		var o: int = RivetFrames.oct_of(rig)
		var at: int = RivetCut.station(rig, o)
		row["cell"] = at
		if at < RivetCut.SWUNG:
			row["lies"] = _off(rig, RivetCut.lies(at, o))
	var arc: Vector4 = _swipe.lit_arc()
	if arc.w > 0.0:
		row["arc"] = [_off(rig, arc.x), _off(rig, arc.y)]
		row["way"] = signf(arc.y - arc.x)
	row["angles"] = Array(_swipe._angles).map(func(a: float) -> float: return snappedf(a, 0.01))
	_out.append(row)


## `a` (rad) off his facing, degrees, + to his right.
func _off(rig: CutRig, a: float) -> float:
	return snappedf(rad_to_deg(wrapf(a - rig.face_to, -PI, PI)), 0.1)


func _save() -> void:
	set_process(false)
	get_tree().quit(0 if _write(_args.text("--out")) else 1)


func _write(path: String) -> bool:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		Log.error("cut", "nowhere to write: %s" % path)
		return false
	@warning_ignore("return_value_discarded")
	f.store_string(JSON.stringify(_out))
	return true
