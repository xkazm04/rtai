extends Node
## n43 light: the turntable of a lamp shadow: one street lamp walks round Rivet in eight steps (a
## still each, cropped on him) at dusk in the dev arena. GTAI_SHEET_OUT=<abs dir>: turn_<deg>.png.

const ARENA: String = "res://dev/arena/arena.tscn"
const NEEDS_WINDOW: bool = true
const FROM_TICK: int = 90
const STEP_TICKS: int = 30
const RADIUS_M: float = 3.2
const CROP: Vector2i = Vector2i(320, 280)

var game: ArenaGame = null
var out_dir: String = OS.get_environment("GTAI_SHEET_OUT")
var _handle: int = -1
var _step: int = -1


func _ready() -> void:
	process_priority = -50
	game = (load(ARENA) as PackedScene).instantiate() as ArenaGame
	add_child(game)


func _process(_delta: float) -> void:
	var tick: int = game.session.tick()
	if tick < FROM_TICK:
		return
	var lights: LightLayer = game.view.print_stage.lights
	var rivet: Fighter = game.session.stage.arena.rivet
	var step: int = (tick - FROM_TICK) / STEP_TICKS
	if step >= 8:
		get_tree().quit()
		return
	var a: float = step * PI * 0.25
	var at: Vector2 = (rivet.pos + Vector2.from_angle(a) * RADIUS_M) * SimConst.PX_PER_M
	if _handle < 0:
		lights.set_grade(&"dusk")
		_handle = lights.add(&"lamp_disc", at, 0.0, tick)
	lights.move(_handle, at, 0.0)
	if (tick - FROM_TICK) % STEP_TICKS == STEP_TICKS - 2 and step != _step:
		_step = step
		_grab(step, rivet.pos * SimConst.PX_PER_M)


func _grab(step: int, at: Vector2) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	var layer: CanvasLayer = game.view.print_stage.actor_layer()
	var mid: Vector2i = Vector2i(layer.get_final_transform() * at) - CROP / 2 - Vector2i(0, 20)
	var err: Error = image.get_region(Rect2i(mid, CROP)).save_png(
		out_dir.path_join("turn_%03d.png" % (step * 45))
	)
	if err != OK:
		Log.error("turntable", error_string(err))
