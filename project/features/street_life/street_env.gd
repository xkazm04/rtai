class_name StreetEnv
extends RefCounted
## What the street's people can notice this tick (n43 street), in world px. Read from the sim by
## StreetLife; nothing here is written back.

const NOWHERE: Vector2 = Vector2.INF

var tick: int = 0
## Rivet, or NOWHERE.
var rivet: Vector2 = NOWHERE
## How fast and which way he is going (px/s).
var going: Vector2 = Vector2.ZERO
## People make way for him with real steps (n45, `--bystander-steps-n45`).
var give_way: bool = false
## How hard it rains, 0..1.
var rain: float = 0.0
## Living foes of the fight in the street (world px).
var foes: PackedVector2Array = PackedVector2Array()
## No parapet between the pavement and the fight (the city).
var open_street: bool = false


## Rivet is at `at`, `ticks` after he was last seen; a jump of metres is not running.
func see_rivet(at: Vector2, ticks: int) -> void:
	going = Vector2.ZERO
	if (
		rivet != NOWHERE
		and at != NOWHERE
		and rivet.distance_to(at) < 2.0 * SimConst.PX_PER_M * ticks
	):
		going = (at - rivet) / (maxi(ticks, 1) * SimClock.TICK_DT)
	rivet = at


## True when he is close enough to stare at from `at`, and this one is the staring kind.
func stared_at(at: Vector2, salt: float) -> bool:
	if rivet == NOWHERE or salt > 0.75:
		return false
	return rivet.distance_to(at) < StreetLifeTable.shared().num(&"look_m") * SimConst.PX_PER_M


## `p`'s umbrella a tick on (0..1): up as the rain gets to him, standing in the open.
func umbrella_step(p: StreetPerson) -> float:
	var up: bool = rain > 0.12 + 0.5 * p.salt and not p.sheltered
	up = up and p.state == StreetPerson.State.LOOP and p.pose != &"brace"
	return move_toward(p.umbrella, 1.0 if up else 0.0, 1.0 / 16.0 if up else 1.0 / 6.0)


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
