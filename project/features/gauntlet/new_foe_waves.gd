class_name NewFoeWaves
extends RefCounted
## With --new-foes on the new kinds take places in the gauntlet's composed waves, each where its
## question matters: pouncers come as a pair, the winch comes with a melee line to drag Rivet
## into (it keeps the wave's batons and turns gunmen into riot cops until there are LINE), the
## lobber comes with gunmen who make cover attractive (it takes a melee member's place first and
## keeps GUNS shooters). A wave keeps its size, a boss wave is left alone, and with the flag off
## the roster is the one composed. The kinds stay in gauntlet.json roster_exclude: the composer
## never picks them itself.

const FIRST_WAVE: int = 2
const MAX_NEW: int = 6
## The melee members a winch wants in its wave, and the shooters a lobber wants.
const LINE: int = 2
const GUNS: int = 3
const LINE_KIND: StringName = &"riot_cop"
const GUN_KIND: StringName = &"patrol_cop"
const MELEE: Array[StringName] = [&"riot_cop", &"robot_thug", &"shield_robot"]
## What a kill of each pays (its enemies.json tier; they are not in the composer's tier_map).
const TIERS: Dictionary[StringName, int] = {&"pouncer": 2, &"winch": 3, &"lobber": 3}
## The units a wave is given, in turn: a pair of pouncers, a winch, a lobber.
const UNITS: Array[Array] = [[&"pouncer", &"pouncer"], [&"winch"], [&"lobber"]]


static func mix(roster: Array[StringName], wave: int) -> Array[StringName]:
	if not NewFoes.on() or wave < FIRST_WAVE or has_boss(roster):
		return roster
	var out: Array[StringName] = roster.duplicate()
	for id: StringName in plan(wave):
		_place(out, id)
	if out.has(NewFoes.WINCH):
		_fill(out, true, LINE, LINE_KIND)
	if out.has(NewFoes.LOBBER):
		_fill(out, false, GUNS, GUN_KIND)
	return out


## Each unit is met alone first (wave 2 the pair, 3 the winch, 4 the lobber). From wave 6 two
## units come together, taking turns; from wave 9 all three; a second pair from wave 12.
static func plan(wave: int) -> Array[StringName]:
	var out: Array[StringName] = []
	if wave < FIRST_WAVE:
		return out
	var units: int = 1 if wave < 6 else (2 if wave < 9 else 3)
	for k: int in units:
		out.append_array(UNITS[(wave - FIRST_WAVE + k) % UNITS.size()])
	if wave >= 12:
		out.append_array(UNITS[0])
	return out.slice(0, MAX_NEW)


## The scoring tiers with the new kinds' own added (flag off: `tiers` as given).
static func score(tiers: Dictionary[StringName, int]) -> Dictionary[StringName, int]:
	if NewFoes.on():
		tiers.merge(TIERS)
	return tiers


static func has_boss(roster: Array[StringName]) -> bool:
	for id: StringName in roster:
		if id == GauntletComposer.BOSS or GauntletBoss.ids().has(id):
			return true
	return false


## Puts one `id` into `out` in the place of the last member it may take: the winch a gunman's
## (it keeps the batons), the lobber a melee member's (it keeps the guns), a pouncer anyone's.
static func _place(out: Array[StringName], id: StringName) -> void:
	var at: int = _last(out, id == NewFoes.LOBBER, id != NewFoes.POUNCER)
	if at < 0:
		at = _last(out, false, false)
	if at >= 0:
		out[at] = id


## The last index of `out` a new kind may take; with `picky`, only a melee member (`melee`) or
## only a gunman (not `melee`). -1 when there is none.
static func _last(out: Array[StringName], melee: bool, picky: bool) -> int:
	for i: int in range(out.size() - 1, -1, -1):
		if NewFoes.is_kind(out[i]) or (picky and MELEE.has(out[i]) != melee):
			continue
		return i
	return -1


## Turns members of the other sort into `kind` until `out` holds `want` of the sort asked for.
static func _fill(out: Array[StringName], melee: bool, want: int, kind: StringName) -> void:
	var have: int = 0
	for id: StringName in out:
		have += int(not NewFoes.is_kind(id) and MELEE.has(id) == melee)
	while have < want:
		var at: int = _last(out, not melee, true)
		if at < 0:
			return
		out[at] = kind
		have += 1
