class_name BlockManRow
extends RefCounted
## One officer through one passage (BlockMenTally): what he did in how many ticks.

const SIGHT_M: float = 20.0
const MOVE_MPS: float = 0.3

var slot: int = -1
var posted: bool = false
var ticks: int = 0
## Ticks he has the car in sight, and faces it.
var sees: int = 0
var faces: int = 0
var did: Dictionary[String, int] = {"aims": 0, "fires": 0, "moves": 0, "lies": 0, "stands": 0}
## The longest stand in one go (ticks), and the rounds he fired.
var stand: int = 0
var rounds: int = 0
var dead: bool = false
## Least room between the car's hull and him (m), and the car's speed then.
var near_m: float = INF
var at_mps: float = 0.0
## The furthest he got from where the passage found him (m).
var went_m: float = 0.0
var pos: Vector2 = Vector2.ZERO
var _from: Vector2 = Vector2.ZERO
var _run: int = 0
var _t1: float = 0.0


func _init(p_slot: int, p_posted: bool, at: Vector2) -> void:
	slot = p_slot
	posted = p_posted
	pos = at
	_from = at


func see(r: PackedFloat64Array, sim: CitySimBackend, car: VehicleBody) -> void:
	pos = Vector2(r[4], r[5])
	var to: Vector2 = car.pos - pos
	ticks += 1
	sees += int(to.length() < SIGHT_M and sim.sight(pos.x, pos.y, car.pos.x, car.pos.y))
	faces += int(Vector2(r[6], r[7]).dot(to.normalized()) > 0.7)
	went_m = maxf(went_m, pos.distance_to(_from))
	var does: String = _does(int(r[2]), r[10], r[8])
	did[does] += 1
	dead = dead or int(r[2]) == SimConst.M_DEAD
	_run = _run + 1 if does == "stands" else 0
	stand = maxi(stand, _run)
	rounds += int(r[10] > _t1)
	_t1 = r[10]
	var gap: float = _hull_gap(car, pos)
	if gap < near_m:
		near_m = gap
		at_mps = car.speed()


func to_dict() -> Dictionary:
	var out: Dictionary = {"slot": slot, "posted": posted, "ticks": ticks, "sees": sees}
	out.merge({"faces": faces, "stand": stand, "rounds": rounds, "dead": dead})
	out.merge({"near_m": snappedf(near_m, 0.01), "at_mps": snappedf(at_mps, 0.1)})
	out.merge({"went_m": snappedf(went_m, 0.1)})
	out.merge(did)
	return out


static func _does(mode: int, muzzle_s: float, mps: float) -> String:
	if mode in [SimConst.M_DEAD, SimConst.M_DOWN]:
		return "lies"
	if muzzle_s > 0.0:
		return "fires"
	if mode == SimConst.M_AIM:
		return "aims"
	return "moves" if mps > MOVE_MPS else "stands"


static func _hull_gap(car: VehicleBody, p: Vector2) -> float:
	var rel: Vector2 = p - car.pos
	var local: Vector2 = Vector2(rel.dot(car.head), rel.dot(car.head.orthogonal())).abs()
	var half: Vector2 = Vector2(VehicleContacts.HALF_L, VehicleContacts.HALF_W)
	return (local - half).max(Vector2.ZERO).length()
