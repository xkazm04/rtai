extends Node2D
## wk 05 GA-21 stills: five cards of the same car under --car-combat on a paving matte, left to
## right the fuse at 0.3 s (smoke and a lick), 1.6 s and 3.2 s (the bonnet flame growing),
## 3.7 s (the flare), and a blown wreck with its debris; at 32 and 64 px/m, p70 and p55.
## `--car-combat=off` draws the before: on a stage, no fire on a fuse, no debris, no fade.
## Usage: godot --rendering-driver d3d12 --position 0,1440 --path project
##   res://dev/view/car_fuse_stills.tscn -- --out=<abs dir> [--car-combat=on|off]

const KNOWN_FLAGS: PackedStringArray = ["--out"]
const FUSE_T: Array[float] = [0.3, 1.6, 3.2, 3.7]
const GAP_M: float = 5.0
const PAVING: Color = Color("#D9CFBB")

var _out: String = ""
var _svc: VehicleService = VehicleService.new()
var _cars: Array[VehicleBody] = []
var _cam: Camera2D = Camera2D.new()


func _ready() -> void:
	_out = ArenaArgs.parse().text("--out")
	if _out.is_empty() or not _out.is_absolute_path():
		printerr("car_fuse_stills needs --out=<absolute dir>")
		get_tree().quit(2)
		return
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(_out)
	RenderingServer.set_default_clear_color(PAVING)
	for i: int in FUSE_T.size() + 1:
		var b: VehicleBody = VehicleBody.new(
			i + 1, VehicleProfile.new(), Vector2(i * GAP_M, 0), Vector2.RIGHT
		)
		_cars.append(b)
	_svc.cars = _cars
	add_child(_cam)
	_cam.position = Vector2(2.0 * GAP_M, 0.0) * SimConst.PX_PER_M
	var ok: bool = true
	for view: String in ["tilt70", "tilt"]:
		ViewMode._shared = ViewMode.of(view)
		for ppm: int in [32, 64]:
			ok = await _shot(view, ppm) and ok
	get_tree().quit(0 if ok else 1)


func _shot(view: String, ppm: int) -> bool:
	for c: Node in get_children():
		if c is VehicleStageCards:
			c.queue_free()
	await get_tree().process_frame
	_pose()
	var cards: VehicleStageCards = VehicleStageCards.attach(self, _list)
	var wrecks: VehicleWrecks = VehicleFuseLook.attach_fire(cards, _svc)
	cards._wrecks = wrecks
	_cam.zoom = Vector2.ONE * float(ppm) / SimConst.PX_PER_M
	for i: int in 6:
		await get_tree().process_frame
		_cam.position = cards.transform * (Vector2(2.0 * GAP_M, 0.5) * SimConst.PX_PER_M)
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = _out.path_join("car_fuse_%s_%dppm.png" % [view, ppm])
	return img.save_png(path) == OK


func _pose() -> void:
	for i: int in FUSE_T.size():
		_cars[i].state = VehicleBody.State.D2
		_cars[i].fire_t = FUSE_T[i]
	var w: VehicleBody = _cars[-1]
	w.state = VehicleBody.State.WRECK
	w.wreck_t = 2.0


func _list() -> Array[VehicleBody]:
	return _cars
