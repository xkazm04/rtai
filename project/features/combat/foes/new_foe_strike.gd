class_name NewFoeStrike
extends RefCounted
## How one blow of a new kind met Rivet: the brains choose their next move from it, so a parry, a
## raised guard, a roll and a clean hit each get their own answer.

enum Result { MISS, HIT, PARRIED, BLOCKED }


## Lands `amount` of weapon `w` along e.aim on Rivet now. MISS = he could not be hit (roll frames).
static func land(
	e: EnemyAgent, arena: CombatArena, map: GuardRouteMap, w: EnemyWeapon, amount: float
) -> Result:
	var rivet: Fighter = arena.rivet
	if not rivet.alive() or not rivet.exposed:
		return Result.MISS
	var blocks: int = arena.guard.melee_blocks if arena.guard != null else 0
	FoeAttacks.strike_hit(e, arena, map, w, amount)
	if DuelParry.turned(arena, e.id):
		return Result.PARRIED
	if arena.guard != null and arena.guard.melee_blocks > blocks:
		return Result.BLOCKED
	return Result.HIT


## A blow on a Rivet whose guard arm the hook has just let go of: a parry still turns it, a guard
## that is merely held up does not (the arm was pinned), so it lands.
static func land_past_guard(
	e: EnemyAgent, arena: CombatArena, map: GuardRouteMap, w: EnemyWeapon, amount: float
) -> Result:
	var from: Vector2 = arena.rivet.pos - e.aim
	if arena.guard != null and not (DuelParry.on(arena) and DuelParry.window_open(arena, from)):
		arena.guard.lower()
	return land(e, arena, map, w, amount)


## The hook reaches Rivet: a parry (--stance) turns it and costs the thrower its stance, roll
## frames let it through, and anything else (a raised guard too) is caught. No hp either way.
static func hook(e: EnemyAgent, h: Fighter, arena: CombatArena) -> Result:
	var rivet: Fighter = arena.rivet
	if not rivet.alive() or not rivet.exposed:
		return Result.MISS
	if DuelParry.on(arena) and DuelParry.window_open(arena, h.pos):
		arena.hit_dir = e.aim
		arena.hit_at = rivet.pos
		arena.damage(rivet, 0.0, e.id, e.arch.weapon.id, &"melee")
		if DuelParry.turned(arena, e.id):
			return Result.PARRIED
	return Result.HIT
