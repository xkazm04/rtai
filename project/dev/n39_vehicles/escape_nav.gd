class_name CarEscapeNav
extends RefCounted
## The escape driver's road sense (dev): which road the car is on (an axis direction 0..3 east,
## south, west, north and the road's centre line), the next junction ahead on it, and the way
## picked there (a seeded draw among the exits that are roads; never back the way it came unless
## the road ends). Reads the sim's 8 m tile map only. The driver asks for a point on the line
## ahead (lane_point) and how far the turn is (to_turn).

const TILE: float = 8.0
const DIRS: Array[Vector2] = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]
## The driving lane's offset from the road centre, on the axis across the road (right-hand side).
const LANE_OFF: Array[float] = [2.0, -2.0, -2.0, 2.0]
const SCAN_M: float = 150.0
## Weights of the draw at a junction: straight on, a turn, and a turn with a police car close.
const W_STRAIGHT: float = 2.0
const W_TURN: float = 1.3
const W_TURN_PRESSED: float = 3.5

var sim: CitySimBackend = null
var rng: RandomNumberGenerator = null
var dir: int = 0
## The road's centre line: y for an east-west road, x for a north-south one.
var road_c: float = 0.0
## The junction ahead (its centre) and the way out of it; INF = none found (the road ends at
## `end_m` metres ahead, or runs on past the scan).
var junction: Vector2 = Vector2.INF
var next_dir: int = 0
var end_m: float = INF
var turns: int = 0
var u_turns: int = 0
var _taken: Vector2 = Vector2.INF


func _init(p_sim: CitySimBackend, p_rng: RandomNumberGenerator) -> void:
	sim = p_sim
	rng = p_rng


## Takes the road under `pos` along the axis nearest `head`.
func start(pos: Vector2, head: Vector2) -> void:
	if absf(head.x) >= absf(head.y):
		dir = 0 if head.x >= 0.0 else 2
	else:
		dir = 1 if head.y >= 0.0 else 3
	road_c = _snap(pos.y if dir % 2 == 0 else pos.x)
	var across: Vector2 = DIRS[(dir + 1) % 4]
	for off: float in [0.0, 4.0, -4.0, 8.0, -8.0]:  # parked at the kerb: the road beside it
		var p: Vector2 = pos + across * off
		var t: int = sim.tile_at(p.x, p.y)
		if t == SimConst.T_ROAD_H or t == SimConst.T_ROAD_V or t == SimConst.T_INTER:
			road_c = _snap(p.y if dir % 2 == 0 else p.x)
			break
	junction = Vector2.INF


## A point on the road `ahead` m past `pos` along the direction, `off` m across from the centre
## line (LANE_OFF[dir] = the driving lane).
func lane_point(pos: Vector2, ahead: float, off: float) -> Vector2:
	var along: float = pos.dot(DIRS[dir]) + ahead
	var p: Vector2 = DIRS[dir] * along
	if dir % 2 == 0:
		p.y = road_c + off
	else:
		p.x = road_c + off
	return p


## Finds the junction ahead of `pos` when none is held, and draws the way out (`pressed`: a
## police car is close, so a turn is likelier).
func look(pos: Vector2, pressed: bool) -> void:
	if junction != Vector2.INF:
		return
	end_m = INF
	var s: float = 1.0
	while s <= SCAN_M:
		var p: Vector2 = lane_point(pos, s, 0.0)
		var t: int = sim.tile_at(p.x, p.y)
		if t == SimConst.T_INTER and _centre(p) == _taken:
			s += 2.0  # the junction it just turned in (it turns in before the centre)
			continue
		if t == SimConst.T_INTER:
			junction = _centre(p)
			next_dir = _draw(pressed)
			return
		if t != SimConst.T_ROAD_H and t != SimConst.T_ROAD_V:
			end_m = s
			return
		s += 2.0


## Metres from `pos` to the junction's centre along the road (INF without one; < 0 once past).
func to_turn(pos: Vector2) -> float:
	if junction == Vector2.INF:
		return INF
	return (junction - pos).dot(DIRS[dir])


## The car is at the turn-in point: the road out of the junction is now the road it is on.
func take_turn() -> void:
	if next_dir != dir:
		turns += 1
	dir = next_dir
	road_c = junction.y if dir % 2 == 0 else junction.x
	_taken = junction
	junction = Vector2.INF


## The road ended (or the car is the wrong way round): the same road, the other way.
func turn_back() -> void:
	dir = (dir + 2) % 4
	_taken = Vector2.INF
	junction = Vector2.INF
	u_turns += 1


func turning() -> bool:
	return junction != Vector2.INF and next_dir != dir


func _draw(pressed: bool) -> int:
	var options: Array[int] = []
	var weights: Array[float] = []
	for e: int in [dir, (dir + 1) % 4, (dir + 3) % 4]:
		var p: Vector2 = junction + DIRS[e] * TILE
		var want: int = SimConst.T_ROAD_H if e % 2 == 0 else SimConst.T_ROAD_V
		var t: int = sim.tile_at(p.x, p.y)
		if t != want and t != SimConst.T_INTER:
			continue
		options.append(e)
		weights.append(W_STRAIGHT if e == dir else (W_TURN_PRESSED if pressed else W_TURN))
	if options.is_empty():
		return (dir + 2) % 4
	var total: float = 0.0
	for w: float in weights:
		total += w
	var u: float = rng.randf() * total
	for k: int in options.size():
		u -= weights[k]
		if u <= 0.0:
			return options[k]
	return options[-1]


static func _snap(v: float) -> float:
	return floorf(v / TILE) * TILE + TILE * 0.5


static func _centre(p: Vector2) -> Vector2:
	return Vector2(_snap(p.x), _snap(p.y))
