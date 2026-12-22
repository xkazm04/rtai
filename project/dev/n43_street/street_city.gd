extends "res://dev/n40_roam/roam_probe.gd"
## n43 street (dev): a city corner under a camera that does not move. Rivet stands on the pavement;
## at HEAT_S the police want him and come, the bot fights them where he is, and
## at PEACE_S they stop looking and those left go home. n40's probe (its log too), held
## still. Needs --n40=on (the fight on foot).
## Usage: node tools/dev/run.mjs project/dev/n43_street/street_city.tscn -- --n40=on
##   --street-n43=on --roam-take=stand --roam-seconds=22

const HEAT_S: float = 3.0
const PEACE_S: float = 9.5
const LEAN_M: Vector2 = Vector2(0.0, -1.0)
const BESIDE_M: float = 2.0
const LINE_M: float = 0.6

var _lock: Vector2 = Vector2.INF
var _view: CollectCallView = null
var _wanted: bool = false
## Person-ticks in the open within BESIDE_M of a foe, and on the line from Rivet to the nearest.
var _beside: int = 0
var _on_line: int = 0


func _ready() -> void:
	super._ready()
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
	var calm: float = PEACE_S
	if not _wanted and s >= HEAT_S:
		_wanted = true
		_raise()
	if s > calm:
		for sys: WorldSystem in _world.loop()._systems:
			if sys is CityHeat and _heat_level() > 0:
				(sys as CityHeat).meter.set_level(0)
		if _stage.pocket.open:
			_stage.pocket._close(_stage, &"escaped")
	_count_bystanders()
	if _view != null:
		_lock = _stage.arena.rivet.pos + LEAN_M if _lock == Vector2.INF else _lock
		_view.city_lean_m = _lock - _stage.arena.rivet.pos


## Who is where he should not be this frame, against the fight's living foes.
func _count_bystanders() -> void:
	var life: StreetLife = find_child("StreetLife", true, false) as StreetLife
	if life == null or life.env.foes.is_empty():
		return
	var rivet: Vector2 = life.env.rivet
	var foe: Vector2 = StreetRoute.nearest(rivet, life.env.foes)
	for place: StreetPlace in life.places:
		for p: StreetPerson in place.people:
			if p.hidden():
				continue
			_beside += int(life.env.foe_near(p.pos, BESIDE_M))
			var at: Vector2 = Geometry2D.get_closest_point_to_segment(p.pos, rivet, foe)
			_on_line += int(at.distance_to(p.pos) < LINE_M * SimConst.PX_PER_M)


## The probe's line, with the sim's own state hash: the same with the street's life on and off.
func _line() -> Dictionary:
	var out: Dictionary = super._line()
	out["hash"] = _world.loop().state_hash().left(16)
	var life: Node = find_child("StreetLife", true, false)
	if life == null and StreetLife.on():
		Log.error("street", "--street-n43 is on and no StreetLife was built (headless?): no proof")
	out["life"] = life != null
	out["beside"] = _beside
	out["on_line"] = _on_line
	return out
