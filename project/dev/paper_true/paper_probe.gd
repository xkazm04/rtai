extends Node
## n45 paper-true (dev, headless): is the WANTED paper thin while they shoot at him? Plays another
## chase scene as its child and steps two papers (HudWanted) beside it, tick by tick: `seen` asks
## what the paper asked before (CityHeat.seen), `held` what the level itself asks (its cooling
## clock stands). Reads, never steers. Counted in ticks while he is wanted:
##   thin        the signs are less than whole and blue: see-through, or grey (n45 paper-see)
##   thin_aimed  of these, an officer fired, or a blow took health, within the last second
## `drawn` is the game's own paper, there only in a run with a window (tools/film/take.mjs over this
## scene films and counts in one run); `sheet` its sheet alone, see-through for a body under it.
## `spans`: every thin stretch: [paper, from, to, aimed, in a car, metres to the nearest cruiser].
## Usage: node tools/dev/run.mjs paper_probe --fixed-fps=60 --paper-out=<abs .json>
##   [--paper-scene=chase|city] [--paper-until=<tick>] [--paper-wall=<s>] -- <the scene's flags>

const KNOWN_FLAGS: PackedStringArray = [
	"--paper-out",
	"--paper-scene",
	"--paper-until",
	"--paper-wall",
	"--drive",  # city_frames' own
	"--drive-heat",
	"--drive-seconds"
]
const SCENES: Dictionary[String, String] = {
	"chase": "res://dev/n39_vehicles/chase_probe.tscn",
	"city": "res://dev/bench/city_frames.tscn",
}
const AIMED_TICKS: int = 60

var _args: ArenaArgs = null
var _world: World = null
var _heat: CityHeat = null
var _stage: RoamStage = null
var _city: CitySystem = null
var _papers: Dictionary[String, HudWanted] = {}
var _drawn: HudWanted = null
var _guns: FootHuntMarks = FootHuntMarks.new()
var _tick: int = 0
var _hurt_at: int = -10000
var _count: Dictionary[String, int] = {"wanted": 0, "aimed": 0, "falls": 0}
var _level: int = 0
var _spans: Array[Array] = []
var _open: Dictionary[String, Array] = {}
var _hashes: PackedStringArray = []
var _from_ms: int = Time.get_ticks_msec()


func _ready() -> void:
	_args = ArenaArgs.parse()
	process_priority = 1000
	add_child((load(SCENES[_args.text("--paper-scene", "chase")]) as PackedScene).instantiate())
	_world = find_children("World", "", true, false)[0] as World
	for sys: WorldSystem in _world.loop()._systems:
		_city = sys as CitySystem if sys is CitySystem else _city
		_heat = sys as CityHeat if sys is CityHeat else _heat
		_stage = sys as RoamStage if sys is RoamStage else _stage
	@warning_ignore("return_value_discarded")
	_stage.arena.damaged.connect(_on_damaged)
	for node: Node in _world.find_children("HudWanted", "", true, false):
		_drawn = node as HudWanted
	for id: String in ["seen", "held", "drawn", "sheet"]:
		if id in ["seen", "held"]:
			_papers[id] = HudWanted.new()
		_count["thin " + id] = 0
		_count["thin_aimed " + id] = 0


func _exit_tree() -> void:
	for id: String in _papers:
		_papers[id].free()


func _on_damaged(who: Fighter, _a: float, _w: StringName, _at: Vector2, _k: float) -> void:
	if who == _stage.arena.rivet:
		_hurt_at = _world.context().clock.tick()


func _process(_delta: float) -> void:
	var now: int = _world.context().clock.tick()
	if now != _tick:
		_look(now, now - _tick)
		_tick = now
	var wall_s: float = (Time.get_ticks_msec() - _from_ms) / 1000.0
	if (
		now >= roundi(_args.number("--paper-until", 3600.0))
		or wall_s > _args.number("--paper-wall", 100.0)
	):
		_finish(wall_s)


func _look(now: int, ticks: int) -> void:
	_guns.guns(_stage, _city.sim.snapshot(), now)
	if now % 60 == 0:
		@warning_ignore("return_value_discarded")
		_hashes.append("%d %s" % [now, _world.loop().state_hash()])
	var level: int = _heat.meter.level
	_count["falls"] += 1 if level < _level else 0
	_level = level
	var aimed: int = ticks if now - maxi(_guns.fired_at, _hurt_at) <= AIMED_TICKS else 0
	_count["wanted"] += ticks if level > 0 else 0
	_count["aimed"] += aimed if level > 0 else 0
	for id: String in _papers:
		_papers[id].step(level, _heat.seen if id == "seen" else _held(), ticks)
		_note(id, level > 0 and _papers[id].grey > 0.0, ticks, aimed)
	if _drawn != null:
		var up: bool = level > 0 and _drawn.visible
		_note("drawn", up and (_drawn.grey > 0.0 or _drawn.modulate.a < 1.0), ticks, aimed)
		_note("sheet", up and _drawn.see.alpha < 1.0, ticks, aimed)


func _note(id: String, thin: bool, ticks: int, aimed: int) -> void:
	if not thin:
		@warning_ignore("return_value_discarded")
		_open.erase(id)
		return
	_count["thin " + id] += ticks
	_count["thin_aimed " + id] += aimed
	if not _open.has(id):
		_open[id] = [id, _tick, _tick, 0, _world.vehicles.driving != null, _cruiser_m()]
		_spans.append(_open[id])
	_open[id][2] = _tick + ticks
	_open[id][3] += aimed


## The level is not cooling: the clock of its next fall stands at nothing.
func _held() -> bool:
	if _heat.ladder != null:
		return _heat.ladder._progress == 0
	return _heat.meter._unseen_ticks == 0


func _cruiser_m() -> float:
	var best: float = 999.0
	var night: VehicleNight = _world.vehicles.night
	if night == null:
		return best
	for id: int in night.pursuit.cars:
		var b: VehicleBody = VehiclePursuit.body(_world.vehicles, id)
		if b != null:
			best = minf(best, b.pos.distance_to(_world.vehicles.world.player_pos()))
	return snappedf(best, 0.1)


func _finish(wall_s: float) -> void:
	set_process(false)
	var out: Dictionary = {"count": _count, "spans": _spans, "hashes": _hashes}
	out.merge({"rounds": _guns.rounds, "to": _tick, "wall_s": snappedf(wall_s, 0.1)})
	Log.info("paper", "paper: to %d in %.0f s: %s" % [_tick, wall_s, JSON.stringify(_count)])
	var f: FileAccess = FileAccess.open(_args.text("--paper-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(out, "", false) + "\n")
	if not OS.has_environment("GTAI_TAKE_SCENE"):  # a film ends by itself
		get_tree().quit(0 if ok else 1)
