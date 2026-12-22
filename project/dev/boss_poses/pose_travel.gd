extends Node
## n43 weight: how a boss's body gets from one drawing to the next. The boss's own body view alone
## on a clear canvas (as pose_meter), each blow stepped tick by tick with a picture a tick round
## the four changes that matter (into the tell, into the strike, into the recovery, back to rest)
## and a perfect parry of it. Both arms of --weight-n43 in one run, on the same ticks.
## tools/bossart/travel.mjs reads the sheets: the outline's change per tick. Environment:
##   GTAI_TRAVEL_OUT=<abs dir>    <arm>/<blow>_<facing>.png (tiles, COLS a row) + travel.json
##   GTAI_TRAVEL_FACINGS=0,1,2    facings round the compass in eighths (0 = east, 2 = south)
##   GTAI_TRAVEL_BLOWS=<ids>      only these; GTAI_TRAVEL_ARMS=off,on

const NEEDS_WINDOW: bool = true
const SCHEMA: String = "gtai.boss-travel/1"
const PPM: float = 40.0
const SIZE: int = 440
const COLS: int = 12
const LIFT_M: float = 2.7
const REACH_M: float = 2.5
const STAND: Vector2 = Vector2(60.0, 0.0)
const SETTLE: int = 240
## Ticks pictured: before and after each change of state.
const BEFORE: int = 4
const AFTER: int = 12
const PARRY_TICKS: int = 40
const HOLD: int = 600

var _vp: SubViewport = SubViewport.new()
var _f: BossFight = null
var _body: BossView = null
var _tick: int = 0
var _shots: Array[Image] = []
var _notes: Array[Array] = []
var _sheets: Array[Dictionary] = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var out: String = OS.get_environment("GTAI_TRAVEL_OUT")
	var spec: BossSpec = BossSpec.shipped(StringName(LaunchArgs.value("--boss")))
	if spec == null or out == "":
		Log.error("travel", "needs --boss=<id> and GTAI_TRAVEL_OUT")
		get_tree().quit(2)
		return
	_vp.size = Vector2i(SIZE, SIZE)
	_vp.transparent_bg = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vp)
	for arm: String in _list("GTAI_TRAVEL_ARMS", "off,on"):
		WeightFlag.forced = int(arm == "on")
		var err: Error = DirAccess.make_dir_recursive_absolute(out.path_join(arm))
		assert(err == OK)
		await _arm(out, arm, spec.id)
	var file: FileAccess = FileAccess.open(out.path_join("travel.json"), FileAccess.WRITE)
	@warning_ignore("return_value_discarded")
	(
		file
		. store_string(
			(
				JSON
				. stringify(
					{
						"schema": SCHEMA,
						"boss": String(spec.id),
						"cell": SIZE,
						"cols": COLS,
						"ppm": PPM,
						"sheets": _sheets,
					}
				)
			)
		)
	)
	file.close()
	get_tree().quit(0)


func _arm(out: String, arm: String, id: StringName) -> void:
	var only: PackedStringArray = _list("GTAI_TRAVEL_BLOWS", "")
	var phase: int = -1
	_mount(id)  # the duel adds its own rows to the spec
	for b: PoseBlows.Blow in _by_phase(PoseBlows.of(_f.spec, "")):
		if not only.is_empty() and not only.has(String(b.id)):
			continue
		if b.phase != phase:
			_mount(id)
			phase = b.phase
		for o: String in _list("GTAI_TRAVEL_FACINGS", "0,1,2"):
			for parry: bool in [false, true]:
				await _take(b, o.to_int(), parry)
				_save(out, arm, "%s_%s%s" % [b.id, o, "_parry" if parry else ""])


static func _list(key: String, or_else: String) -> PackedStringArray:
	var v: String = OS.get_environment(key)
	return (or_else if v == "" else v).split(",", false)


static func _by_phase(blows: Array[PoseBlows.Blow]) -> Array[PoseBlows.Blow]:
	blows.sort_custom(func(a: PoseBlows.Blow, b: PoseBlows.Blow) -> bool: return a.phase < b.phase)
	return blows


func _mount(id: StringName) -> void:
	if _body != null:
		_body.queue_free()
	var spec: BossSpec = BossSpec.shipped(id)
	var rng: RngRegistry = RngRegistry.new(5)
	_f = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	_f.moves.bind(_f, rng)
	_f.brain = BossBrain.enrol(_f, rng.stream(spec.rng))
	if _f.brain.defence == null:
		var row: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(id)
		_f.brain.defence = BossDefence.new(row, _f.body.id)
		_f.brain.defence.own = BossDefenceOwn.of(id)
	_body = BossView.make(id)
	_body.fight = _f
	_body.scale = Vector2.ONE * SimConst.PX_PER_M / BossView.INK_PX_PER_M
	_vp.add_child(_body)


func _face(o: int) -> Vector2:
	return Vector2.from_angle(TAU * float(o) / 8.0)


## The same start for both arms: the phase's entrance run out, then a still stand.
func _reset(phase: int, o: int) -> void:
	_tick = 0
	_f.brain.defence.turned = -HOLD
	_f.brain.defence.earned = -HOLD
	_f.body.pos = Vector2.ZERO
	_f.start(phase)
	if _f.moves is TorqueMoves:
		(_f.moves as TorqueMoves).squared_at = -1  # the opening pose, on a clock set back
	var target: Vector2 = STAND + _face(o) * REACH_M
	while _f.state == BossFight.State.TRANSITION and _tick < 900:
		_step(target)
	_tick += SETTLE
	KrumpReel.hold(_f, SETTLE + HOLD)
	_step(target)
	_f.body.pos = STAND
	_f.body.facing = _face(o)
	_f.aim = _face(o)
	for i: int in 24:
		KrumpReel.hold(_f, HOLD)  # no blow of his own choice
		_step(target)
		_f.body.pos = STAND
		_f.body.facing = _face(o)
		await get_tree().process_frame


func _step(target: Vector2) -> void:
	_tick += 1
	@warning_ignore("return_value_discarded")
	_f.step(_tick, target, 0.6)


## One blow from the stand to the stand; `parry`: a perfect parry meets it on its second tick.
func _take(blow: PoseBlows.Blow, o: int, parry: bool) -> void:
	var a: BossAttack = _f.spec.attacks[blow.id]
	await _reset(blow.phase, o)
	var target: Vector2 = STAND + _face(o) * REACH_M
	var turns: Array[int] = [0, a.windup, a.windup + a.active, a.windup + a.active + a.recovery]
	var last: int = turns[3] + AFTER + 6
	if parry:
		turns = [a.windup]
		last = a.windup + 2 + PARRY_TICKS
	_f.begin(a, target)
	for t: int in last:
		if t > 0:
			_step(target)
		if parry and t == a.windup + 2:
			_turn()
		KrumpReel.hold(_f, HOLD)
		await get_tree().process_frame
		var near: bool = parry and t >= a.windup - 1
		for turn: int in turns:
			near = near or (t >= turn - BEFORE and t < turn + AFTER)
		if near:
			await _shot(t)


## The duel's own marks of a perfect parry, set by hand: his blow is turned and he is open.
func _turn() -> void:
	_f.brain.defence.turned = _f.now()
	_f.brain.defence.earned = _f.now()
	_f.state = BossFight.State.RECOVER
	_f.t = 0


func _shot(t: int) -> void:
	var k: float = PPM / SimConst.PX_PER_M
	var centre: Vector2 = Vector2(SIZE, SIZE) * 0.5 + Vector2(0.0, LIFT_M * PPM)
	_vp.canvas_transform = Transform2D(0.0, Vector2(k, k), 0.0, centre - _f.body.pos * PPM)
	await RenderingServer.frame_post_draw
	var image: Image = _vp.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	_shots.append(image)
	_notes.append([t, _f.state, _f.t])


func _save(out: String, arm: String, name: String) -> void:
	var rows: int = ceili(float(_shots.size()) / COLS)
	var sheet: Image = Image.create_empty(COLS * SIZE, rows * SIZE, false, Image.FORMAT_RGBA8)
	for i: int in _shots.size():
		var at: Vector2i = Vector2i(i % COLS, i / COLS) * SIZE
		sheet.blit_rect(_shots[i], Rect2i(0, 0, SIZE, SIZE), at)
	var err: Error = sheet.save_png(out.path_join("%s/%s.png" % [arm, name]))
	assert(err == OK)
	_sheets.append({"arm": arm, "name": name, "ticks": _notes.duplicate()})
	_shots.clear()
	_notes.clear()
