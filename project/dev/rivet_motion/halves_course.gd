extends Node
## n43 halves (dev): on an empty gauntlet street Rivet runs each of eight headings and acts once
## or twice on the way: `--act=claw|reload|fire|hit`, `--weapon=<id>` in hand, `--turn=<deg>` the
## aim off the heading, `--speed=<0..1>` of the stick, `--sprint`. `--sheet=<abs png>` saves crops
## of him every `--every` ticks over `--span` ticks from the press, a row per heading, and quits;
## without it the headings go round for a film.
## node tools/dev/run.mjs res://dev/rivet_motion/halves_course.tscn --windowed --act=claw
##   --sheet=<png>

const NEEDS_WINDOW: bool = true
const RUN_TICKS: int = 216000
const KNOWN_FLAGS: PackedStringArray = [
	"--act",
	"--weapon",
	"--turn",
	"--speed",
	"--sprint",
	"--sheet",
	"--every",
	"--span",
	"--ppm",
	"--rows",
]
const LEAD: int = 26
const CROP: Vector2i = Vector2i(200, 200)

var _session: GauntletSession
var _view: GauntletView
var _cast: ArenaRigs = ArenaRigs.new()
var _hands: HalvesInput = HalvesInput.new()
var _events: EventBus = EventBus.new()
var _act: String
var _weapon: StringName
var _sheet: String
var _every: int
var _span: int
var _turn: float
var _speed: float
var _age: int = -LEAD
var _row: int = 0
var _rows: PackedInt32Array = []
var _home: Vector2
var _strips: Array[Image] = []


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_act = args.text("--act", "claw")
	_weapon = StringName(args.text("--weapon", "claw" if _act == "claw" else "pistol"))
	_sheet = args.text("--sheet")
	_every = int(args.number("--every", 3.0))
	_span = int(args.number("--span", 30.0))
	_turn = deg_to_rad(args.number("--turn", 0.0))
	_speed = args.number("--speed", 1.0)
	_hands.sprint = args.has("--sprint")
	for r: String in args.text("--rows", "0,1,2,3,4,5,6,7").split(","):
		@warning_ignore("return_value_discarded")
		_rows.append(int(r))
	ViewMode.select("tilt70")
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	if not _open(int(args.number("--ppm", 64.0))):
		Log.error("halves", "no street, or no %s" % _weapon)
		get_tree().quit(1)
		return
	if _sheet != "":
		@warning_ignore("return_value_discarded")
		RenderingServer.frame_post_draw.connect(_crop)


func _open(ppm: int) -> bool:
	var run: GauntletRun = GauntletRun.new()
	run.controls = &"wheel"
	run.seed = 1
	add_child(_events)
	_session = GauntletSession.open_street(_events, Data, run, _hands)
	_hands.actions = _session.actions
	add_child(_session.world)
	_session.world.set_process(false)
	_session.step()
	var arena: CombatArena = _session.stage.arena
	if _weapon == RivetCarry.RIFLE:
		arena.rifle_drops.append(arena.rivet.pos)
		if not StageActions.interact(_session.stage):
			return false
	elif _weapon != MeleeTable.CLAW:
		if not _session.bonuses.apply({"kind": "weapon", "ref": _weapon}):
			return false
	for i: int in 45:
		_session.step()
	_home = arena.rivet.pos + Vector2(7.0, 0.0)
	_view = GauntletView.new(_session.street)
	_view.px_per_m = ppm
	_view.focus = _home
	_view.bind(_session.stage, CollectCallWorld.new(_session.stage), null)
	add_child(_view)
	_view.hud_view.visible = false
	add_child(_cast)
	var ok: bool = _cast.attach(_session.stage, _view, _session.world.context())
	if _cast.ghost_view != null:
		_cast.ghost_view.hud.visible = false
	return ok


func _process(_delta: float) -> void:
	if _session == null:
		return
	if _age > _span:
		_next()
	if _session == null:
		return
	_drive()
	_session.step()
	_view.focus = _session.stage.arena.rivet.pos
	_age += 1


func _drive() -> void:
	var rivet: Fighter = _session.stage.arena.rivet
	if _age == -LEAD:
		rivet.pos = _home
	var heading: Vector2 = Vector2.from_angle(_rows[_row] * PI * 0.25)
	_hands.move = heading * _speed
	_hands.aim = heading.rotated(_turn)
	_hands.press = &""
	match _act:
		"claw":
			_hands.press = &"melee" if _age in [0, 14, 28] else &""
		"reload":
			if _age == -1 and _session.stage.arena.gun != null:
				_session.stage.arena.gun.trigger.ammo = 1
			_hands.press = &"reload" if _age == 0 else &""
		"fire":
			_hands.press = &"fire" if _age >= 0 and _age % 16 < 2 else &""
		"hit":
			if _age == 0:
				var arena: CombatArena = _session.stage.arena
				rivet.hp = rivet.max_hp
				arena.hit_dir = heading.rotated(PI * 0.75)
				arena.damage(rivet, 8.0, 0, &"pistol")


func _next() -> void:
	_age = -LEAD
	_row += 1
	if _row < _rows.size():
		return
	_row = 0
	if _sheet != "":
		_save()


func _crop() -> void:
	var n: int = _age - 1
	if n < 0 or n > _span or n % _every != 0:
		return
	var rig: CutRig = _cast.rigs.rig_for(_session.stage.arena.rivet.id)
	var at: Vector2 = rig.get_canvas_transform() * rig.global_position
	var from: Vector2i = Vector2i(at) - Vector2i(CROP.x >> 1, CROP.y - 36)
	_strips.append(get_viewport().get_texture().get_image().get_region(Rect2i(from, CROP)))


func _save() -> void:
	RenderingServer.frame_post_draw.disconnect(_crop)
	@warning_ignore("integer_division")
	var cols: int = _span / _every + 1
	@warning_ignore("integer_division")
	var rows: int = _strips.size() / cols
	var out: Image = Image.create(CROP.x * cols, CROP.y * rows, false, _strips[0].get_format())
	for i: int in _strips.size():
		@warning_ignore("integer_division")
		var cell: Vector2i = Vector2i(i % cols, i / cols) * CROP
		out.blit_rect(_strips[i], Rect2i(Vector2i.ZERO, CROP), cell)
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(_sheet.get_base_dir())
	Log.info("halves", "sheet %s (%s)" % [_sheet, error_string(out.save_png(_sheet))])
	_session.close()
	_session = null
	get_tree().quit(0)
