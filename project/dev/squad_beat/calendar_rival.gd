extends SquadConductor
## n43: the approach that was tried against the cast phrase, kept for the comparison
## (`--beat-rival` on the gauge). Tokens go out as they always did; every attacker only asks for a
## landing tick, granted when it keeps a beat from the others. After `size` attacks a rest follows.
## A parry earns the same gap.

var _count: int = 0


func step(arena: CombatArena, _ready: Array[EnemyAgent]) -> void:
	_tick = arena.tick
	calendar.sync(arena)
	var parries: int = ConductorCheck.parried(arena)
	if parries > _parries:
		_break(arena, rules.earned)
		_count = 0
	_parries = parries
	if phase == Phase.EARNED and _tick >= free_from - rules.beat:
		_enter(Phase.COMMIT)


func admits(e: EnemyAgent) -> bool:
	return commits(e) or not hushed(_tick)


func may_commit(e: EnemyAgent, tick: int, lands: int, told: int = -1, tail: int = 0) -> bool:
	if lands < free_from or not calendar.clear(e.id, lands, rules.beat, tail):
		return false
	calendar.book(e.id, lands, tick + told if told >= 0 else lands, tail)
	_count += 1
	if _count >= 3:
		_count = 0
		phrases += 1
		free_from = calendar.latest() + rules.rest
	return true
