class_name AfterHalt
extends RefCounted
## n45 one-more-touch (dev, ChaseBitesProbe): what becomes of his car once the officers have stopped
## it. One row a stop: the health left, whether and when he broke out, how long the car lasted
## after that, and the hit that would have wrecked it: how far from the stop, at what speed.

const GONE_M: float = 60.0  ## no police car this near: he has shaken them off

var rows: Array[Dictionary] = []
var _halts: int = 0
var _broke: int = 0
var _at: Vector2 = Vector2.ZERO
var _mps: float = 0.0
var _lost: float = 0.0
var _spared: int = 0
var _lit: bool = false


func see(chase: CarChase, tick: int) -> void:
	var plan: VehiclePursuitPlan = chase.cars.night.pursuit.plan
	if plan == null:
		return
	var car: VehicleBody = chase.cars.driving
	var halt: VehiclePursuitHalt = plan.halt
	if car != null and halt.halts > _halts:
		var left: float = chase.cars.rules.hp - car.hp_lost
		rows.append({"halt": tick, "hp": snappedf(left, 0.1), "end": "running"})
		_at = car.pos
	_halts = halt.halts
	if halt.broke > _broke:
		rows.back()["broke"] = tick
	_broke = halt.broke
	if rows.is_empty() or _lit:
		return
	var row: Dictionary = rows.back()
	row["last"] = tick
	if halt.arrests > 0:
		row["end"] = "caught"
	elif car != null and car.fire_t >= 0.0:
		_lit = true
		row["end"] = "wreck"
		row["from_m"] = snappedf(car.pos.distance_to(_at), 0.1)
		row["mps"] = snappedf(_mps, 0.1)
	elif car == null:
		row["end"] = "on foot" if row["end"] == "running" else row["end"]
	else:
		_touch(row, car, tick, chase.cars.night.fuse.one_more)
		if row.has("broke") and not row.has("away") and _alone(chase, car):
			row["away"] = tick
		_mps = car.speed()


## The hits after the stop, as [tick, health it cost]; the tick of the touch he survived: `spared`.
func _touch(row: Dictionary, car: VehicleBody, tick: int, more: VehicleOneMore) -> void:
	if car.hp_lost > _lost and row["halt"] != tick:
		var hits: Array = row.get("hits", [])
		hits.append([tick, snappedf(car.hp_lost - _lost, 0.1)])
		row["hits"] = hits
	if more != null and more.spared > _spared:
		row["spared"] = tick
		_spared = more.spared
	_lost = car.hp_lost


static func _alone(chase: CarChase, car: VehicleBody) -> bool:
	for b: VehicleBody in ChaseBitesTally.cars(chase.cars):
		if b.pos.distance_to(car.pos) < GONE_M:
			return false
	return true
