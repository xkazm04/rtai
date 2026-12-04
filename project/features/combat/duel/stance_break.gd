class_name StanceBreak
extends RefCounted
## Takes stance from a squad enemy, and holds the body when it breaks: the physical hold stuns use
## (PlayerShock.stun_on) plus the squad mind's own, which is the only one the war machine obeys.


## The enemy kinds this book owns: squad members with a stance.json row (a boss feeds its own).
static func row_of(f: Fighter) -> StanceTable.Foe:
	if f.kind != Fighter.Kind.GUARD or f.brain_owned:
		return null
	return StanceTable.shipped().foes.get(f.archetype, null)


## True when this hit broke `f`. The first hit enrols him.
static func take(arena: CombatArena, f: Fighter, amount: float) -> bool:
	var row: StanceTable.Foe = row_of(f)
	if row == null or not f.alive() or amount <= 0.0:
		return false
	var book: StanceBook = arena.duel.stance
	book.enrol(f.id, row.size, row.broken_ticks, row.refill_per_tick)
	if not book.hit(f.id, amount):
		return false
	hold(arena, f, row.broken_ticks)
	book.tally.note_break(f)
	arena.duel.beat(arena, Duel.STANCE_BREAK)
	return true


static func hold(arena: CombatArena, f: Fighter, ticks: int) -> void:
	if ticks <= 0:
		return
	PlayerShock.stun_on(PlayerShock.areas_of(arena), f, ticks, arena.tick + ticks)
	f.swing_left = 0
	f.tell_left = 0
	f.burst_left = 0
	var mind: SquadMind = _mind(arena, f)
	if mind == null:
		return
	mind.stun_until = maxi(mind.stun_until, arena.tick + ticks)
	mind.agent.token = false
	mind.agent.vel = Vector2.ZERO
	if mind.agent.state == EnemyAgent.State.WINDUP:
		mind.agent.enter(EnemyAgent.State.ENGAGE)
	if mind.shield != null:
		mind.shield.lunge_left = 0
	if mind.turret != null:
		mind.turret.phase = FoeTurret.Phase.IDLE


## A finisher he survived: he stands up at once, with his stance full again.
static func release(arena: CombatArena, f: Fighter) -> void:
	arena.duel.stance.restore(f.id)
	var fx: FighterFx = PlayerShock.areas_of(arena).effect(f)
	if fx != null:
		fx.stun_ticks = 0
	var mind: SquadMind = _mind(arena, f)
	if mind != null:
		mind.stun_until = arena.tick


static func _mind(arena: CombatArena, f: Fighter) -> SquadMind:
	var squad: ArenaSquad = arena.squad_ai
	return squad.mind_for(f) if squad != null and squad.owns(f) else null
