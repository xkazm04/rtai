class_name ArenaSquad
extends RefCounted
## Steps living wave members in fighter ID order under the shared planning budget.

const ROUTES_PER_TICK: int = 2

var mounts: FoeMounts = FoeMounts.new()
var moves: MoveTable = MoveTable.shipped()
var carry: MoveCarry
var shield_cover: FoeShieldCover = FoeShieldCover.new()
var rockets: FoeRocketFlight = FoeRocketFlight.new()
## wk 04: foes arriving by car (07's VC-17 asks through it; FoeArrivals).
var arrivals: FoeArrivals = FoeArrivals.new()
## --squad-reads: instant answers to Rivet's hands (default off, untouched).
var reacts: FoeReacts = FoeReacts.shipped()
var pit: EnemyPit = EnemyPit.new(EnemyRoster.shipped(EnemyRoster.TABLE, true), null)
var minds: Dictionary[int, SquadMind] = {}
var gaits: FoeGaitDrive = FoeGaitDrive.new(pit.roster)
var plant_no_separation: bool = false
var in_picture: SquadInPicture = null  ## n45 --in-picture-n45; the free city and the arenas set it.
var _map: GuardRouteMap
var _wave: Dictionary[Fighter, bool] = {}
var _fallen: float = 0.0


func _init(map: GuardRouteMap) -> void:
	set_route_map(map)
	pit.tactics = SquadTactics.shipped()  # n39 --squad-tactics (null = off)
	pit.conductor = SquadConductor.shipped()  # n43 --conductor-n43 (null = off)


func set_route_map(map: GuardRouteMap) -> void:
	_map = map
	pit.bounds = map.region().grow(-GuardRouteMap.WALL_MARGIN_M)
	pit.apart = FoeApart.shipped(map)  # n45 --riot-mill-n45 (null = off)
	for h: Fighter in _wave:
		h.pursuit = GuardPursuit.new(map)
	for mind: SquadMind in minds.values():
		mind.forget_route()


## Only the encounter spawner enrolls guards. Station spawns retain their own guard behaviour.
func spawn_member(arena: CombatArena, at: Vector2, id: StringName = &"") -> Fighter:
	var h: Fighter = arena.spawn_guard(at)
	if arena.guard_map != _map:
		h.pursuit = GuardPursuit.new(_map)
	_wave[h] = true
	SquadEnroll.dress(self, arena, h, pit.roster.archetype(id))
	return h


func clear_wave() -> void:
	shield_cover.carriers.clear()
	mounts.anchors.clear()
	_wave.clear()
	minds.clear()
	pit.agents.clear()


func owns(h: Fighter) -> bool:
	return _wave.has(h)


## A bolt can land on a newly spawned member before the first squad assignment.
func mind_for(h: Fighter) -> SquadMind:
	if not minds.has(h.id):
		minds[h.id] = SquadMind.new(h, pit.roster.archetype(h.archetype), pit.roster)
	return minds[h.id]


## Wave members step in ID order before station navigation can spend their route budget.
## Everyone outside the wave keeps the arena's original step order.
func assign(arena: CombatArena) -> Array[Fighter]:
	rockets.collect(arena)
	RivetTrack.feed(pit, arena)
	pit.shown = null if in_picture == null or SquadApproach.street(pit) else in_picture
	pit.agents.clear()
	var shooters: Array[EnemyAgent] = []
	var active: Dictionary[int, SquadMind] = {}
	var ordered: Array[Fighter] = []
	var others: Array[Fighter] = []
	for h: Fighter in arena.hostiles:
		if owns(h) and h.alive() and not h.brain_owned and h.kind == Fighter.Kind.GUARD:
			ordered.append(h)
		else:
			others.append(h)
	ordered.sort_custom(func(a: Fighter, b: Fighter) -> bool: return a.id < b.id)
	for h: Fighter in ordered:
		var mind: SquadMind = mind_for(h)
		active[h.id] = mind
		if _held(mind, h, arena):
			continue
		mind.agent.pos = h.pos
		FoeWay.know(mind, pit.bounds, _map)
		pit.agents.append(mind.agent)
		if _may_begin(mind, h, arena):
			shooters.append(mind.agent)
		else:
			mind.agent.token = false
	minds = active
	_schedule()
	SquadMemory.begin_for(arena, _map)  # n43 --hunters-n43 (null = off)
	EnemySquad.hand_out(arena, shooters)
	_update_morale()
	if pit.tactics != null:
		pit.tactics.plan(pit, _map, arena)
	SquadMemory.end_for(pit)
	ordered.append_array(others)
	return ordered


## Something on the ground holds it fast: its turn, its burst and its swing are over.
func _held(mind: SquadMind, h: Fighter, arena: CombatArena) -> bool:
	var fx: FighterFx = arena.areas.effect(h) if arena.areas != null else null
	if fx == null or mind.walker != null or not fx.holds():
		return false
	mind.agent.token = false
	mind.paused_rounds = 0
	h.swing_left = 0
	return true


## Up from the ground, its weapon ready, and (n45) in the picture.
func _may_begin(mind: SquadMind, h: Fighter, arena: CombatArena) -> bool:
	if not FoeFallen.may_act(mind, arena.tick) or not mind.available(h, arena):
		return false
	return pit.shown == null or not pit.shown.waits(mind, h, arena)


## Agents are already sorted by id. Drain last tick's requests before admitting new ones.
func _schedule() -> void:
	if pit.apart != null:
		pit.apart.map = _map  # a street changes it without set_route_map
	var slots: int = ceili(float(pit.agents.size()) / SquadMind.PLAN_TICKS)
	var cover_ceiling: int = _map.cover_searches + slots
	var route_ceiling: int = _map.searches + ROUTES_PER_TICK
	for e: EnemyAgent in pit.agents:
		var mind: SquadMind = minds[e.id]
		mind.cover_ceiling = cover_ceiling
		mind.search_ceiling = route_ceiling
		mind.retry_route(_map)


func _update_morale() -> void:
	var lost: int = 0
	for h: Fighter in _wave:
		lost += int(not h.alive())
	_fallen = float(lost) / _wave.size() if not _wave.is_empty() else 0.0


## The share of the enrolled wave that is down.
func fallen() -> float:
	return _fallen


func step(h: Fighter, arena: CombatArena, rng: RandomNumberGenerator) -> Shot:
	var mind: SquadMind = minds[h.id]
	if arena.tick < mind.stun_until:
		return null
	FoeFallen.rest(mind, h, arena.tick)  # n45: no blow and no round from the ground
	var e: EnemyAgent = mind.agent
	e.pos = h.pos
	e.sees = SquadBonnet.sees(_map, pit, e.pos)  # n40: over its car
	if pit.shown != null and pit.shown.comes(mind, h, arena, _map):
		return null  # n45: into the picture first
	var knows: SquadMemory = SquadMemory.of(pit)
	if knows == null:
		return _act(mind, h, arena, rng)
	knows.show(e, pit)  # n43: his true position only to a member that sees him
	var shot: Shot = _act(mind, h, arena, rng)
	knows.restore(pit)
	return shot


func _act(mind: SquadMind, h: Fighter, arena: CombatArena, rng: RandomNumberGenerator) -> Shot:
	var e: EnemyAgent = mind.agent
	if mind.walker != null:
		return mind.walker.step(mind, h, arena, _map)
	if mind.turret != null:
		return mind.turret.step(e, h, arena)
	if mind.rocket != null:
		return mind.rocket.step(mind, h, arena, self, _map)
	var shot: Shot
	if reacts.enabled and reacts.step(mind, h, arena, pit, _map):
		return null
	if NewFoes.is_kind(h.archetype):  # n39 foes: the new kinds' own brains (--new-foes)
		shot = NewFoes.step(mind, h, arena, _map)
	elif mind.shield != null:
		mind.shield.step(mind, h, arena, _map)
	elif mind.sig is FoeSigPlant and (mind.sig as FoeSigPlant).engages(mind, h, self):
		shot = (mind.sig as FoeSigPlant).step(mind, h, self, _map)
	elif not gaits.close.step(mind, h, arena, _map, pit):
		var desired: Vector2 = shield_cover.velocity(mind, self, _map, _fallen)
		desired = ConductorCheck.steer(e, pit, SquadEntry.paced(pit, e, desired))  # n43, n39
		if h.swing_left > 0:
			desired = ConductorCheck.draw_back(e, pit)  # n43: zero but on top of him
		if not plant_no_separation and not mind.mobile_goal.is_finite():
			var gap: float = EnemyMotor.SEPARATION_GAP_M if e.melee() else SquadMind.SPACING_GAP_M
			var push: Vector2 = EnemyMotor.separation(e, pit.agents, pit, gap, true)
			desired += mind.sig.separation(push, pit.rivet_pos - e.pos) if mind.sig else push
		if h.swing_left == 0:
			desired = FoeKerb.way(mind, desired, pit, _map)  # n45: not on the spot
			if pit.shown != null:
				desired = pit.shown.steer(mind, desired, pit)
		gaits.steer(mind, desired, pit)
		h.pos = e.pos
		h.facing = e.facing
		if e.melee():
			mind.swing(h, arena, _map)
		else:
			shot = _ranged(mind, h, arena, rng)
			gaits.run_gun.note(mind, h, pit.tick)
	return shot


func _ranged(mind: SquadMind, h: Fighter, arena: CombatArena, rng: RandomNumberGenerator) -> Shot:
	var e: EnemyAgent = mind.agent
	var open: bool = gaits.may_fire(mind, pit.tick, h)
	if open and pit.tactics != null:  # n39: not through a mate, not into a fresh parry
		open = pit.tactics.may_fire(e, pit)
	if e.arch.explicit_spawn:
		return FoeAttacks.trigger(e, h, arena, open)
	var ready: bool = e.token and e.has_shot_at(pit.rivet_pos) and open
	ready = ready and (mind.sig == null or mind.sig.may_fire(mind, pit.tick))
	if not ready or not SquadBonnet.sees(_map, pit, h.pos):
		FoePress.gate(h, mind, pit.roster)
		return null
	if mind.paused_rounds > 0:
		h.burst_left = mind.paused_rounds
		mind.paused_rounds = 0
	var left: int = h.burst_left
	var shot: Shot = FoeOwnGun.trigger(h, mind, arena, pit, rng)
	if shot != null:
		e.shot_tick = pit.tick
	if shot != null or left > 0:
		e.state = EnemyAgent.State.FIRE
	elif h.burst_left > 0:
		e.state = EnemyAgent.State.WINDUP
	elif mind.motion == EnemyAgent.State.ENGAGE:
		e.state = EnemyAgent.State.RECOVER
	return shot
