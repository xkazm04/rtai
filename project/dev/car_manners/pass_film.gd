extends Node
## n45 swing-back (dev): the picture of pass_probe: the game's free roam, a sedan parked in the lane
## of street `--film-street` (MannersStreets), Rivet at the kerb beyond it. The log names each
## stand-off over 5 s with its tick. `--swing-back-n45=on` = the cars get home.
## Usage: node tools/film/take.mjs project/dev/car_manners/pass_film.tscn --out=<mp4> --unit=tick
##   --from=<tick> --seconds=10 -- --seed=1 --film-street=1 [--film-until=<tick>: it quits and
##   names every near miss] [--film-mode=<mode of set_swing_back>, else the flag]

const KNOWN_FLAGS: PackedStringArray = ["--film-street", "--film-until", "--film-mode"]
const WORLD: String = "res://boot/main.tscn"
const KERB: Vector2 = Vector2(13.0, 5.0)

var _tally: PassTally = null
var _city: CitySystem = null
var _world: World = null
var _until: int = 0
var _said: int = 0
var _seen: int = -1


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_until = roundi(args.number("--film-until", 0.0))
	var main: Node = (load(WORLD) as PackedScene).instantiate()
	add_child(main)
	_world = main.get_node("World") as World
	var stage: RoamStage = null
	for sys: WorldSystem in _world.loop()._systems:
		_city = sys as CitySystem if sys is CitySystem else _city
		stage = sys as RoamStage if sys is RoamStage else stage
	if args.text("--film-mode") != "":
		_city.sim.set_swing_back(int(args.text("--film-mode")))
	var mark: Vector2 = MannersStreets.spot(_city, roundi(args.number("--film-street", 1.0)))
	var at: Vector2 = mark + KERB
	_city.focus = at
	_city.target = at
	_city.body.pos = at
	stage.arena.rivet.pos = at
	stage.home = at
	@warning_ignore("return_value_discarded")
	_world.vehicles.spawn_parked(&"sedan", mark, Vector2.RIGHT)
	_world.loop().set_input(YieldHands.new(stage, at, "stand"))
	_tally = PassTally.new(mark)


func _process(_delta: float) -> void:
	var tick: int = _world.context().clock.tick()
	if tick - _seen < PassTally.EVERY:
		return
	_seen = tick
	_tally.see(_city.sim.snapshot(), tick)
	if _tally.worst.size() > _said:
		_said = _tally.worst.size()
		Log.info("manners", _tally.worst[-1])
	if _until > 0 and tick >= _until:
		Log.info("manners", "past %d, tick %d" % [_tally.waits.size(), tick])
		Log.info("manners", JSON.stringify(_tally.near.to_dict()))
		get_tree().quit()
