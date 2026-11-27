class_name FoeSig
extends RefCounted
## Per-kind changes to the squad's usual movement and fire decisions.

const FLAG: String = "--foe-sig"


static func on(roster: EnemyRoster, id: StringName) -> bool:
	var mode: String = LaunchArgs.value(FLAG)
	if mode.is_empty():
		mode = roster.signature
	if mode == "none":
		return false
	return mode == "all" or mode.split("+", false).has(String(id))


static func make(_arch: EnemyRoster.Archetype) -> FoeSig:
	return null


func velocity(_mind: SquadMind, _pit: EnemyPit, _map: GuardRouteMap) -> Vector2:
	return Vector2.INF


func may_fire(_mind: SquadMind, _tick: int) -> bool:
	return true


func turn_cap(_mind: SquadMind) -> float:
	return -1.0
