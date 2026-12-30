class_name KingCarWatch
extends ArenaHook
## n45 king-cars: King's throne-car against the cars parked on his boulevard, judged on the drawn
## boxes, whatever decides about them. Reads only, after everything else in the stage. A car Dent
## has is left out: that one drives into King on purpose.

const IN_M: float = 0.05
## King is held: he has more than SPARE_M to go to his keep distance and makes less than HELD_M in
## HELD_TICKS ticks of walking.
const HELD_TICKS: int = 60
const SWING: float = 0.2
const HELD_M: float = 0.5
const SPARE_M: float = 3.0

var boss: BossHook = null
## One stretch: [car id, first tick, ticks, deepest m, blow or state it began in].
var stays: Array[Array] = []
var out: Dictionary[String, float] = {
	"riding": 0.0,
	"in_car": 0.0,
	"in_wall": 0.0,
	"car_in_wall": 0.0,
	"car_off_floor": 0.0,
	"charges": 0.0,
	"ends_in_car": 0.0,
	"on_foot_in_car": 0.0,
	"held": 0.0,
	"king_jump": 0.0,
	"car_jump": 0.0,
	"shoved_m": 0.0,
	"swings": 0.0,
}
## Runs of ticks in which a car that had nowhere to go stopped him: [first tick, ticks].
var stops: Array[Vector2i] = []
## Car id -> its heading last tick, how far it has turned one way since it last turned the other.
var _turning: Dictionary[int, Vector2] = {}
var _open: Dictionary[int, Array] = {}
var _were: Dictionary[int, Vector2] = {}
var _was_state: BossFight.State = BossFight.State.IDLE
var _king: Vector2 = Vector2.INF
var _anchor: Vector2 = Vector2.INF
var _walked: int = 0
var _stopped: int = 0


func step(stage: ArenaStage, _tick: int) -> void:
	var f: BossFight = boss.fight
	var km: KingMoves = f.moves as KingMoves if f != null else null
	if km == null or stage.vehicles == null or f.state == BossFight.State.DEFEATED:
		return
	var riding: bool = km.car_at == Vector2.INF
	var king: Transform2D = KingCars.frame(f)
	var inside: bool = false
	for b: VehicleBody in stage.vehicles.cars:
		if KingCars._dents(stage.pilot.ghosts, b) or not boss.bounds.grow(5.0).has_point(b.pos):
			@warning_ignore("return_value_discarded")
			_were.erase(b.id)
			@warning_ignore("return_value_discarded")
			_open.erase(b.id)
			continue
		var car: Transform2D = KingHull.pose(b.pos, b.head)
		_car(stage, b, car)
		if riding:
			inside = (
				_meet(f, b, KingHull.out_of(king, KingHull.CAR, car, KingHull.PARKED)) or inside
			)
		elif _touches(car, f.body):
			out["on_foot_in_car"] += 1.0
	if riding:
		_ride(stage, f, king, inside)
	_stops(stage, f.now())
	_king = f.body.pos if riding else Vector2.INF
	_was_state = f.state


func to_dict() -> Dictionary:
	var all: Dictionary = {
		"stays": stays, "stops": stops.map(func(v: Vector2i) -> Array: return [v.x, v.y])
	}
	for k: String in out:
		all[k] = out[k]
	return all


func _stops(stage: ArenaStage, now: int) -> void:
	for h: ArenaHook in stage.hooks:
		if not h is KingCars:
			continue
		var n: int = h.telemetry()["king_car_stops"]
		if n > _stopped and not stops.is_empty() and stops[-1].x + stops[-1].y >= now - 5:
			stops[-1].y = now - stops[-1].x + 1
		elif n > _stopped:
			stops.append(Vector2i(now, 1))
		_stopped = n


func _car(stage: ArenaStage, b: VehicleBody, car: Transform2D) -> void:
	if _were.has(b.id):
		out["shoved_m"] += _were[b.id].distance_to(b.pos)
		out["car_jump"] = maxf(out["car_jump"], _were[b.id].distance_to(b.pos))
	_were[b.id] = b.pos
	var was: Vector2 = _turning.get(b.id, Vector2(b.head.angle(), 0.0))
	var by: float = angle_difference(was.x, b.head.angle())
	if by * was.y < 0.0:  # it swings back: seen from SWING on
		out["swings"] += float(absf(was.y) > SWING)
		was.y = 0.0
	_turning[b.id] = Vector2(b.head.angle(), was.y + by)
	out["car_in_wall"] += float(_walled(stage.walls, car, KingHull.PARKED))
	out["car_off_floor"] += float(not boss.bounds.has_point(b.pos))


func _meet(f: BossFight, b: VehicleBody, deep: Vector2) -> bool:
	if deep.length() <= IN_M:
		@warning_ignore("return_value_discarded")
		_open.erase(b.id)
		return false
	if not _open.has(b.id):
		var blow: bool = f.attack != null and f.state != BossFight.State.IDLE
		var doing: String = "%s/%d" % [f.attack.id if blow else &"walk", f.state]
		_open[b.id] = [b.id, f.now(), 0, 0.0, doing]
		stays.append(_open[b.id])
	var row: Array = _open[b.id]
	row[2] += 1
	var most: float = row[3]
	row[3] = maxf(most, snappedf(deep.length(), 0.01))
	return true


func _ride(stage: ArenaStage, f: BossFight, king: Transform2D, inside: bool) -> void:
	out["riding"] += 1.0
	out["in_car"] += float(inside)
	out["in_wall"] += float(_walled(stage.walls, king, KingHull.CAR))
	if _king != Vector2.INF:
		out["king_jump"] = maxf(out["king_jump"], _king.distance_to(f.body.pos))
	var charge: bool = f.attack != null and f.attack.shape == BossAttack.Shape.CHARGE
	if charge and _was_state == BossFight.State.ACTIVE and f.state != _was_state:
		out["charges"] += 1.0
		out["ends_in_car"] += float(inside)
	var far: bool = f.body.pos.distance_to(stage.arena.rivet.pos) > f.moves.keep_m + SPARE_M
	if f.state != BossFight.State.IDLE or not far:
		_walked = 0
		return
	if _walked == 0 or f.body.pos.distance_to(_anchor) > HELD_M:
		_walked = 0
		_anchor = f.body.pos
	_walked += 1
	out["held"] += float(_walked > HELD_TICKS)


static func _walled(walls: ArenaWalls, at: Transform2D, half: Vector2) -> bool:
	for box: Rect2 in walls.boxes:
		if KingHull.out_of_box(box, at, half).length() > IN_M:
			return true
	return false


static func _touches(car: Transform2D, body: Fighter) -> bool:
	var at: Vector2 = car.affine_inverse() * body.pos
	return at.distance_to(at.clamp(-KingHull.PARKED, KingHull.PARKED)) < body.radius_m - IN_M
