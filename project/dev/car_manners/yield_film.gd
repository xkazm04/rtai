extends Node
## n45 car-manners (dev): the picture of yield_probe: the game's free roam, Rivet on foot in the
## lane of street `--film-street` (MannersStreets), YieldHands at the stick. `--traffic-yields` on
## the line = cars brake for him.
## Usage: node tools/film/take.mjs project/dev/car_manners/yield_film.tscn --out=<mp4> --unit=tick
##   --from=<tick> --seconds=10 -- --seed=1 --film-street=3 [--film-take=stand] [--traffic-yields]

const KNOWN_FLAGS: PackedStringArray = ["--film-street", "--film-take"]
const WORLD: String = "res://boot/main.tscn"

var _knocks: int = 0


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var main: Node = (load(WORLD) as PackedScene).instantiate()
	add_child(main)
	var world: World = main.get_node("World") as World
	var city: CitySystem = null
	var stage: RoamStage = null
	for sys: WorldSystem in world.loop()._systems:
		city = sys as CitySystem if sys is CitySystem else city
		stage = sys as RoamStage if sys is RoamStage else stage
	var mark: Vector2 = MannersStreets.spot(city, roundi(args.number("--film-street", 3.0)))
	city.focus = mark
	city.target = mark
	city.body.pos = mark
	stage.arena.rivet.pos = mark
	stage.home = mark
	world.loop().set_input(YieldHands.new(stage, mark, args.text("--film-take", "stand")))
	var on_knock: Callable = func(_h: Vector2, v: float, _d: float) -> void:
		_knocks += 1
		var tick: int = world.context().clock.tick()
		Log.info("manners", "car hits Rivet: %d, tick %d, %.1f m/s" % [_knocks, tick, v])
	assert(Events.rivet_knocked.connect(on_knock) == OK)
