class_name FoeSigPair
extends FoeSig
## One SWAT member holds the firing lane while its partner runs to the next flank.

const ARRIVAL_M: float = 1.0

var _pit_ref: WeakRef
var _held_tick: int = -1
var _drove: bool = false


func velocity(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	var other: EnemyAgent = _partner(e, pit)
	if other == null:
		return _release(mind)
	var first: EnemyAgent = e if e.id < other.id else other
	var second: EnemyAgent = other if first == e else e
	var pair: FoeSigPairGait = first.gait as FoeSigPairGait
	if pair.decided_tick != pit.tick:
		_decide(first, second, pair, pit, map)
	if not pair.flank.is_finite():
		return _release(mind)
	var holds: bool = pair.suppressor_id == e.id
	var gait: FoeSigPairGait = e.gait as FoeSigPairGait
	gait.take_role(pit.tick, holds)
	_drove = true
	mind.strafing = false
	mind.motion = EnemyAgent.State.ENGAGE if holds else EnemyAgent.State.FLANK
	e.state = mind.motion
	if holds or not _running(other, pair, pit.tick):
		if _pit_ref == null:
			_pit_ref = weakref(pit)
		_held_tick = pit.tick
		e.vel = Vector2.ZERO
		e.goal = e.pos
		return Vector2.ZERO
	e.goal = pair.flank
	var direction: Vector2 = e.pos.direction_to(e.goal)
	if map != null and not map.clear_line(e.pos, e.goal):
		direction = mind.walk_to(e.goal, map).normalized()
	var run: Vector2 = direction * gait.speed_cap(e.arch)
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


## ArenaSquad.assign supplies live agents in ID order. Match unpaired members only.
static func _partner(e: EnemyAgent, pit: EnemyPit) -> EnemyAgent:
	var gait: FoeSigPairGait = e.gait as FoeSigPairGait
	var waiting: EnemyAgent
	var rank: int = 0
	for member: EnemyAgent in pit.agents:
		if member.arch.id != e.arch.id or not member.alive():
			continue
		if gait != null:
			if member.id == gait.partner_id:
				return member
		elif not member.gait is FoeSigPairGait:
			if waiting == null:
				waiting = member
			else:
				if waiting == e or member == e:
					var index: int = rank / 2
					waiting.gait = FoeSigPairGait.new(waiting.gait, member.id, index)
					member.gait = FoeSigPairGait.new(member.gait, waiting.id, index)
					return member if waiting == e else waiting
				waiting = null
		rank += 1
	return null


static func _decide(
	first: EnemyAgent, second: EnemyAgent, pair: FoeSigPairGait, pit: EnemyPit, map: GuardRouteMap
) -> void:
	pair.decided_tick = pit.tick
	if pair.suppressor_id < 0:
		var slot: int = pit.tick / first.arch.sig.swap_ticks
		pair.suppressor_id = first.id if (slot + pair.pair_index) % 2 == 0 else second.id
	var holder: EnemyAgent = _holder_for(first, second, pair)
	var mover: EnemyAgent = second if holder == first else first
	(first.gait as FoeSigPairGait).observe_trigger(first, pit)
	(second.gait as FoeSigPairGait).observe_trigger(second, pit)
	if holder.pos.distance_to(pit.rivet_pos) < holder.arch.danger_m:
		pair.clear_run()
		return
	if (
		pair.run_tick == FoeGait.NEVER
		and mover.pos.distance_to(pit.rivet_pos) < mover.arch.danger_m
	):
		pair.clear_run()
		return
	if pair.run_tick != FoeGait.NEVER:
		var arrived: bool = mover.pos.distance_to(pair.flank) <= ARRIVAL_M
		var crossed: bool = (mover.pos.x - pit.rivet_pos.x) * (holder.pos.x - pit.rivet_pos.x) < 0
		if (arrived or (pit.tick >= pair.swap_tick and crossed)) and _can_cover(mover, pit, map):
			pair.change_holder(mover.id)
			mover = holder
			holder = _holder_for(first, second, pair)
	if not _can_cover(holder, pit, map):
		pair.clear_run()
		return
	if pair.run_tick == FoeGait.NEVER:
		pair.flank = _flank(holder, pit, pair.pair_index)
	if not holder.token and mover.token:
		holder.token = true
		holder.token_ticks = 0
		mover.token = false


static func _holder_for(first: EnemyAgent, second: EnemyAgent, pair: FoeSigPairGait) -> EnemyAgent:
	return first if pair.suppressor_id == first.id else second


static func _running(holder: EnemyAgent, pair: FoeSigPairGait, tick: int) -> bool:
	if pair.run_tick == FoeGait.NEVER:
		var gun: FoeSigPairGait = holder.gait as FoeSigPairGait
		# A lower-ID holder already stepped. A higher-ID holder steps just after the mover.
		var released: bool = holder.shot_tick == tick
		if holder.id > gun.partner_id:
			released = holder.token and gun.round_due
		if released:
			pair.run_tick = tick
			pair.swap_tick = tick + holder.arch.sig.swap_ticks
	return pair.run_tick != FoeGait.NEVER


static func _flank(holder: EnemyAgent, pit: EnemyPit, index: int) -> Vector2:
	var at: Vector2 = pit.rivet_pos
	var behind: Vector2 = at - holder.pos
	var along: float = signf(behind.x)
	if along == 0.0:
		along = 1.0 if index % 2 == 0 else -1.0
	var across: float = signf(behind.y)
	if across == 0.0:
		across = 1.0 if index % 2 == 0 else -1.0
	var bounds: Rect2 = pit.bounds.grow(-holder.radius())
	var offset: Vector2 = Vector2(along * holder.arch.preferred_m, across * holder.arch.danger_m)
	var goal: Vector2 = (at + offset).clamp(bounds.position, bounds.end)
	if (goal.x - at.x) * along <= 0.0 or behind.dot(goal - at) < 0.0:
		return Vector2.INF
	return goal


static func _can_cover(e: EnemyAgent, pit: EnemyPit, map: GuardRouteMap) -> bool:
	var distance: float = e.pos.distance_to(pit.rivet_pos)
	if distance < e.arch.danger_m or distance > e.arch.attack_m:
		return false
	return map.sight_line(e.pos, pit.rivet_pos) if map != null else e.sees
