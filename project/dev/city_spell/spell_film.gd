extends Node
## n45 city-spell (dev): the picture of spell_probe: the game's free roam and the same walk through
## street `--film-street` (SpellStreets). The probe's seed s in street k is `--seed=<s + 100 k>`,
## `--film-walk=<s + k>`.
## Usage: node tools/film/take.mjs project/dev/city_spell/spell_film.tscn --out=<mp4> --unit=tick
##   --from=<tick> --seconds=12 -- --seed=101 --film-street=1 --film-walk=2 [--city-spell-n45=on]
##   [--film-at=<x,y>: he stands there instead, the same picture with the switch off and on]
##   [--film-cost=<s>: with run.mjs --windowed; logs the frame times after 3 s, then quits]

const KNOWN_FLAGS: PackedStringArray = ["--film-street", "--film-walk", "--film-at", "--film-cost"]
const WORLD: String = "res://boot/main.tscn"
const WARM_S: float = 3.0

var _cost_s: float = 0.0
var _from: int = 0
var _was: int = 0
var _frames: PackedFloat64Array = PackedFloat64Array()
var _city: CitySystem = null


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_cost_s = args.number("--film-cost", 0.0)
	if _cost_s > 0.0:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
	var main: Node = (load(WORLD) as PackedScene).instantiate()
	add_child(main)
	var world: World = main.get_node("World") as World
	var city: CitySystem = null
	var stage: RoamStage = null
	for sys: WorldSystem in world.loop()._systems:
		city = sys as CitySystem if sys is CitySystem else city
		stage = sys as RoamStage if sys is RoamStage else stage
	var street: int = roundi(args.number("--film-street", 1.0))
	var at: Vector2 = SpellStreets.start(city, street)
	var xy: PackedStringArray = args.text("--film-at").split(",")
	if xy.size() == 2:
		at = Vector2(xy[0].to_float(), xy[1].to_float())
	city.focus = at
	city.target = at
	city.body.pos = at
	stage.arena.rivet.pos = at
	stage.home = at
	var walk: SpellWalk = SpellWalk.new(stage, city, roundi(args.number("--film-walk", 1.0)))
	walk.walks = street < 20 and xy.size() != 2
	world.loop().set_input(walk)
	_city = city


func _process(_delta: float) -> void:
	if _cost_s <= 0.0:
		return
	var now: int = Time.get_ticks_usec()
	_from = now if _from == 0 else _from
	var at: float = (now - _from) / 1e6
	if at > WARM_S and _was > 0:
		@warning_ignore("return_value_discarded")
		_frames.append((now - _was) / 1000.0)
	elif at <= WARM_S:
		@warning_ignore("return_value_discarded")
		_city.take_stats()
	_was = now
	if at < WARM_S + _cost_s:
		return
	_frames.sort()
	var sum: float = 0.0
	for f: float in _frames:
		sum += f
	var us: PackedInt64Array = _city.take_stats()
	var n: int = _frames.size()
	var line: String = "%d frames, mean %.2f ms, p99 %.2f ms, over 25 ms %d; sim step %.0f us"
	var slow: int = n - _frames.bsearch(25.0)
	Log.info("spell", line % [n, sum / n, _frames[int(n * 0.99)], slow, float(us[2]) / us[3]])
	get_tree().quit()
