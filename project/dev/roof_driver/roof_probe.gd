extends Node
## n45 roof-driver: is Rivet drawn on the car he drives? The free roam as it launches; he gets into
## a parked sedan GTAI_ROOF_DRIVES times (default 10), the seeded escape driver has the stick, and
## he leaves by each way in turn: `key` (standing), `rolling` (the key at speed), `blown` (the car
## blows up), `pulled` (as the police pull him out), `taken` (the car is gone with it). After every
## frame's views have run it asks what is drawn of him: his figures, the second print (RivetSeen).
## One `roof:` line a drive, one `roof-end:` line; GTAI_ROOF_LOG=1 writes the ticks round each exit.
## Usage: node tools/dev/run.mjs project/dev/roof_driver/roof_probe.tscn -- --seed=1

const KNOWN_FLAGS: PackedStringArray = []
const MAIN: String = "res://boot/main.tscn"
const BENCH_WORLD: Script = preload("res://dev/bench/bench_world.gd")
const WAYS: Array[StringName] = [&"key", &"rolling", &"blown", &"pulled", &"taken"]
const FIRST: int = 60
const ENTER_AT: int = 30
const LEAVE_AT: int = 210
const LAP: int = 300

var _drives: int = 10
var _log: bool = OS.has_environment("GTAI_ROOF_LOG")
var _world: World = null
var _stage: RoamStage = null
var _driver: CarEscapeDriver = null
var _start: VehicleBody = null
var _car: VehicleBody = null
var _spot: Vector2 = Vector2.ZERO
var _his: Array[Node] = []
var _tick: int = -1
var _left_at: int = -1
var _count: Dictionary[String, int] = {}
var _total: Dictionary[String, int] = {}
var _hashes: PackedStringArray = PackedStringArray()


func _ready() -> void:
	process_priority = 2000
	if OS.has_environment("GTAI_ROOF_DRIVES"):
		_drives = OS.get_environment("GTAI_ROOF_DRIVES").to_int()
	if DisplayServer.get_name() == "headless":
		get_window().size = Vector2i(1280, 720)
	DriveStart.place_override = "toner_room"
	var main: Node = (load(MAIN) as PackedScene).instantiate()
	main.get_node("World").set_script(BENCH_WORLD)
	add_child(main)
	_world = main.get_node("World") as World
	var city: CitySystem = null
	for sys: WorldSystem in _world.loop()._systems:
		city = sys as CitySystem if sys is CitySystem else city
		_stage = sys as RoamStage if sys is RoamStage else _stage
	var svc: VehicleService = _world.vehicles
	_driver = CarEscapeDriver.new(svc, city.sim, _world.context().rng.stream(&"escape_driver"))
	_world.loop().set_input(_driver)
	_start = svc.cars.back()
	_spot = _start.pos


func _exit_tree() -> void:
	DriveStart.place_override = ""


func _process(_delta: float) -> void:
	var now: int = _world.context().clock.tick()
	if now == _tick or now < FIRST:
		return
	_tick = now
	var lap: int = floori(float(now - FIRST) / LAP)
	var at: int = (now - FIRST) % LAP
	if at % 60 == 0:
		@warning_ignore("return_value_discarded")
		_hashes.append(_world.loop().state_hash())
	_look(at)
	if at == LAP - 1:
		_say(lap)
		if lap + 1 >= _drives:
			_end()
			return
	_play(lap, at)


## The hand between two ticks: a fresh car, in, and out again by this lap's way.
func _play(lap: int, at: int) -> void:
	var svc: VehicleService = _world.vehicles
	if at == 0 and lap > 0:
		svc.cars.erase(_car)
		_stage.arena.rivet.pos = _spot + _start.head.orthogonal() * -2.4
	elif at == ENTER_AT - 5 and lap > 0:
		_car = svc.spawn_parked(&"sedan", _spot, _start.head)
	elif at == ENTER_AT:
		_car = _start if lap == 0 else _car
		@warning_ignore("return_value_discarded")
		svc.try_enter(_car.pos)
	elif at == LEAVE_AT and svc.driving != null:
		_left_at = _tick
		_leave(svc, WAYS[lap % WAYS.size()])


func _leave(svc: VehicleService, way: StringName) -> void:
	var b: VehicleBody = svc.driving
	match way:
		&"blown":
			b.hp_lost = 1000.0
			b.state = VehicleBody.State.WRECK
		&"pulled":
			b.vel = Vector2.ZERO
			svc.finish_exit(b, VehiclePursuitHalt._way_out(svc, b))
		&"taken":
			svc.finish_exit(b, VehiclePursuitHalt._way_out(svc, b))
			svc.cars.erase(b)
		_:
			b.vel = b.vel if way == &"rolling" else Vector2.ZERO
			@warning_ignore("return_value_discarded")
			svc.exit()


func _look(at: int) -> void:
	var svc: VehicleService = _world.vehicles
	var figures: PackedStringArray = PackedStringArray()
	var twin: float = 0.0
	var twin_at: Vector2 = Vector2.INF
	if _his.is_empty():  # the pools are warm: his figures and the print stay the same nodes
		_his = _nodes(self).filter(_is_his)
	for n: Node in _his:
		if n is CutRig:
			var rig: CutRig = n as CutRig
			if rig.is_visible_in_tree():
				var p: Vector2 = rig.global_position / SimConst.PX_PER_M
				var from: String = "stage" if rig.actor_id == _stage.arena.rivet.id else "door"
				figures += PackedStringArray(
					["%s %.2f z%d %s" % [from, rig.modulate.a, rig.z_index, p]]
				)
		elif n is RivetSeen:
			for t: Sprite2D in (n as RivetSeen)._twins:
				if t.visible:
					twin = maxf(twin, t.self_modulate.a)
					twin_at = t.global_position / SimConst.PX_PER_M
	var seated: bool = svc.driving != null
	_add("seated", seated)
	_add("print_at_wheel", seated and twin > 0.0)
	_add("figure_at_wheel", seated and not figures.is_empty() and at > ENTER_AT + 20)
	var over: bool = _car != null and twin > 0.0 and twin_at.distance_to(_car.pos) < 1.2
	_add("print_on_car_after", not seated and at > LEAVE_AT and over)
	_add("print_on_car", over and at > ENTER_AT)
	_add("blank_getting_in", seated and figures.is_empty() and at < ENTER_AT + 8)
	_add("two_of_him", figures.size() > 1)
	_add("none_on_foot", not seated and figures.is_empty())
	_add("foot_no_print", not seated and twin == 0.0)
	var near: bool = absi(at - ENTER_AT - 8) < 14 or absi(at - LEAVE_AT - 12) < 18
	if _log and near and _car != null:
		var said: Array = [_tick, at, seated, twin, twin_at, _car.pos, ", ".join(figures)]
		Log.info("roof", "tick %d (%d) seated %s print %.2f %s car %s | %s" % said)


func _is_his(n: Node) -> bool:
	var rig: CutRig = n as CutRig
	return n is RivetSeen or (rig != null and rig.plan != null and rig.plan.art_dir == "rivet")


func _nodes(of: Node) -> Array[Node]:
	var out: Array[Node] = [of]
	for c: Node in of.get_children():
		out.append_array(_nodes(c))
	return out


func _add(what: String, yes: bool) -> void:
	_count[what] = _count.get(what, 0) + (1 if yes else 0)


func _say(lap: int) -> void:
	Log.info("roof", "roof: drive %d %s %s" % [lap + 1, WAYS[lap % WAYS.size()], _count])
	for k: String in _count:
		_total[k] = _total.get(k, 0) + _count[k]
	_count.clear()


func _end() -> void:
	set_process(false)
	Log.info("roof", "roof-end: %s state %s" % [_total, "".join(_hashes).md5_text()])
	get_tree().quit(0)
