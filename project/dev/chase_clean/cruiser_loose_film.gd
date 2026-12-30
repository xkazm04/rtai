extends "res://dev/n39_vehicles/chase_probe.gd"
## n45 cruiser-loose (dev, windowed): chase_probe with the camera held on one place of the city
## (--chase-film-at=<x>:<y>, m), so a cruiser's crash is seen from the same spot with the switch off
## and on, while Rivet drives on. It writes a line a tick on every hunting cruiser near there.
## Usage: node tools/dev/run.mjs project/dev/chase_clean/cruiser_loose_film.tscn --windowed
##   --seed=2 --chase-film-at=953:901 --chase-film-from=980 --n45=on [--cruiser-loose-n45=off]

const NEAR_M: float = 14.0

var _view: CollectCallView = null
var _lock: Vector2 = Vector2.INF
var _seen: int = -1


func _ready() -> void:
	super()
	process_priority = -100  # before the view leans its camera
	var at: PackedStringArray = _args.text("--chase-film-at", "").split(":")
	if at.size() == 2:
		_lock = Vector2(float(at[0]), float(at[1]))


func _process(_delta: float) -> void:
	var tick: int = _driver.last_tick
	if _lock == Vector2.INF or tick < int(_args.number("--chase-film-from", 0.0)):
		return
	if _view == null:
		for n: Node in find_children("*", "Node", true, false):
			_view = n as CollectCallView if n is CollectCallView else _view
		Log.info("film", "camera: %s" % (_view != null))
	if _view != null:
		_view.city_lean_m = _lock - _city.focus - _view.city_view.rig.offset_px(1.0)
	if tick != _seen:
		_seen = tick
		_said(tick)


func _said(tick: int) -> void:
	var pu: VehiclePursuit = _world.vehicles.night.pursuit
	for id: int in pu.cars:
		var b: VehicleBody = VehiclePursuit.body(_world.vehicles, id)
		if b == null or b.pos.distance_to(_lock) > NEAR_M:
			continue
		var way: Array = [tick, id, b.pos.x, b.pos.y, rad_to_deg(b.head.angle())]
		way.append_array([b.vel.dot(b.head), b.slip, b.spin, str(pu.stalled(id))])
		var line: String = "%d car %d at %.2f,%.2f turned %.1f v %.2f slip %.2f spin %.2f stalled %s"
		Log.info("film", line % way)
