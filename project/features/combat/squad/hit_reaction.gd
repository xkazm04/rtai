class_name HitReaction
extends RefCounted
## `--hit-reactions=on` (default off): a non-lethal hit on a squad foe interrupts it for the
## archetype's own `stagger_s` (enemies.json: "a hit that does not kill interrupts the enemy for
## this long, a windup is cancelled; 0 = heavy robots do not stagger"). That row is the ONE source:
## it already carries who may be interrupted, where hit_feel.json's hit classes are view-only
## flashes, shakes and leans with no archetype opt-out (a blast's 60 ticks would stun a heavy).
## The hold is SquadMind.stun_until, as TypeStagger's war_machine path; the swing, the burst and
## the squad token drop with it. After a reaction the next one waits the stagger, the whole attack
## tell and TypeStagger.GRACE_TICKS, so rapid fire cannot lock a foe and cancel every wind-up.
## TypeStagger (an effective typed hit) runs first and is unchanged.

const FLAG: String = "--hit-reactions"
## Fighter meta: the first arena tick a new reaction may start.
const NEXT: StringName = &"hit_reaction_next"

## A test sets `mode` to &"on" / &"off" (and back to &""); empty reads the flag.
static var mode: StringName = &""


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return LaunchArgs.value(FLAG) == "on"


## Called by CombatArena.damage after hp changed; `dealt` is the hp the hit took. TypeStagger
## goes first. True when either interrupted the foe.
static func after_hit(
	arena: CombatArena, victim: Fighter, dealt: float, weapon: StringName, kind: StringName
) -> bool:
	FoeFallen.after_hit(arena, victim, weapon, kind)  # n45
	if TypeStagger.after_hit(arena, victim, weapon):
		return true
	if not on() or dealt <= 0.0 or not victim.alive() or victim.kind != Fighter.Kind.GUARD:
		return false
	var squad: ArenaSquad = arena.squad_ai
	if kind == &"burned" or squad == null or not squad.owns(victim):
		return false
	var arch: EnemyRoster.Archetype = squad.pit.roster.archetype(victim.archetype)
	if arch == null or arch.stagger_ticks <= 0 or arena.tick < victim.get_meta(NEXT, -1):
		return false
	var mind: SquadMind = squad.mind_for(victim)
	if arena.tick < mind.stun_until:
		return false
	mind.stun_until = arena.tick + arch.stagger_ticks
	mind.agent.token = false
	victim.swing_left = 0
	victim.burst_left = 0
	victim.set_meta(NEXT, mind.stun_until + arch.telegraph_ticks + TypeStagger.GRACE_TICKS)
	return true
