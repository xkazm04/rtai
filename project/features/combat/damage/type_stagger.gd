class_name TypeStagger
extends RefCounted
## n35 types T3: an effective typed hit (DamageResist.k >= EFFECTIVE_K) on a living squad robot
## holds it STAGGER_TICKS (the FightAreas physical hold, no electric marks), even when its row's
## stagger_s is 0, so the right weapon reads on the body. Robots stay dangerous: after a stagger the
## next one waits the stagger, the robot's whole attack tell and GRACE_TICKS, so a held weapon can
## never cancel every wind-up (a hold drops the squad token and the swing). Behind --damage-types.

const EFFECTIVE_K: float = 1.5
const RESISTED_K: float = 0.5
const STAGGER_TICKS: int = 12
const GRACE_TICKS: int = 18
## Fighter meta: the first arena tick a new stagger may start.
const NEXT: StringName = &"type_stagger_next"


## Called by CombatArena.damage after hp changed. True when it started a stagger.
static func after_hit(arena: CombatArena, victim: Fighter, weapon: StringName) -> bool:
	if not DamageResist.on() or not victim.alive() or victim.kind == Fighter.Kind.RIVET:
		return false
	var squad: ArenaSquad = arena.squad_ai
	if squad == null or not squad.owns(victim):
		return false
	var arch: EnemyRoster.Archetype = squad.pit.roster.archetype(victim.archetype)
	if arch == null or arch.body != &"robot":
		return false
	if DamageResist.k(arch.id, DamageTypes.resisted_type(weapon)) < EFFECTIVE_K:
		return false
	var next: int = victim.get_meta(NEXT, -1)
	if arena.tick < next:
		return false
	var areas: FightAreas = PlayerShock.areas_of(arena)
	var fx: FighterFx = areas.effect(victim)
	if fx != null and fx.stun_ticks > 0:
		return false  # an electric stun or a longer hold is already on: keep its look
	PlayerShock.stun_on(areas, victim, STAGGER_TICKS, arena.tick + STAGGER_TICKS)
	if arch.id == &"war_machine":  # FightAreas never holds the walker; its mind does (FightShove)
		var mind: SquadMind = squad.mind_for(victim)
		mind.stun_until = maxi(mind.stun_until, arena.tick + STAGGER_TICKS)
	victim.set_meta(NEXT, arena.tick + STAGGER_TICKS + arch.telegraph_ticks + GRACE_TICKS)
	return true


## -1 resisted (k <= RESISTED_K), 1 effective (k >= EFFECTIVE_K), 0 plain, for `weapon` on
## `victim` now (the view's deflect ping / bite spark). Always 0 with --damage-types off.
static func read(victim: Fighter, weapon: StringName) -> int:
	if not DamageResist.on() or victim == null:
		return 0
	var k: float = DamageResist.k(victim.archetype, DamageTypes.resisted_type(weapon))
	if k >= EFFECTIVE_K:
		return 1
	return -1 if k <= RESISTED_K else 0
