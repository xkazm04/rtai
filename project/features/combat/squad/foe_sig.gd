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


static func front_plate(squad: ArenaSquad, arch: EnemyRoster.Archetype) -> bool:
	return arch.sig != null and arch.sig.kind == &"wall" and on(squad.pit.roster, arch.id)


static func make(arch: EnemyRoster.Archetype, fighter: Fighter = null) -> FoeSig:
	if arch.sig != null and arch.sig.kind == &"wall":
		return FoeSigWall.new()
	if arch.sig != null and arch.sig.kind == &"pair":
		return FoeSigPair.new()
	if arch.sig != null and arch.sig.kind == &"peek" and fighter != null:
		return FoeSigPeek.new(fighter)
	if arch.sig != null and arch.sig.kind == &"charge":
		return FoeSigCharge.new()
	if arch.sig != null and arch.sig.kind == &"plant":
		return FoeSigPlant.new()
	if arch.sig != null and arch.sig.kind == &"shift" and fighter != null:
		return FoeSigShift.new(fighter)
	return null


func velocity(_mind: SquadMind, _pit: EnemyPit, _map: GuardRouteMap) -> Vector2:
	return Vector2.INF


func may_fire(_mind: SquadMind, _tick: int) -> bool:
	return true


func turn_cap(_mind: SquadMind) -> float:
	return -1.0


func separation(push: Vector2, _toward: Vector2) -> Vector2:
	return push
