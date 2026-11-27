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
	if holds:
		if _pit_ref == null:
			_pit_ref = weakref(pit)
		_held_tick = pit.tick
		e.vel = Vector2.ZERO
		e.goal = e.pos
		return Vector2.ZERO
	e.goal = pair.flank
	if map != null and not map.clear_line(e.pos, e.goal):
		return mind.walk_to(e.goal, map).normalized() * e.arch.speed_mps
	return e.pos.direction_to(e.goal) * e.arch.speed_mps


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
	var period: int = first.arch.sig.swap_ticks
	var slot: int = pit.tick / period
	if pair.swap_tick == FoeGait.NEVER:
		pair.suppressor_id = first.id if (slot + pair.pair_index) % 2 == 0 else second.id
		pair.swap_tick = (slot + 1) * period
	if pit.tick >= pair.swap_tick:
		pair.suppressor_id = second.id if pair.suppressor_id == first.id else first.id
		pair.swap_tick = pit.tick + period
	var holder: EnemyAgent = first if pair.suppressor_id == first.id else second
	var mover: EnemyAgent = second if holder == first else first
	pair.flank = Vector2.INF
	for member: EnemyAgent in [holder, mover]:
		if member.pos.distance_to(pit.rivet_pos) < member.arch.danger_m:
			return
	if not _sees(holder, pit, map):
		return
	var goal: Vector2 = _flank(holder, pit, pair.pair_index)
	if mover.pos.distance_to(goal) <= ARRIVAL_M:
		pair.suppressor_id = mover.id
		pair.swap_tick = pit.tick + period
		if not _sees(mover, pit, map):
			return
		var previous_holder: EnemyAgent = holder
		holder = mover
		mover = previous_holder
		goal = _flank(holder, pit, pair.pair_index)
	pair.flank = goal
	if not holder.token and mover.token:
		holder.token = true
		holder.token_ticks = 0
		mover.token = false


static func _flank(holder: EnemyAgent, pit: EnemyPit, index: int) -> Vector2:
	var ray: Vector2 = pit.rivet_pos.direction_to(holder.pos).orthogonal()
	var offset: Vector2 = ray * holder.arch.preferred_m
	var goal: Vector2 = pit.rivet_pos + (offset if index % 2 == 0 else -offset)
	if not pit.bounds.has_point(goal):
		goal = pit.rivet_pos * 2.0 - goal
	return goal.clamp(pit.bounds.position, pit.bounds.end)


static func _sees(e: EnemyAgent, pit: EnemyPit, map: GuardRouteMap) -> bool:
	return map.sight_line(e.pos, pit.rivet_pos) if map != null else e.sees
