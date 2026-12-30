class_name OrderRun
extends Node
## One stretch of the city for OrderCount: the game as it is launched with a seed, a start and
## hands of its own, looked at every EVERY ticks. Emits done with its counts.

signal done(counts: Dictionary)

const WORLD: String = "res://boot/main.tscn"
const SEEDED: Script = preload("res://dev/draw_order/order_world.gd")
const RAISE_TICK: int = 60
const EVERY: int = 15
const STILLS: int = 8
const CROP: Vector2i = Vector2i(320, 240)

var take: String = "walk"
var seed_value: int = 1
var place: String = "toner_room"
var end_tick: int = 1800
var out_dir: String = ""
var _world: World = null
var _heat: CityHeat = null
var _city: CitySystem = null
var _eyes: DoctorEyes = DoctorEyes.new()
var _cards: OrderCards = OrderCards.new()
var _tally: OrderTally = OrderTally.new()
var _course: PackedStringArray = []
var _open: bool = false
var _last: int = 0
var _raised: bool = false
var _fresh: Array[Dictionary] = []
var _seen: Dictionary[String, bool] = {}


## Rivet's stick of the scene doctor without its first eight still seconds.
class Walk:
	extends DoctorWalk

	func sample(tick: int) -> TickInput:
		return super.sample(tick + STAND_TICKS)


func _ready() -> void:
	process_priority = 1000  # after the scene: what this frame draws
	DriveStart.place_override = place
	SEEDED.set("pick", seed_value)
	var main: Node = (load(WORLD) as PackedScene).instantiate()
	main.get_node("World").set_script(SEEDED)
	add_child(main)
	_world = main.get_node("World") as World
	var stage: RoamStage = null
	for sys: WorldSystem in _world.loop()._systems:
		_city = sys as CitySystem if sys is CitySystem else _city
		_heat = sys as CityHeat if sys is CityHeat else _heat
		stage = sys as RoamStage if sys is RoamStage else stage
	_world.loop().set_input(_hands(stage))
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_drawn)


func _hands(stage: RoamStage) -> InputSource:
	if take == "drive":
		return _wheel()
	if take == "chase":
		_city.spawner.targets = CityTargets.street(80, 0, 0)
		var bot: RoamTakeInput = RoamTakeInput.new(stage, stage.pilot.actions, &"average", false)
		bot.take = "chase"
		return bot
	var city: CitySystem = _city
	return Walk.new(func() -> Vector2: return city.target, seed_value)


func _wheel() -> InputSource:
	var svc: VehicleService = _world.vehicles
	var parked: VehicleBody = svc.cars.back()
	@warning_ignore("return_value_discarded")
	svc.try_enter(parked.pos)
	var rng: RandomNumberGenerator = _world.context().rng.stream(&"escape_driver")
	var driver: CarEscapeDriver = CarEscapeDriver.new(svc, _city.sim, rng)
	driver.tally = CarChaseTally.new()
	var heat: CityHeat = _heat
	driver.tally.heat = func() -> int: return heat.meter.level
	return driver


func _process(_delta: float) -> void:
	if not _open:
		_open = _eyes.open(self) and not _eyes.view.warming
		return
	var tick: int = _eyes.tick()
	if tick >= RAISE_TICK and not _raised:
		_raised = true
		if take != "walk" or seed_value % 2 == 0:
			_heat.last_seen = _city.target
			_heat.ever_seen = true
			_heat.meter.set_level(3 if take == "drive" else 2)
	if tick >= end_tick:
		_finish()
	elif tick > _last and tick % EVERY == 0:
		_last = tick
		_look(tick)


func _look(tick: int) -> void:
	var s: DoctorSample = _eyes.sample(self)
	for c: VehicleCards in _eyes.cards:
		if is_instance_valid(c) and c.is_visible_in_tree() and c.cull:
			_cards.bind(c)
	if not _cards.ready():
		return
	var from: int = _tally.rows.size()
	_tally.see(s, _cards, _rig)
	if tick % 60 == 0:
		@warning_ignore("return_value_discarded")
		_course.append(_world.loop().state_hash())
	for row: Dictionary in _tally.rows.slice(from):
		var key: String = "%s|%s|%s" % [row["kind"], row["car"], row["who"]]
		if not _seen.has(key) and _seen.size() < STILLS:
			_seen[key] = true
			_fresh.append(row)


func _rig(slot: int) -> CutRig:
	var cars: CityVehicleWorld = _world.vehicles.world as CityVehicleWorld
	return cars.characters.rigs.rig_for(slot)


func _drawn() -> void:
	if _fresh.is_empty():
		return
	var image: Image = get_viewport().get_texture().get_image()
	for row: Dictionary in _fresh:
		var foot: Vector2 = row["foot"]
		var p: Vector2 = _eyes.to_pixel(foot, image.get_size())
		var corner: Vector2i = Vector2i(p) - CROP / 2
		corner = corner.clamp(Vector2i.ZERO, image.get_size() - CROP)
		var file: String = (
			"%s%d_%05d_%s_%s.png" % [take, seed_value, _last, row["kind"], row["drawing"]]
		)
		row["still"] = file
		if image.get_region(Rect2i(corner, CROP)).save_png(out_dir.path_join(file)) != OK:
			Log.error("order", "cannot write %s" % file)
	_fresh.clear()


func _finish() -> void:
	set_process(false)
	RenderingServer.frame_post_draw.disconnect(_drawn)
	var counts: Dictionary = {
		"run": "%s%d" % [take, seed_value],
		"place": place,
		"looks": _tally.looks,
		"pairs_front": _tally.pairs_front,
		"pairs_behind": _tally.pairs_behind,
		"course": _course,
		"rows": _tally.rows,
	}
	done.emit(counts)
