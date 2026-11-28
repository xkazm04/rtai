extends FoeRocketFlight
## Installed in the measurement copy before the gauntlet connects its own rocket listener.

var releases: Dictionary[Shot, Dictionary] = {}
var peak: int = 0
var living_ticks: int = 0
var token_ticks: int = 0
var target_ticks: int = 0
var waiting_ticks: int = 0
var _arena: WeakRef
var _pilot: WeakRef
var _run: GauntletRun
var _scored: bool = false


func attach(arena: CombatArena, pilot: GauntletPilot, run: GauntletRun) -> void:
	_arena = weakref(arena)
	_pilot = weakref(pilot)
	_run = run
	@warning_ignore("return_value_discarded")
	arena.struck.connect(_struck)
	@warning_ignore("return_value_discarded")
	burst.connect(_burst)


func sample(arena: CombatArena) -> void:
	var live: int = 0
	var squad: ArenaSquad = arena.squad_ai
	var bot: GauntletTestPlayer = _pilot.get_ref()
	for h: Fighter in arena.hostiles:
		if h.archetype != &"rocket_trooper" or not h.alive():
			continue
		live += 1
		if not squad.minds.has(h.id):
			continue
		var mind: SquadMind = squad.minds[h.id]
		var e: EnemyAgent = mind.agent
		living_ticks += 1
		token_ticks += int(e.token)
		target_ticks += int(bot._brain._target_id == h.id)
		if (
			not e.token
			and h.tell_left == 0
			and h.cooldown == 0
			and e.has_shot_at(squad.pit.rivet_pos)
		):
			if not mind.rocket.needs_relocation(e, squad.pit.rivet_pos, e.sees):
				waiting_ticks += int(
					count() < squad.pit.roster.max_shooters and arena.tick >= mind.stun_until
				)
	peak = maxi(peak, live)


func launch(h: Fighter, w: EnemyWeapon, target: Vector2, map: GuardRouteMap) -> Round:
	var shot: Round = super.launch(h, w, target, map)
	if h.archetype != &"rocket_trooper":
		return shot
	var arena: CombatArena = _arena.get_ref()
	var pit: EnemyPit = arena.squad_ai.pit
	var bot: GauntletTestPlayer = _pilot.get_ref()
	var focus: StringName = &""
	var holders: Array[String] = []
	var live: int = 0
	for foe: Fighter in arena.hostiles:
		if foe.id == bot._brain._target_id:
			focus = foe.archetype
		if foe.alive() and foe.archetype == &"rocket_trooper":
			live += 1
	for e: EnemyAgent in pit.agents:
		# FoeRocket._windup relinquishes the firing member's token just before launch.
		if not e.melee() and (e.token or e.id == h.id):
			holders.append("%s#%d" % [e.arch.id, e.id])
	var key: Shot = shot
	releases[key] = {
		"tick": arena.tick,
		"wave": _run.wave,
		"id": h.id,
		"speed_mps": pit.rivet_vel.length(),
		"distance_m": h.pos.distance_to(arena.rivet.pos),
		"live": live,
		"slots": EnemySquad.shooter_slots(pit.roster, EnemySquad.ranged(pit.agents)),
		"holders": holders,
		"bot_target": focus,
		"act": bot.act(),
		"hit": false,
		"impact_m": null,
	}
	return shot


func _struck(victim: Fighter, _dir: Vector2, _lethal: bool, weapon: StringName) -> void:
	if victim.kind == Fighter.Kind.RIVET and weapon == &"rocket":
		_scored = true


func _burst(at: Vector2, _radius: float, shot: Shot) -> void:
	if not releases.has(shot):
		return
	var arena: CombatArena = _arena.get_ref()
	releases[shot]["hit"] = _scored
	releases[shot]["impact_m"] = at.distance_to(arena.rivet.pos)
	_scored = false


func report() -> Dictionary:
	return {
		"seed": _run.seed,
		"peak": peak,
		"living_ticks": living_ticks,
		"token_ticks": token_ticks,
		"target_ticks": target_ticks,
		"waiting_ticks": waiting_ticks,
		"shots": releases.values(),
	}
