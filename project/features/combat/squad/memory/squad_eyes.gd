class_name SquadEyes
extends RefCounted
## n43 `--hunters-n43`: what a member of the squad notices. `EnemyAgent.sees` is the line a walker
## has: every prop is grown by a body's radius, so a Rivet squeezed against a wall stood inside
## the wall's padding and a man half a metre away looked past him (turtle bot, seed 43104). Eyes
## use the props as they are, the boxes that stop a round. Only the squad's knowledge asks here:
## who may attack or shoot still goes by `sees`.

var _walls: ArenaWalls
var _map: GuardRouteMap


func look(walls: ArenaWalls, map: GuardRouteMap) -> void:
	_walls = walls
	_map = map


## Does `e` notice a Rivet who stands at `at`?
func notices(e: EnemyAgent, at: Vector2) -> bool:
	return e.sees or _open(e.pos, at)


func _open(from: Vector2, at: Vector2) -> bool:
	if _walls == null or _map == null or _walls.blocks(from, at):
		return false
	for box: Rect2 in _map.boxes_near((from + at) * 0.5, from.distance_to(at) * 0.5):
		if SquadBonnet.crosses(from, at, box):
			return false  # the city's own walls are only in the map
	return true
