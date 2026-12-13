class_name DuelParry
extends RefCounted
## Which blows Rivet's timed parry takes, and what stance a hit of his costs its victim. The timing
## itself is ParryTiming on his guard; the numbers are stance.json.

## The second tell colour: an attack that cannot be parried, squads and bosses alike (owner,
## 2026-12-04: a new colour AND a different shape, only under --stance).
const UNPARRYABLE: Color = Color("#8a4fd8")


## Gives `guard` its parry timing the first time it steps in a fight with stance on.
static func arm(arena: CombatArena, guard: PlayerGuard) -> void:
	if guard.parry == null and on(arena):
		guard.parry = ParryTiming.new(StanceTable.shipped())


static func on(arena: CombatArena) -> bool:
	return arena.duel != null and arena.duel.stance != null


## True while Rivet's parry window is open toward a blow coming from `from` (metres). A boss asks
## this itself, because its hits carry their own rules.
static func window_open(arena: CombatArena, from: Vector2) -> bool:
	var g: PlayerGuard = arena.guard
	return g != null and g.parry != null and g.parry.open() and g.faces(arena.rivet, from)


## Called by Duel.parries for every melee blow on Rivet: true = it deals nothing, and the attacker
## pays in stance.
static func takes(arena: CombatArena, killer_id: int, weapon: StringName) -> bool:
	var table: StanceTable = StanceTable.shipped()
	if not EnemyRounds.is_melee(weapon) or not table.parryable(weapon):
		return false
	var foe: Fighter = _squad_foe(arena, killer_id)
	if foe == null or not window_open(arena, foe.pos):
		return false
	arena.guard.parry.landed()
	arena.duel.stance.tally.note_parry(foe, arena.tick)
	if PerfectStreet.pay(arena, arena.guard.perfect, foe.id):  # n39: a perfect one opens him
		return true
	if not StanceBreak.take(arena, foe, table.parry_cost):
		StanceBreak.hold(arena, foe, table.foe_hold_ticks)
	return true


## True when the blow `killer_id` is landing this tick was parried (its shove must not land either).
static func turned(arena: CombatArena, killer_id: int) -> bool:
	return on(arena) and arena.duel.stance.tally.parried_now(killer_id, arena.tick)


## Never called for its effect on a boss: a boss feeds its own stance.
static func struck(
	arena: CombatArena, _book: StanceBook, victim: Fighter, weapon: StringName
) -> void:
	@warning_ignore("return_value_discarded")
	StanceBreak.take(arena, victim, StanceTable.shipped().cost(weapon))


## The hp a squad blow of `weapon` costs Rivet, over today's: with a parry to answer it, a blow he
## fails to read hurts.
static func blow_k(arena: CombatArena, weapon: StringName) -> float:
	var table: StanceTable = StanceTable.shipped() if on(arena) else null
	return table.blow_k if table != null and table.parryable(weapon) else 1.0


static func _squad_foe(arena: CombatArena, id: int) -> Fighter:
	for h: Fighter in arena.hostiles:
		if h.id == id:
			return h if StanceBreak.row_of(h) != null else null
	return null
