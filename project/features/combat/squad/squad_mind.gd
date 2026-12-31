class_name SquadMind
extends RefCounted

const S := EnemyAgent.State
const PLAN_TICKS: int = 12
const BLIND_LIMIT: int = 6 * SimClock.TICK_RATE
const COVER_RADIUS_M: float = 8.0
const SPACING_GAP_M: float = 1.5

var decision: SquadDecision
var sidestep: SquadDetour
var walker: FoeWalker
var sig: FoeSig
var turret: FoeTurret
var shield: FoeShield
var mobile_goal: Vector2 = Vector2.INF
var rocket: FoeRocket
var kerb: FoeKerb  # n45: null = off
var way: FoeWay  # n45: null = off
var agent: EnemyAgent
var stun_until: int = 0
var fallen_until: int = 0  # n45 FoeFallen: drawn lying on the ground till then
var immune_until: int = 0
## Rounds remaining when a token, range or sight interrupted the production trigger.
var paused_rounds: int = 0
var cover_ceiling: int = 0
var plan_pending: bool = false
var route_pending: bool = false
var search_ceiling: int = 0
var motion: EnemyAgent.State = S.ENGAGE
var strafing: bool = false
var press: float = 0.0  # weekend lab: OverclockFoes adds to the kind's aggression
## The hiding spot a token holder left, retained through its timed peek and return.
var _hide: Vector2 = Vector2.INF
var _peek: int = -1
var _return_until: int = -1
var _blind: int = 0
var _route: PackedVector2Array = PackedVector2Array()
var _next: int = 0
var _destination: Vector2 = Vector2.INF
var _plan_offset: int = 0
var _hold: SquadCoverHold = SquadCoverHold.new()


func _init(h: Fighter, arch: EnemyRoster.Archetype, roster: EnemyRoster = null) -> void:
	sig = FoeSig.make(arch, h) if roster != null and FoeSig.on(roster, arch.id) else null
	walker = FoeWalker.new() if arch.id == &"war_machine" else null
	shield = FoeShield.new() if arch.id == &"shield_robot" else null
	turret = FoeTurret.new() if arch.weapon.id == &"turret_gun" else null
	rocket = FoeRocket.new() if arch.weapon.id == &"rocket" else null
	kerb = FoeKerb.make(arch)
	way = FoeWay.make(arch)
	agent = EnemyAgent.make(h.id, arch, h.pos)
	agent.facing = h.facing
	agent.enter(S.ENGAGE)


func available(h: Fighter, arena: CombatArena) -> bool:
	if agent.arch.explicit_spawn and not agent.melee():
		return h.cooldown <= 1
	var cap: int = arena.tuning.weapon(agent.arch.production_weapon).cooldown_ticks
	if arena.squad_ai != null and FoeOwnGun.carries(h, agent, arena.squad_ai.pit.roster):
		cap = agent.arch.weapon.cooldown_ticks  # n31 lever 5: its own gun's cooldown
	return arena.tick >= _return_until and h.cooldown <= cap and agent.cooldown == 0


func destination() -> Vector2:
	if mobile_goal.is_finite():
		return mobile_goal
	return agent.goal if _destination.is_finite() else Vector2.INF


func velocity(pit: EnemyPit, map: GuardRouteMap, fallen: float) -> Vector2:
	var e: EnemyAgent = agent
	_blind = 0 if e.sees else _blind + 1
	if _panics(pit, map, fallen):
		if decision != null:
			decision.interrupt(e, pit, SquadDecision.Why.PANIC)
		return _walk()
	_update_peek(pit.tick, pit.rivet_pos)
	var led: Vector2 = _led(pit, map)
	if led.is_finite():
		return led
	if plan_pending or (pit.tick + e.id - _plan_offset) % PLAN_TICKS == 0:
		var overdue: bool = plan_pending
		var held: bool = pit.roster.cover_sticky and _keeps(pit)
		if not held:
			_plan(pit, map)
			if decision != null:
				decision.remember(self, pit)
		# Keep a granted slot so the same pair does not collide every twelve ticks.
		if overdue and not plan_pending:
			_plan_offset = (pit.tick + e.id) % PLAN_TICKS
	e.state = motion
	return SquadApproach.orbit(e, pit, press) if strafing else _walk()


## A morale break and the flee that follows it: true while this member runs from Rivet.
func _panics(pit: EnemyPit, map: GuardRouteMap, fallen: float) -> bool:
	var e: EnemyAgent = agent
	var panic_ticks: int = pit.roster.panic_ticks
	if not e.melee():
		panic_ticks = roundi(panic_ticks * FoePress.panic_scale(pit.roster))
	if fallen > e.arch.morale and EnemyBrain.break_morale(e, fallen, panic_ticks):
		motion = S.PANIC
		_hold.clear(SquadCoverHold.PANIC)
	if motion != S.PANIC:
		return false
	e.timer -= 1
	if e.timer > 0:
		if e.timer == panic_ticks - 1 or (pit.tick + e.id) % PLAN_TICKS == 0:
			_set_goal(e.pos + pit.rivet_pos.direction_to(e.pos) * 4.0, map)
		return true
	motion = S.ENGAGE
	_destination = Vector2.INF
	return false


## Squad orders take priority over a detour or the member's signature move.
func _led(pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var out: Vector2 = pit.tactics.order(self, pit, map) if pit.tactics != null else Vector2.INF
	if out.is_finite():
		return out
	return sig.velocity(self, pit, map) if sig != null else Vector2.INF


## Only count a peek in reach. Distant sight can spend it all walking.
func _update_peek(tick: int, target: Vector2) -> void:
	if tick < _return_until:
		if agent.pos.distance_to(_hide) < 0.45:
			_return_until = mini(_return_until, tick + PLAN_TICKS)
		return
	if not agent.token:
		_peek = -1
		return
	if _peek < 0 and motion == S.COVER:
		_peek = agent.arch.peek_ticks
	if _peek < 0 or not agent.has_shot_at(target):
		return
	_peek -= 1
	if _peek <= 0:
		agent.token = false
		_return_until = tick + BLIND_LIMIT
		_peek = -1


func _plan(pit: EnemyPit, map: GuardRouteMap) -> void:
	var e: EnemyAgent = agent
	var slot: int = (pit.tick + e.id) / PLAN_TICKS
	var draw: float = float(hash(Vector2i(e.id, slot)) & 0xffff) / 65536.0
	var blind_limit: float = BLIND_LIMIT * lerpf(1.0, 0.25, minf(e.arch.aggression + press, 1.0))
	var seek_cover: bool = not e.token and _blind <= blind_limit and draw < e.arch.cover_bias
	plan_pending = pit.tick >= _return_until and seek_cover and map.cover_searches >= cover_ceiling
	if plan_pending:
		return
	strafing = false
	motion = S.ENGAGE
	_return_until = SquadCoverHold.rest(pit, e, _hide, _return_until)
	if SquadPosts.returning(self, pit, _hide, _return_until):
		motion = S.COVER
		_set_goal(_hide, map)
		return
	if seek_cover and pit.tick >= _return_until and not SquadInPicture.hides(pit, e.pos):
		var boxes: Array[Rect2] = map.boxes_near(e.pos, COVER_RADIUS_M)
		var spot: Vector2 = SquadPosts.best(self, pit, boxes)
		if spot.is_finite() and (decision == null or not decision.prefers(self, pit, spot)):
			motion = S.COVER
			_hide = spot
			_hold.take(spot, pit.rivet_pos, e.radius(), boxes)
			_set_goal(spot, map)
			return
	var flanks: bool = _flanks(pit, blind_limit)
	if flanks or (e.sees and pit.tactics != null and pit.tactics.runs(e)):
		motion = S.FLANK
		var next: Vector2 = (
			EnemyBrain.flank_spot(e, pit) if flanks else pit.tactics.waypoint(e, pit)
		)
		if decision == null or not decision.prefers(self, pit, next):
			_set_goal(SquadInPicture.inward(pit, next), map)
	elif e.sees and not SquadSight.walled(e, pit, map):
		strafing = true
		_destination = Vector2.INF
		route_pending = false
	else:
		_set_goal(SquadSight.where(e, pit), map, true)  # n39: the last seen spot (off = Rivet)


func _flanks(pit: EnemyPit, blind_limit: float) -> bool:
	var e: EnemyAgent = agent
	if e.melee() or e.token or not e.arch.flanks or pit.holder_centroid() == Vector2.INF:
		return false
	return _blind <= blind_limit and pit.tick >= _return_until


func _keeps(pit: EnemyPit) -> bool:
	if not _hold.held() or motion != S.COVER or _hide != _hold.spot or pit.tick < _return_until:
		return false
	if SquadInPicture.hides(pit, _hide):
		return false
	var why: StringName = SquadCoverHold.reason(_hold, agent, pit.rivet_pos, motion == S.PANIC)
	if why != SquadCoverHold.KEEP:
		_hold.clear(why)
		return false
	plan_pending = false
	return true


func _set_goal(goal: Vector2, map: GuardRouteMap, known_blocked: bool = false) -> void:
	var bounds: Rect2 = decision.bounds if decision != null else map.region()
	agent.goal = goal.clamp(bounds.position, bounds.end)
	if agent.goal.floor() == _destination.floor():
		return
	_destination = agent.goal
	route_pending = (
		(known_blocked and agent.goal == goal) or not map.clear_line(agent.pos, agent.goal)
	)
	if not route_pending:
		_route.clear()
		if way != null:
			way.instead = Vector2.INF
	retry_route(map)


func retry_route(map: GuardRouteMap) -> void:
	if route_pending and map.searches < search_ceiling:
		_next = 0
		_route = map.route(agent.pos, agent.goal)
		if way != null:
			_route = way.route(agent.pos, agent.goal, _route)
		route_pending = false


func walk_to(target: Vector2, map: GuardRouteMap) -> Vector2:
	_set_goal(target, map, true)
	return _walk()


func _walk() -> Vector2:
	if way != null:
		_next = way.passed(agent.pos, _route, _next)
		return way.along(agent, _route, _next)
	if _next < _route.size() and agent.pos.distance_to(_route[_next]) < 0.4:
		_next += 1
	if _next < _route.size():
		return agent.pos.direction_to(_route[_next]) * agent.arch.speed_mps
	return EnemyMotor.arrive(agent, agent.goal, agent.arch.speed_mps)


func swing(h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	FoeAttacks.swing(self, h, arena, map)


func forget_route() -> void:
	if rocket != null:
		rocket.forget_site()
	mobile_goal = Vector2.INF
	_route.clear()
	_next = 0
	_destination = Vector2.INF
	_hide = Vector2.INF
	_hold.clear()
	_return_until = -1
	_peek = -1
	strafing = false
	_blind = 0
	agent.goal = agent.pos
	route_pending = false
	plan_pending = true
