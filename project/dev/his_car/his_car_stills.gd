extends Node
## n45 his-car: the same frozen street with the switch off and on. The free roam as it launches,
## Rivet drives by the seeded escape driver; when SEDANS sand sedans are in the picture beside his
## the world stops, and the switch is drawn off and on and saved (--stills=<dir>, SHOTS times,
## GAP ticks apart). Then his car is drawn at LOSTS hp lost and burning, off and on.
## Usage: node tools/dev/run.mjs project/dev/his_car/his_car_stills.tscn --windowed --
##   --stills=<dir> --seed=6 [--sky-n39=dusk]

const KNOWN_FLAGS: PackedStringArray = ["--stills"]
const MAIN: String = "res://boot/main.tscn"
const BENCH_WORLD: Script = preload("res://dev/bench/bench_world.gd")
const SEDANS: int = 4
const SHOTS: int = 2
const GAP: int = 420
const FROM: int = 240
const LAST: int = 2400
const BURNS: float = 95.5  ## the last of LOSTS: half its fuse gone too
const LOSTS: PackedFloat64Array = [12.0, 35.0, 66.0, 95.0, BURNS]

var _dir: String = ""
var _world: World = null
var _view: VehicleView = null
var _shot: int = 0
var _next: int = FROM
var _busy: bool = false


func _ready() -> void:
	_dir = ArenaArgs.parse().text("--stills")
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(_dir)
	DriveStart.place_override = "toner_room"
	var main: Node = (load(MAIN) as PackedScene).instantiate()
	main.get_node("World").set_script(BENCH_WORLD)
	add_child(main)
	_world = main.get_node("World") as World
	var city: CitySystem = null
	for sys: WorldSystem in _world.loop()._systems:
		city = sys as CitySystem if sys is CitySystem else city
	var svc: VehicleService = _world.vehicles
	var parked: VehicleBody = svc.cars.back()
	@warning_ignore("return_value_discarded")
	svc.try_enter(parked.pos)
	var rng: RandomNumberGenerator = _world.context().rng.stream(&"escape_driver")
	_world.loop().set_input(CarEscapeDriver.new(svc, city.sim, rng))


func _exit_tree() -> void:
	DriveStart.place_override = ""


func _process(_delta: float) -> void:
	var now: int = _world.context().clock.tick()
	if _busy or now < _next or _world.vehicles.driving == null:
		return
	if _view == null:
		_view = find_children("*", "VehicleView", true, false)[0] as VehicleView
	if _sedans() >= SEDANS or now > LAST:
		_busy = true
		_stop(now)


## The sand sedans in the picture, his not counted.
func _sedans() -> int:
	var n: int = 0
	var size: Vector2 = get_viewport().get_visible_rect().size
	var to_px: Transform2D = _view.get_global_transform_with_canvas()
	for i: int in _view.cards._cds.size():
		@warning_ignore("integer_division")
		var art: int = int(_view.cards._cds[i].r) / _view.cards.cols()
		var p: Vector2 = to_px * _view.cards._xfs[i].origin
		n += 1 if art < 3 and Rect2(Vector2.ZERO, size).grow(-40.0).has_point(p) else 0
	return n - 1


func _stop(now: int) -> void:
	get_tree().paused = true
	_world.process_mode = Node.PROCESS_MODE_DISABLED
	process_mode = Node.PROCESS_MODE_ALWAYS
	var car: VehicleBody = _world.vehicles.driving
	var at: Vector2 = _view.get_global_transform_with_canvas() * (car.pos * SimConst.PX_PER_M)
	Log.info("hiscar", "still %d tick %d his %s sedans %d" % [_shot, now, at, _sedans()])
	for way: int in 2:
		_ways(way)
		await _save("s%d_%d" % [_shot, way])
	_shot += 1
	if _shot < SHOTS and now <= LAST:
		_ways(int(LaunchArgs.on(HisCar.FLAG)))
		_next = now + GAP
		get_tree().paused = false
		_world.process_mode = Node.PROCESS_MODE_ALWAYS
		_busy = false
		return
	for lost: float in LOSTS:
		car.hp_lost = lost
		car.state = _world.vehicles.rules.state_for(lost, false)
		car.fire_t = VehicleFuseLook.fuse_s() * 0.5 if lost == BURNS else -1.0
		for way: int in 2:
			_ways(way)
			await _save("d%d_%d" % [roundi(lost * 10.0), way])
	get_tree().quit(0)


## 0 the switch off, 1 on (30 frames, so the line has come).
func _ways(way: int) -> void:
	_view.his.live = way > 0
	for i: int in 30:
		_view._process(0.0)


func _save(name_of: String) -> void:
	for i: int in 2:
		await RenderingServer.frame_post_draw
	var err: Error = get_viewport().get_texture().get_image().save_png(
		_dir.path_join(name_of + ".png")
	)
	if err != OK:
		Log.error("hiscar", "cannot write to %s" % _dir)
