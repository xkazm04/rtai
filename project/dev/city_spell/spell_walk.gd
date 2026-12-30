class_name SpellWalk
extends InputSource
## n45 city-spell (dev): the stick of a player who looks at the city: along the pavement for WALK_S,
## then he stands for STAND_S; at a corner he goes round it or over the road, when no car comes. The
## same seed walks the same way in the same city.

const WALK_S: float = 9.0
const STAND_S: float = 5.0
const LOOK_TICKS: int = 6
const STUCK_LOOKS: int = 8
const STUCK_M: float = 0.5
const AHEAD_M: float = 1.6
const CAR_M: float = 16.0
const WAYS: Array[Vector2] = [Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1)]

## false: he stands where he is.
var walks: bool = true
var _stage: RoamStage
var _city: CitySystem
var _way: int = 0
var _turns: int = 0
var _seed: int = 0
var _over: bool = false
var _wait: bool = false
var _was: PackedVector2Array = PackedVector2Array()


func _init(stage: RoamStage, city: CitySystem, seed_value: int) -> void:
	_stage = stage
	_city = city
	_seed = seed_value
	_way = 0 if seed_value % 2 == 1 else 2


func sample(tick: int) -> TickInput:
	var t: float = fposmod(tick * SimClock.TICK_DT, WALK_S + STAND_S)
	if not walks or (t >= WALK_S and not _over):
		_was.clear()
		return TickInput.new()
	if tick % LOOK_TICKS == 0:
		_look()
	if _wait:
		return TickInput.new()
	var stick: Vector2 = WAYS[_way] * TickInput.AXIS_MAX
	return TickInput.new(0, roundi(stick.x), roundi(stick.y))


func _look() -> void:
	var at: Vector2 = _stage.arena.rivet.pos
	_wait = false
	@warning_ignore("return_value_discarded")
	_was.append(at)
	if _was.size() > STUCK_LOOKS:
		var stuck: bool = _was[0].distance_to(at) < STUCK_M
		_was = _was.slice(1)
		if stuck:
			_turn(at)
			return
	var ahead: int = _cell(at, _way)
	if ahead == SimConst.C_WALK:
		_over = false
	elif ahead == SimConst.C_LANE or ahead == SimConst.C_PARK:
		if _over:
			return
		_turns += 1
		if (_seed + _turns) % 3 == 0:
			_turn(at)
		elif _car_near(at):
			_turns -= 1
			_wait = true
			_was.clear()
		else:
			_over = true
	else:
		_turn(at)


## To the side where the pavement goes on, else back.
func _turn(at: Vector2) -> void:
	_was.clear()
	_over = false
	var first: int = 1 if (_seed + _turns) % 2 == 0 else 3
	for by: int in [first, 4 - first, 2]:
		if _cell(at, (_way + by) % 4) == SimConst.C_WALK:
			_way = (_way + by) % 4
			return
	_way = (_way + 1) % 4


func _cell(at: Vector2, way: int) -> int:
	var p: Vector2 = at + WAYS[way] * AHEAD_M
	return _city.sim.cell_at(p.x, p.y)


func _car_near(at: Vector2) -> bool:
	for r: PackedFloat64Array in SpellEyes.cars_of(_city, at, CAR_M):
		if r[5] > 1.0:
			return true
	return false
