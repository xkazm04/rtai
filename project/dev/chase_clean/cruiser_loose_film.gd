extends "res://dev/n39_vehicles/chase_probe.gd"
## n45 cruiser-loose (dev, windowed): chase_probe with the camera on one hunting cruiser: from tick
## --chase-film-from it stands over the place where cruiser
## --chase-film-id is then, while Rivet drives on.
## Usage: node tools/dev/run.mjs cruiser_loose_film --windowed --seed=5 --chase-film-id=2
##   --chase-film-from=785
##   --n45=on [--cruiser-loose-n45=off]

var _view: CityView = null
var _place: Vector2 = Vector2.INF


func _ready() -> void:
	super()
	process_priority = -100  # before the city's view places its camera
	for n: Node in find_children("*", "Node2D", true, false):
		_view = n as CityView if n is CityView else _view


func _process(_delta: float) -> void:
	if _done or _driver.last_tick < int(_args.number("--chase-film-from", 0.0)):
		return
	if _place == Vector2.INF:
		var b: VehicleBody = VehiclePursuit.body(
			_world.vehicles, int(_args.number("--chase-film-id", 2.0))
		)
		if b == null:
			return
		_place = b.pos
	_view.kick_px = (
		(_place - _city.focus) * SimConst.PX_PER_M - _view.rig.offset_px(SimConst.PX_PER_M)
	)
