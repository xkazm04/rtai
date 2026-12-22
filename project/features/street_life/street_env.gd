class_name StreetEnv
extends RefCounted
## What the street's people can notice this tick (n43 street), in world px. Read from the sim by
## StreetLife; nothing here is written back.

const NOWHERE: Vector2 = Vector2.INF

var tick: int = 0
## Rivet, or NOWHERE.
var rivet: Vector2 = NOWHERE
## How hard it rains, 0..1.
var rain: float = 0.0
## Living foes of the fight in the street (world px).
var foes: PackedVector2Array = PackedVector2Array()
## No parapet between the pavement and the fight (the city).
var open_street: bool = false


## An armed foe closer than `m` metres to `at`.
func foe_near(at: Vector2, m: float) -> bool:
	for foe: Vector2 in foes:
		if foe.distance_to(at) < m * SimConst.PX_PER_M:
			return true
	return false


## `goal` moved out of Rivet's way, along the pavement `strip` and never off it.
func aside(goal: Vector2, strip: Rect2) -> Vector2:
	var room: float = StreetLifeTable.shared().num(&"step_aside_m") * SimConst.PX_PER_M
	if rivet == NOWHERE or rivet.distance_to(goal) > room:
		return goal
	var side: float = 1.0 if goal.x >= rivet.x else -1.0
	return Vector2(rivet.x + side * room, goal.y).clamp(strip.position, strip.end)


## A stable value in [0, 1) for a place: no RNG stream is drawn, so nothing the sim draws moves.
static func unit(key: int, salt: int) -> float:
	var h: int = (key * 73856093) ^ (salt * 19349663 + 83492791)
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7FFFFFFF
	h = (h ^ (h >> 16)) & 0xFFFFFF
	return float(h) / 16777216.0


## The octant (0 = east, clockwise, 2 = to the camera) of a direction on the ground.
static func octant(d: Vector2) -> int:
	return posmod(roundi(d.angle() / (PI * 0.25)), 8)
