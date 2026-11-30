class_name FoeSigPair
extends FoeSig
## One SWAT member holds the firing lane while its partner runs to the next flank.

const ARRIVAL_M: float = 1.0

var _pit_ref: WeakRef
var _held_tick: int = -1
var _drove: bool = false


func velocity(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	var other: EnemyAgent = FoeSigPairGait.partner_for(e, pit)
	if other == null:
		return _release(mind)
	var gait: FoeSigPairGait = e.gait as FoeSigPairGait
	gait.watch(mind)
	var first: EnemyAgent = e if e.id < other.id else other
	var second: EnemyAgent = other if first == e else e
	var pair: FoeSigPairGait = first.gait as FoeSigPairGait
	if pair.decided_tick != pit.tick:
		_decide(first, second, pair, pit, map)
	if not pair.flank.is_finite():
		return _release(mind)
	var holds: bool = pair.suppressor_id == e.id
	gait.take_role(pit.tick, holds)
	_drove = true
	mind.strafing = false
	mind.motion = EnemyAgent.State.ENGAGE if holds else EnemyAgent.State.FLANK
	e.state = mind.motion
	if holds or not _running(other, e, pair, pit.tick):
		if _pit_ref == null:
			_pit_ref = weakref(pit)
		_held_tick = pit.tick
		e.vel = Vector2.ZERO
		e.goal = e.pos
		return Vector2.ZERO
	return _run_to(mind, pair, pit, map)


static func _run_to(
	mind: SquadMind, pair: FoeSigPairGait, pit: EnemyPit, map: GuardRouteMap
) -> Vector2:
	var e: EnemyAgent = mind.agent
	e.goal = pair.flank
	var via: Vector2 = e.goal
	# Round Rivet on the flanking lane before cutting across to the firing spot.
	var ahead: float = e.pos.x - pit.rivet_pos.x
	if (
		e.arch.sig.flank_deg == 0.0
		and ahead * (e.goal.x - pit.rivet_pos.x) < 0.0
		and absf(e.pos.y - e.goal.y) > ARRIVAL_M
	):
		var corner: Vector2 = Vector2(pit.rivet_pos.x + signf(ahead) * e.arch.danger_m, e.goal.y)
		if absf(ahead) > e.arch.danger_m and (map == null or map.clear_line(e.pos, corner)):
			via = corner
	var direction: Vector2 = e.pos.direction_to(via)
	if map != null and not map.clear_line(e.pos, via):
		direction = mind.walk_to(via, map).normalized()
	var run: Vector2 = direction * e.gait.speed_cap(e.arch)
	if pair.run_tick == pit.tick:
		e.vel = run
	return run


func may_fire(mind: SquadMind, tick: int) -> bool:
	var gait: FoeSigPairGait = mind.agent.gait as FoeSigPairGait
	return gait == null or gait.role_tick != tick or gait.mode == FoeGait.Mode.FIGHT


func separation(push: Vector2, _toward: Vector2) -> Vector2:
	var pit: EnemyPit = _pit_ref.get_ref() if _pit_ref != null else null
	return Vector2.ZERO if pit != null and _held_tick == pit.tick else push


func _release(mind: SquadMind) -> Vector2:
	if _drove:
		_held_tick = -1
		mind.forget_route()
		mind.motion = EnemyAgent.State.ENGAGE
		_drove = false
	return Vector2.INF


static func _decide(
	first: EnemyAgent, second: EnemyAgent, pair: FoeSigPairGait, pit: EnemyPit, map: GuardRouteMap
) -> void:
	pair.decided_tick = pit.tick
	if pair.suppressor_id < 0:
		var slot: int = pit.tick / first.arch.sig.swap_ticks
		pair.suppressor_id = first.id if (slot + pair.pair_index) % 2 == 0 else second.id
	var holder: EnemyAgent = first if pair.suppressor_id == first.id else second
	var mover: EnemyAgent = second if holder == first else first
	(first.gait as FoeSigPairGait).observe_trigger(first, pit)
	(second.gait as FoeSigPairGait).observe_trigger(second, pit)
	for member: EnemyAgent in [holder, mover]:
		if member.pos.distance_to(pit.rivet_pos) < member.arch.danger_m:
			pair.clear_run()
			return
	var underway: bool = pair.run_tick != FoeGait.NEVER
	var can_hold: bool = _can_cover(holder, pit, map)
	var handoff: bool = not can_hold or (underway and _finished_leg(mover, pair, pit))
	if handoff and _can_cover(mover, pit, map):
		pair.change_holder(mover.id)
		var previous: EnemyAgent = holder
		holder = mover
		mover = previous
	elif handoff or (mover.gait as FoeSigPairGait).unavailable(pit.tick):
		pair.clear_run()
		return
	if pair.run_tick == FoeGait.NEVER:
		var cover: Vector2 = FoeSigPairCover.goal(holder, mover, pit, map)
		pair.flank = cover if cover.is_finite() else _flank(holder, mover, pit, map)
	if not holder.token and mover.token:
		holder.token = true
		holder.token_ticks = 0
		mover.token = false


static func _running(
	holder: EnemyAgent, mover: EnemyAgent, pair: FoeSigPairGait, tick: int
) -> bool:
	if pair.run_tick == FoeGait.NEVER:
		var gun: FoeSigPairGait = holder.gait as FoeSigPairGait
		# A lower-ID holder already stepped. A higher-ID holder steps just after the mover.
		var released: bool = holder.shot_tick == tick
		if holder.id > gun.partner_id:
			released = holder.token and gun.round_due
		if released:
			pair.start_run(mover, tick)
	return pair.run_tick != FoeGait.NEVER


static func _finished_leg(mover: EnemyAgent, pair: FoeSigPairGait, pit: EnemyPit) -> bool:
	if mover.pos.distance_to(pair.flank) <= ARRIVAL_M:
		return true
	return pit.tick >= pair.swap_tick


static func _flank(
	holder: EnemyAgent, mover: EnemyAgent, pit: EnemyPit, map: GuardRouteMap
) -> Vector2:
	if holder.arch.sig.flank_deg > 0.0:
		return _angular_flank(holder, mover, pit, map)
	var at: Vector2 = pit.rivet_pos
	var behind: Vector2 = at - holder.pos
	var along: float = signf(behind.x)
	if along == 0.0:
		along = 1.0 if holder.id < mover.id else -1.0
	var across: float = 1.0 if mover.pos.y >= at.y else -1.0
	var bounds: Rect2 = pit.bounds.grow(-holder.radius())
	var room: float = bounds.end.y - at.y if across > 0.0 else at.y - bounds.position.y
	if room < holder.arch.danger_m and room < bounds.size.y * 0.5:
		across = -across
	var fallback: Vector2 = Vector2.INF
	for lane: float in [across, -across, 0.0]:
		var offset: Vector2 = Vector2(along * holder.arch.preferred_m, lane * holder.arch.danger_m)
		var goal: Vector2 = (at + offset).clamp(bounds.position, bounds.end)
		if (goal.x - at.x) * along <= 0.0 or behind.dot(goal - at) < 0.0:
			continue
		if not fallback.is_finite():
			fallback = goal
		if map == null or (map.clear_line(mover.pos, goal) and map.clear_line(goal, at)):
			return goal
	return fallback


static func _angular_flank(
	holder: EnemyAgent, mover: EnemyAgent, pit: EnemyPit, map: GuardRouteMap
) -> Vector2:
	var at: Vector2 = pit.rivet_pos
	var ray: Vector2 = at.direction_to(mover.pos)
	var cover: Vector2 = at.direction_to(holder.pos)
	var side: float = signf(cover.cross(ray))
	if side == 0.0:
		var gait: FoeSigPairGait = mover.gait as FoeSigPairGait
		side = 1.0 if gait.pair_index % 2 == 0 else -1.0
	var angle: float = deg_to_rad(mover.arch.sig.flank_deg)
	var ring: float = mover.arch.preferred_m
	var near: float = mover.arch.danger_m + ARRIVAL_M
	var bounds: Rect2 = pit.bounds.grow(-mover.radius())
	for radius: float in [ring, (ring + near) * 0.5, near]:
		for turn: float in [side, -side]:
			var arm: Vector2 = ray.rotated(turn * angle)
			var separation_rad: float = absf(cover.angle_to(arm))
			if separation_rad < angle and not is_equal_approx(separation_rad, angle):
				continue
			var goal: Vector2 = at + arm * radius
			if not bounds.has_point(goal):
				continue
			if map == null or (map.clear_line(mover.pos, goal) and map.clear_line(goal, at)):
				return goal
	return Vector2.INF


static func _can_cover(e: EnemyAgent, pit: EnemyPit, map: GuardRouteMap) -> bool:
	var gait: FoeSigPairGait = e.gait as FoeSigPairGait
	if gait.unavailable(pit.tick) or e.pos.distance_to(pit.rivet_pos) > e.arch.attack_m:
		return false
	return map.sight_line(e.pos, pit.rivet_pos) if map != null else e.sees
