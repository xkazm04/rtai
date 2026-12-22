extends "res://dev/n40_roam/roam_probe.gd"
## n43 street (dev): a city corner under a camera that does not move. Rivet stands on the pavement;
## at `--street-heat-at` seconds the police want him and come, the bot fights them where he is, and
## at `--street-peace-at` they stop looking and those left go home. n40's probe (its log too), held
## still. Needs --n40=on (the fight on foot).
## Usage: node tools/dev/run.mjs project/dev/n43_street/street_city.tscn -- --n40=on --street-n43=on

const LEAN_M: Vector2 = Vector2(0.0, -1.0)

var _lock: Vector2 = Vector2.INF
var _view: CollectCallView = null
var _wanted: bool = false


func _ready() -> void:
	super._ready()
	if _input != null:
		_input.take = "stand"
	_view = _find(self)


static func _find(n: Node) -> CollectCallView:
	for c: Node in n.get_children():
		var hit: CollectCallView = c as CollectCallView
		hit = hit if hit != null else _find(c)
		if hit != null:
			return hit
	return null


func _process(_delta: float) -> void:
	super._process(0.0)  # n40's probe steps on the clock's tick, never on the frame
	if _stage == null or _tick < 0:
		return
	var s: float = _tick * SimClock.TICK_DT
	var calm: float = _args.number("--street-peace-at", 14.0)
	if not _wanted and s >= _args.number("--street-heat-at", 6.0):
		_wanted = true
		_raise()
	if s > calm:
		for sys: WorldSystem in _world.loop()._systems:
			if sys is CityHeat and _heat_level() > 0:
				(sys as CityHeat).meter.set_level(0)
		for h: Fighter in _stage.arena.hostiles.duplicate():
			if h.alive():
				_stage.arena.hostiles.erase(h)
	if _view != null:
		_lock = _stage.arena.rivet.pos + LEAN_M if _lock == Vector2.INF else _lock
		_view.city_lean_m = _lock - _stage.arena.rivet.pos


## The probe's line, with the sim's own state hash: the same with the street's life on and off.
func _line() -> Dictionary:
	var out: Dictionary = super._line()
	out["hash"] = _world.loop().state_hash().left(16)
	return out
