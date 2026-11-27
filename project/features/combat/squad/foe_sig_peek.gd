class_name FoeSigPeek
extends FoeSig
## A patrol cop waits behind a box, then exposes its pistol for one complete burst.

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
	if _peek_since >= 0 and (not e.token or _burst_finished(mind)):
		_peek_since = -1
		_fire_from = -1
	if _peek_since < 0:
		_wait_in_cover(e, pit)
		if _peek_since == pit.tick:
			# Discard the approach path and the ordinary cover timer when the new leg starts.
			mind.forget_route()
	var outside: bool = _peek_since >= 0
	var target: Vector2 = _site.peek_spot if outside else _site.hide_spot
	mind.motion = EnemyAgent.State.ENGAGE if outside else EnemyAgent.State.COVER
	e.state = mind.motion
	mind.strafing = outside
	e.goal = target
	if outside:
		_settle(e, pit)
	else:
		_fighter.cooldown = maxi(0, _fighter.cooldown - 1)
	if not map.clear_line(e.pos, target):
		return mind.walk_to(target, map)
	return EnemyMotor.arrive(e, target, e.arch.speed_mps, 0.03)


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
	var boxes: Array[Rect2] = []
	for box: Rect2 in map.boxes_near(e.pos, radius_m):
		if pit.bounds.has_point(EnemySenses.cover_spot(box, pit.rivet_pos, e.radius())):
			boxes.append(box)
	var claims: Array[Vector2] = pit.claims(e)
	while not boxes.is_empty():
		var hide: Vector2 = EnemySenses.best_cover(e, pit.rivet_pos, boxes, claims)
		if not hide.is_finite():
			break
		for box: Rect2 in boxes:
			if EnemySenses.cover_spot(box, pit.rivet_pos, e.radius()) != hide:
				continue
			var site: FoeSigPeekSite = FoeSigPeekSite.new(box, hide)
			for point: Vector2 in site.sides(
				e.id, e.radius() + e.arch.sig.peek_out_m, pit.rivet_pos
			):
				if not pit.bounds.has_point(point):
					continue
				if (
					point.distance_to(pit.rivet_pos) <= _site_range(e)
					and map.sight_line(point, pit.rivet_pos)
				):
					site.peek_spot = point
					break
			if site.peek_spot.is_finite():
				return site
			boxes.erase(box)
			break
	return null


static func _site_range(e: EnemyAgent) -> float:
	return maxf(e.arch.attack_m, e.arch.weapon.reach_m)


func _keeps(e: EnemyAgent, pit: EnemyPit, map: GuardRouteMap) -> bool:
	for claim: Vector2 in pit.claims(e):
		if _site.hide_spot.distance_to(claim) < 1.0:
			return false
	return (
		EnemySenses.covers(_site.hide_spot, pit.rivet_pos, _site.cover_box, [])
		and not map.sight_line(_site.hide_spot, pit.rivet_pos)
		and _site.peek_spot.distance_to(pit.rivet_pos) <= _site_range(e)
		and map.sight_line(_site.peek_spot, pit.rivet_pos)
	)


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
