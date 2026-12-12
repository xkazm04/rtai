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


## Wave 2 meets one pouncer alone, wave 3 one winch, wave 4 both; one more every third wave.
static func plan(wave: int) -> Array[StringName]:
	var out: Array[StringName] = []
	if wave < FIRST_WAVE:
		return out
	if wave == 2:
		return [NewFoes.POUNCER]
	if wave == 3:
		return [NewFoes.WINCH]
	@warning_ignore("integer_division")
	var n: int = mini(2 + (wave - 4) / 3, MAX_NEW)
	for k: int in n:
		out.append(NewFoes.POUNCER if k % 2 == 0 else NewFoes.WINCH)
	return out


static func _keeps(id: StringName) -> bool:
	return id == GauntletComposer.BOSS or GauntletBoss.is_boss(id) or NewFoes.is_kind(id)
