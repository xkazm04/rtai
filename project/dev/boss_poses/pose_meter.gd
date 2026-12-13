extends Node
## n39 bossart: the n38 x-tells silhouette measure (test_torque_silhouette) for EVERY boss. The
## boss's own body view is drawn alone on a clear canvas at 32 px/m, the fight stepped by hand:
## per blow and facing a cell at ticks 9 and 18 of the wind-up and at its last tick (round 2: one
## tick hid a tell that moves), the middle of the strike and the middle of the recovery, plus the
## idle stand per phase. tools/bossart/poses.mjs thresholds the alpha and
## counts the pixels that belong to only one of two outlines over their union. No floor, no
## Rivet, no FX layer, no camera: what is measured is the body. Environment:
##   GTAI_POSE_OUT=<abs dir>      windup(_b, _c).png, strike.png, recover.png, idle.png, cells.json
##   GTAI_POSE_PROBE=<probe.json> a take's probe: measure the blows that fight threw (else every
##                                 row of the boss's phase pools)
##   GTAI_POSE_FACINGS=<n>        facings round the compass (8)
## Flags after `--`: --boss=<id> and the duel flags as in a take.

const NEEDS_WINDOW: bool = true
const SCHEMA: String = "gtai.boss-poses/1"
const PPM: float = 32.0
const SIZE: int = 448
const SAMPLE: int = 9
## The canvas centre this far above the boss's soles (m), and the stand-in target's distance.
const LIFT_M: float = 2.0
const REACH_M: float = 2.5
## Where the boss stands for a cell: away from what its phase left at the start point (King's
## stalled car), which is not his body.
const STAND: Vector2 = Vector2(60.0, 0.0)
const SETTLE: int = 240
const IDLE_FRAMES: int = 10
const STAGES: Array[String] = ["windup", "windup_b", "windup_c", "strike", "recover"]

var _vp: SubViewport = SubViewport.new()
var _f: BossFight = null
var _body: BossView = null
var _tick: int = 0
var _facings: int = 8
var _sheets: Dictionary[String, Image] = {}
var _rows: Array[PoseBlows.Blow] = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var out: String = OS.get_environment("GTAI_POSE_OUT")
	var spec: BossSpec = BossSpec.shipped(StringName(LaunchArgs.value("--boss")))
	if spec == null or out == "":
		Log.error("poses", "needs --boss=<id> and GTAI_POSE_OUT")
		get_tree().quit(2)
		return
	if OS.get_environment("GTAI_POSE_FACINGS").to_int() > 0:
		_facings = OS.get_environment("GTAI_POSE_FACINGS").to_int()
	_vp.size = Vector2i(SIZE, SIZE)
	_vp.transparent_bg = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vp)
	_mount(spec.id)
	var blows: Array[PoseBlows.Blow] = PoseBlows.of(_f.spec, OS.get_environment("GTAI_POSE_PROBE"))
	var phases: Array[int] = []
	for b: PoseBlows.Blow in blows:
		if not phases.has(b.phase):
			phases.append(b.phase)
	var wide: int = SIZE * _facings
	for name: String in STAGES:
		_sheets[name] = Image.create_empty(wide, SIZE * blows.size(), false, Image.FORMAT_RGBA8)
	_sheets["idle"] = Image.create_empty(wide, SIZE * phases.size(), false, Image.FORMAT_RGBA8)
	for i: int in phases.size():
		if i > 0:
			_mount(spec.id)
		for o: int in _facings:
			_reset(phases[i], o)
			await _stand(o)
			await _shot("idle", i, o)
		for row: int in blows.size():
			for o: int in _facings if blows[row].phase == phases[i] else 0:
				await _blow(blows[row], row, o)
	_rows = blows
	_write(out, phases)
	get_tree().quit(0)


## A fresh fight and body per phase: what a phase leaves in the boss's own script (Krump out of
## his suit, King's stalled car) must not show in another phase's cells.
func _mount(id: StringName) -> void:
	if _body != null:
		_body.queue_free()
	var spec: BossSpec = BossSpec.shipped(id)
	var rng: RngRegistry = RngRegistry.new(5)
	_f = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	_f.moves.bind(_f, rng)
	_f.brain = BossBrain.enrol(_f, rng.stream(spec.rng))
	_body = BossView.make(id)
	_body.fight = _f
	_body.scale = Vector2.ONE * SimConst.PX_PER_M / BossView.INK_PX_PER_M
	_vp.add_child(_body)


func _face(o: int) -> Vector2:
	return Vector2.from_angle(TAU * float(o) / float(_facings))


## Every cell starts from the same tick, so what a view animates on the clock alone (Kronk's
## orbiting scrap) stands in the same place in every blow's cell and is not counted as a tell.
## A phase's entrance (King stepping down from the throne) is run out first, then SETTLE ticks
## pass in one brainless idle step so its dust has gone.
func _reset(phase: int, o: int) -> void:
	_tick = 0
	_f.body.pos = Vector2.ZERO
	_f.start(phase)
	var target: Vector2 = STAND + _face(o) * REACH_M
	while _f.state == BossFight.State.TRANSITION and _tick < 900:
		_step(target)
	var brain: BossBrain = _f.brain
	_f.brain = null
	_tick += SETTLE
	_step(target)
	_f.brain = brain
	_f.body.pos = STAND
	_f.body.facing = _face(o)
	_f.aim = _face(o)


## The idle stand: a few brainless idle ticks with a frame each (a rig is built and placed on
## the sim's ticks), too few for the phase's gap to roll a blow.
func _stand(o: int) -> void:
	var brain: BossBrain = _f.brain
	_f.brain = null
	for frame: int in IDLE_FRAMES:
		_step(_f.body.pos + _face(o) * REACH_M)
		_f.body.facing = _face(o)
		await get_tree().process_frame
	_f.brain = brain


func _step(target: Vector2) -> void:
	_tick += 1
	@warning_ignore("return_value_discarded")
	_f.step(_tick, target, 0.6)


func _blow(blow: PoseBlows.Blow, row: int, o: int) -> void:
	var a: BossAttack = _f.spec.attacks[blow.id]
	_reset(blow.phase, o)
	var target: Vector2 = STAND + _face(o) * REACH_M
	_f.begin(a, target)
	var last: int = maxi(a.windup - 1, 0)
	var at: int = mini(SAMPLE, last)
	var mid: int = mini(SAMPLE * 2, last)
	var steps: Array[int] = [at, mid - at, last - mid, a.windup - last + a.active / 2]
	steps.append(a.active - a.active / 2 + maxi(a.recovery / 2, 1))
	for s: int in STAGES.size():
		for i: int in steps[s]:
			_step(target)
			await get_tree().process_frame
		if o == 0 and not STAGES[s].contains("_"):
			blow.states.append(int(_f.state))
		await _shot(STAGES[s], row, o)


## One cell: the canvas centred LIFT_M above the boss's soles, the frame drawn, its pixels kept.
func _shot(sheet: String, row: int, o: int) -> void:
	var k: float = PPM / SimConst.PX_PER_M
	var centre: Vector2 = Vector2(SIZE, SIZE) * 0.5 + Vector2(0.0, LIFT_M * PPM)
	_vp.canvas_transform = Transform2D(0.0, Vector2(k, k), 0.0, centre - _f.body.pos * PPM)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = _vp.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	_sheets[sheet].blit_rect(image, Rect2i(0, 0, SIZE, SIZE), Vector2i(o * SIZE, row * SIZE))


func _write(out: String, phases: Array[int]) -> void:
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(out)
	for name: String in _sheets:
		var err: Error = _sheets[name].save_png(out.path_join("%s.png" % name))
		if err != OK:
			Log.error("poses", "%s.png: %s" % [name, error_string(err)])
	var doc: Dictionary = {
		"schema": SCHEMA,
		"boss": String(_f.spec.id),
		"cell": SIZE,
		"ppm": PPM,
		"facings": _facings,
		"blows": _rows.map(func(b: PoseBlows.Blow) -> Dictionary: return b.row()),
		"idle_phases": phases,
		"poses_on": BossPoseFlag.on(),
	}
	var file: FileAccess = FileAccess.open(out.path_join("cells.json"), FileAccess.WRITE)
	if file == null:
		Log.error("poses", "cannot write cells.json in %s" % out)
		return
	@warning_ignore("return_value_discarded")
	file.store_string(JSON.stringify(doc))
	file.close()
