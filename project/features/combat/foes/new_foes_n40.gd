class_name NewFoesN40
extends RefCounted
## n40 foes (--foes-n40, also on under the night's umbrella --n40; an explicit --foes-n40=off
## wins): the four n39 street kinds answer the stance book with their own bodies and die by their
## own finisher kills. Render only: with the flag off every view draws as n39 left it.

const FLAG: String = "--foes-n40"
const UMBRELLA: String = "--n40"


static func on() -> bool:
	if LaunchArgs.has(FLAG):
		return LaunchArgs.on(FLAG)
	return LaunchArgs.on(UMBRELLA)


## True while new kind `h` stands broken (its stance drained) and the flag is on.
static func broken(arena: CombatArena, h: Fighter) -> bool:
	if arena == null or not h.alive() or not DuelParry.on(arena) or not on():
		return false
	return arena.duel.stance.broken(h.id)


## True while new kind `h` is held still (a stun, a parry's hold, a break: its brain is not
## stepped, so its last drawing would freeze, lock glint and all) and the flag is on.
static func held(arena: CombatArena, h: Fighter) -> bool:
	if arena == null or arena.squad_ai == null or not h.alive() or not on():
		return false
	var mind: SquadMind = arena.squad_ai.minds.get(h.id, null)
	return mind != null and arena.tick < mind.stun_until
