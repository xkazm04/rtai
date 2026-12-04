class_name OverclockFoes
extends RefCounted
## What a level does to the squad, pushed once a tick: how hard it presses (SquadMind reads
## `press`) and how long it rests between attacks. Only rest longer than the attack's own tell is
## cut, so every attack keeps its full warning.


static func drive(arena: CombatArena, clock: Overclock) -> void:
	var squad: ArenaSquad = arena.squad_ai
	if squad == null:
		return
	var press: float = clock.tuning.press[clock.level()]
	var cut: float = clock.tuning.gap_cut[clock.level()]
	for mind: SquadMind in squad.minds.values():
		mind.press = press
	if cut <= 0.0:
		return
	for h: Fighter in arena.hostiles:
		var mind: SquadMind = squad.minds.get(h.id, null)
		if mind != null and h.alive() and skips(arena.tick + h.id, cut):
			_shorten(h, mind.agent)


## True on the share `cut` of ticks, spread evenly: 0.25 is every fourth tick.
static func skips(tick: int, cut: float) -> bool:
	return floori((tick + 1) * cut) > floori(tick * cut)


static func _shorten(h: Fighter, e: EnemyAgent) -> void:
	var tell: int = e.arch.telegraph_ticks + 1
	if h.cooldown > tell:
		h.cooldown -= 1
	if e.cooldown > tell:
		e.cooldown -= 1
