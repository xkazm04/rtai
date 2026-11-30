class_name FoeSigPeek
extends FoeSig
## Patrols step out for a burst or hold a visible edge when the row specifies zero step-out.

const ARRIVED_M: float = 0.6
const FIRE_SPOT_M: float = 0.3

var _fighter: Fighter
var _site: FoeSigPeekSite
var _hidden_since: int = -1
var _peek_since: int = -1
var _fire_from: int = -1
var _driven_tick: int = -1
var _next_plan: int = -1
var _gait: FoeSigPeekGait = FoeSigPeekGait.new()


func _init(fighter: Fighter) -> void:
	_fighter = fighter


func velocity(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	if FoeGait.urgent(false, e.pos.distance_to(pit.rivet_pos), e.arch):
		_leave(mind)
		return Vector2.INF
	if pit.tick >= _next_plan:
		if _site != null and not _keeps(e, pit, map):
			_leave(mind)
		if _site == null:
			if map.cover_searches >= mind.cover_ceiling:
				_next_plan = pit.tick + SquadMind.PLAN_TICKS / 2 + e.id % 5
				return Vector2.INF
			_site = pick(e, pit, map, e.arch.attack_m)
		_next_plan = pit.tick + SquadMind.PLAN_TICKS
	if _site == null:
		return Vector2.INF
	_driven_tick = pit.tick
	e.gait = _gait
	var holds: bool = e.arch.sig.peek_out_m == 0.0
	if not holds:
		_cycle(mind, pit)
	var outside: bool = _peek_since >= 0
	var target: Vector2 = _site.peek_spot if outside else _site.hide_spot
	mind.motion = EnemyAgent.State.ENGAGE if outside else EnemyAgent.State.COVER
	e.state = mind.motion
	mind.strafing = outside
	e.goal = target
	if outside or holds:
		_settle(e, pit)
	elif not FoePress.reload_always(pit.roster):
		_fighter.cooldown = maxi(0, _fighter.cooldown - 1)
	if not map.clear_line(e.pos, target):
		return mind.walk_to(target, map)
	return EnemyMotor.arrive(e, target, e.arch.speed_mps, 0.03)


func _cycle(mind: SquadMind, pit: EnemyPit) -> void:
	var e: EnemyAgent = mind.agent
	if _peek_since >= 0 and (not e.token or _burst_finished(mind)):
		_peek_since = -1
		_fire_from = -1
	if _peek_since < 0:
		_wait_in_cover(e, pit)
		if _peek_since == pit.tick:
			# Discard the approach path and the ordinary cover timer when the new leg starts.
			mind.forget_route()


func may_fire(mind: SquadMind, tick: int) -> bool:
	if _driven_tick != tick:
		return true
	return (
		_fire_from >= 0
		and tick >= _fire_from
		and mind.agent.pos.distance_to(_site.peek_spot) <= FIRE_SPOT_M
	)


static func pick(
	e: EnemyAgent, pit: EnemyPit, map: GuardRouteMap, radius_m: float
) -> FoeSigPeekSite:
	var claims: Array[Vector2] = pit.claims(e)
	var best: FoeSigPeekSite
	var nearest: float = INF
	for box: Rect2 in map.boxes_near(e.pos, radius_m):
		var hide: Vector2 = EnemySenses.cover_spot(box, pit.rivet_pos, e.radius())
		var site: FoeSigPeekSite = FoeSigPeekSite.new(box, hide)
		if not _choose(site, e, pit, map, claims):
			continue
		var distance: float = e.pos.distance_squared_to(site.hide_spot)
		if distance < nearest:
			best = site
			nearest = distance
	return best


static func _choose(
	site: FoeSigPeekSite, e: EnemyAgent, pit: EnemyPit, map: GuardRouteMap, claims: Array[Vector2]
) -> bool:
	var points: PackedVector2Array
	var holds: bool = e.arch.sig.peek_out_m == 0.0
	if holds:
		points = site.hold_spots(e.id, e.radius(), EnemySenses.COVER_GAP_M, pit.rivet_pos)
	else:
		if not pit.bounds.has_point(site.hide_spot) or _claimed(site.hide_spot, claims):
			return false
		if not EnemySenses.covers(site.hide_spot, pit.rivet_pos, site.cover_box, []):
			return false
		points = site.sides(e.id, e.radius() + e.arch.sig.peek_out_m, pit.rivet_pos)
	for point: Vector2 in points:
		if not pit.bounds.has_point(point) or (holds and _claimed(point, claims)):
			continue
		if _has_lane(point, e, pit, map):
			site.peek_spot = point
			if holds:
				site.hide_spot = point
			return true
	return false


static func _has_lane(point: Vector2, e: EnemyAgent, pit: EnemyPit, map: GuardRouteMap) -> bool:
	var reach: float = maxf(e.arch.attack_m, e.arch.weapon.reach_m)
	return point.distance_to(pit.rivet_pos) <= reach and map.sight_line(point, pit.rivet_pos)


static func _claimed(point: Vector2, claims: Array[Vector2]) -> bool:
	for claim: Vector2 in claims:
		if point.distance_to(claim) < 1.0:
			return true
	return false


func _keeps(e: EnemyAgent, pit: EnemyPit, map: GuardRouteMap) -> bool:
	for claim: Vector2 in pit.claims(e):
		if _site.hide_spot.distance_to(claim) < 1.0:
			return false
	if e.arch.sig.peek_out_m > 0.0:
		if not EnemySenses.covers(_site.hide_spot, pit.rivet_pos, _site.cover_box, []):
			return false
		if map.sight_line(_site.hide_spot, pit.rivet_pos):
			return false
	return _has_lane(_site.peek_spot, e, pit, map)


func _wait_in_cover(e: EnemyAgent, pit: EnemyPit) -> void:
	if e.sees or e.pos.distance_to(_site.hide_spot) > ARRIVED_M:
		_hidden_since = -1
	elif _hidden_since < 0:
		_hidden_since = pit.tick
	elif e.token and pit.tick - _hidden_since >= e.arch.sig.hide_ticks:
		_peek_since = pit.tick
		_hidden_since = -1


func _burst_finished(mind: SquadMind) -> bool:
	return (
		mind.agent.shot_tick >= _peek_since and _fighter.burst_left == 0 and mind.paused_rounds == 0
	)


func _settle(e: EnemyAgent, pit: EnemyPit) -> void:
	if _peek_since >= 0 or e.pos.distance_to(_site.peek_spot) <= FIRE_SPOT_M:
		_gait.peek_tick = pit.tick
	if not e.sees or e.pos.distance_to(_site.peek_spot) > FIRE_SPOT_M:
		_fire_from = -1
	elif _fire_from < 0:
		_fire_from = pit.tick + pit.roster.gait_settle_ticks


func _leave(mind: SquadMind) -> void:
	if _site != null:
		mind.forget_route()
		mind.motion = EnemyAgent.State.ENGAGE
		_site = null
		_peek_since = -1
		_fire_from = -1
		_hidden_since = -1
