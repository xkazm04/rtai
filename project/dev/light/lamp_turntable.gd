extends Node
## n43 light: the turntable of a lamp shadow. A boss fight is stopped at FREEZE (the kick), the
## room's own lights are put out and one street lamp walks round the pair in eight steps, a still
## each, cropped on them. GTAI_SHEET_OUT=<abs dir>: turn_<deg>.png.

const ARENA: String = "res://dev/arena/arena.tscn"
const NEEDS_WINDOW: bool = true
const FREEZE: int = 116
const RADIUS_M: float = 4.5
const CROP: Vector2i = Vector2i(400, 340)
## The bodies stand up the page from their ground points.
const CROP_UP: Vector2i = Vector2i(30, 60)

var game: ArenaGame = null
var out_dir: String = OS.get_environment("GTAI_SHEET_OUT")
var _started: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 200
	game = (load(ARENA) as PackedScene).instantiate() as ArenaGame
	game.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(game)


func _process(_delta: float) -> void:
	if not _started and game.session.tick() >= FREEZE:
		_started = true
		_turn()


func _turn() -> void:
	get_tree().paused = true
	var page: PrintStage = game.view.print_stage
	var lights: LightLayer = page.lights
	LampShadows.on_layer(page.actor_layer()).process_mode = Node.PROCESS_MODE_ALWAYS
	lights.pool.used.fill(0)
	lights.set_grade(&"dusk")
	var hook: BossHook = null
	for h: ArenaHook in game.session.stage.hooks:
		hook = h as BossHook if h is BossHook else hook
	var mid: Vector2 = (hook.fight.body.pos + hook.rivet_pos()) * 0.5
	var lamp: int = lights.add(&"lamp_disc", mid * SimConst.PX_PER_M, 0.0, lights.last_tick)
	var world_px: Vector2 = Vector2.ZERO
	for i: int in 8:
		var at: Vector2 = mid + Vector2.from_angle(i * PI * 0.25) * RADIUS_M
		lights.move(lamp, at * SimConst.PX_PER_M, 0.0)
		for t: int in 40:
			lights.step(lights.last_tick + 1, world_px)
			await get_tree().process_frame
		await _grab(i * 45, mid * SimConst.PX_PER_M)
	get_tree().quit()


func _grab(deg: int, at: Vector2) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	var layer: CanvasLayer = game.view.print_stage.actor_layer()
	var mid: Vector2i = Vector2i(layer.get_final_transform() * at) - CROP / 2 - CROP_UP
	var err: Error = image.get_region(Rect2i(mid, CROP)).save_png(
		out_dir.path_join("turn_%03d.png" % deg)
	)
	if err != OK:
		Log.error("turntable", error_string(err))
