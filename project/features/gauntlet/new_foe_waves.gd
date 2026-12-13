class_name NewFoeWaves
extends RefCounted
## With --new-foes on the new kinds take places in the gauntlet's composed waves: they replace
## the last members the composer chose (never a boss), so a wave keeps its size. Flag off = the
## roster as composed. The kinds stay in gauntlet.json roster_exclude: the composer never picks
## them itself.

const FIRST_WAVE: int = 2
const MAX_NEW: int = 5


static func mix(roster: Array[StringName], wave: int) -> Array[StringName]:
	if not NewFoes.on() or wave < FIRST_WAVE:
		return roster
	var out: Array[StringName] = roster.duplicate()
	var i: int = out.size() - 1
	for id: StringName in plan(wave):
		while i >= 0 and _keeps(out[i]):
			i -= 1
		if i < 0:
			break
		out[i] = id
		i -= 1
	return out


## Each kind is met alone first (wave 2 a pouncer, 3 a winch, 4 a lobber); from wave 5 they come
## together, two and one more every third wave, taking turns.
static func plan(wave: int) -> Array[StringName]:
	var out: Array[StringName] = []
	if wave < FIRST_WAVE:
		return out
	if wave < FIRST_WAVE + NewFoes.KINDS.size():
		return [NewFoes.KINDS[wave - FIRST_WAVE]]
	@warning_ignore("integer_division")
	var n: int = mini(2 + (wave - 5) / 3, MAX_NEW)
	for k: int in n:
		out.append(NewFoes.KINDS[(wave + k) % NewFoes.KINDS.size()])
	return out


static func _keeps(id: StringName) -> bool:
	return id == GauntletComposer.BOSS or GauntletBoss.is_boss(id) or NewFoes.is_kind(id)
