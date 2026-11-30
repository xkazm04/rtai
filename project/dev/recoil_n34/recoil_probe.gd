extends Node
## n34 recoil R1 (dev only): one press per gun on an empty street (MoveTake), and per tick the
## drawn recoil on Rivet's arm + gun (RivetRecoilDraw: the muzzle's push in screen px, the boots'
## push) beside n33's body kick (MoveReading.kick). --strips also saves the crops (needs a window).
## node tools/dev/run.mjs res://dev/recoil_n34/recoil_probe.tscn --out=<abs dir> [--moves=a,b]
##   [--facing=<deg>] [--ppm=32] [--strips] [--gun-recoil-draw=off]

const KNOWN_FLAGS: PackedStringArray = [
	"--out", "--moves", "--facing", "--ppm", "--strips", "--gun-recoil-draw"
]
const RUN_TICKS: int = 216000
const MOVES: Array[StringName] = [
	&"pistol",
	&"machine_pistol",
	&"gloria",
	&"hand_cannon",
	&"plasma_rifle",
	&"rocket_launcher",
	&"gatling",
	&"assault-rifle",
]
const LAST_AGE: int = 14

var _out: String
var _take: MoveTake
var _index: int = 0
var _moves: Array[StringName] = []
var _rows: Dictionary[StringName, Array] = {}
var _facing: float = 0.0
var _ppm: int = 32
var _film: bool


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_out = args.text("--out")
	_film = args.has("--strips")
	if not _out.is_absolute_path() or DirAccess.make_dir_recursive_absolute(_out) != OK:
		_fail("expected a writable absolute --out")
		return
	_moves.assign(MOVES)
	if args.has("--moves"):
		_moves.clear()
		for m: String in args.text("--moves").split(","):
			_moves.append(StringName(m))
	_facing = args.number("--facing", 0.0)
	_ppm = int(args.number("--ppm", 32.0))
	RivetRecoilDraw.enabled = args.text("--gun-recoil-draw") != "off"  # the probe: on unless =off
	ViewMode.select("tilt70")
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	process_priority = -1000
	if _film:
		@warning_ignore("return_value_discarded")
		RenderingServer.frame_post_draw.connect(_capture)


func _process(_dt: float) -> void:
	if _take == null:
		if _index == _moves.size():
			_finish()
			return
		_take = MoveTake.new()
		_take.aim = Vector2.from_angle(deg_to_rad(_facing))
		add_child(_take)
		if not _take.open(_moves[_index], _ppm):
			_fail("cannot open a take for %s" % _moves[_index])
		return
	if _take.age >= -1 and not _record():
		_fail("no posed card for %s at %d" % [_take.weapon, _take.age])
		return
	if _take.age == LAST_AGE:
		_take.close()
		_take.free()
		_take = null
		_index += 1
		return
	_take.advance()


func _record() -> bool:
	var rig: CutRig = _take.cast.rigs.rig_for(_take.session.stage.arena.rivet.id)
	if rig == null or rig.head_card == null or rig.head_card.texture == null:
		return false
	var card: Sprite2D = rig.head_card
	var row: Dictionary = {
		"t": _take.age,
		"texture": card.texture.resource_path.get_file(),
		"frame": card.frame,
		"flip": card.flip_h,
		"recoil": snappedf(rig.clips.recoil, 0.0001),
		"draw_px": MoveReading.vec(RecoilReading.muzzle_px(rig)),
		"draw_feet_px": snappedf(RecoilReading.feet_px(rig), 0.0001),
		"warped": card.has_meta(RivetRecoilDraw.NOW),
		"kick": MoveReading.kick(rig),
		"grid": [card.hframes, card.vframes],
	}
	if card.has_meta(RivetRecoilDraw.NOW):
		var w: RivetRecoilDraw.Warp = card.get_meta(RivetRecoilDraw.NOW)
		row["warp"] = [w.cell_px, w.tex_px, w.pivot, w.muzzle, w.theta, w.fold]
	if not _rows.has(_take.weapon):
		_rows[_take.weapon] = []
	_rows[_take.weapon].append(row)
	return true


func _capture() -> void:
	if _take != null and _take.age >= -1 and not _take.capture(_out):
		_fail("could not capture %s at %d" % [_take.weapon, _take.age])


func _finish() -> void:
	var doc: Dictionary = {
		"ppm": _ppm,
		"facing_deg": _facing,
		"draw": RivetRecoilDraw.enabled,
		"moves": _rows,
	}
	var file: FileAccess = FileAccess.open(_out.path_join("recoil_ticks.json"), FileAccess.WRITE)
	if file == null or not file.store_string(JSON.stringify(doc) + "\n"):
		_fail("cannot save the readings")
		return
	set_process(false)
	get_tree().quit()


func _fail(msg: String) -> void:
	Log.error("recoil_probe", msg)
	set_process(false)
	get_tree().quit(1)
