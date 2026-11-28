class_name FoeSigPairGait
extends FoeGait
## The lower ID owns the current leg. Both members observe their own rifle for a handoff.

var partner_id: int
var pair_index: int
var decided_tick: int = NEVER
var swap_tick: int = NEVER
var run_tick: int = NEVER
var suppressor_id: int = -1
var flank: Vector2 = Vector2.INF
var role_tick: int = NEVER
var round_due: bool = false
## The higher ID keeps the lower ID's leg available even if that partner drops out.
var lead: FoeSigPairGait
var _runner: WeakRef
var _gap: int = 0
var _armed: bool = false
var _shared_gap: int = -1
var _mind_ref: WeakRef


func _init(previous: FoeGait, other_id: int, index: int) -> void:
	partner_id = other_id
	pair_index = index
	mode = previous.mode
	mode_since_tick = previous.mode_since_tick
	settle_until_tick = previous.settle_until_tick
	panic = previous.panic


static func link(a: EnemyAgent, b: EnemyAgent, index: int) -> void:
	var first: EnemyAgent = a if a.id < b.id else b
	var second: EnemyAgent = b if a.id < b.id else a
	var primary := FoeSigPairGait.new(first.gait, second.id, index)
	var partner := FoeSigPairGait.new(second.gait, first.id, index)
	partner.lead = primary
	first.gait = primary
	second.gait = partner


## ArenaSquad.assign supplies live agents in ID order. Match unpaired members only.
static func partner_for(e: EnemyAgent, pit: EnemyPit) -> EnemyAgent:
	var buddy: EnemyAgent = _linked(e, pit)
	if buddy != null:
		return buddy
	var rank: int = 0
	for member: EnemyAgent in pit.agents:
		if member.arch.id != e.arch.id or not member.alive():
			continue
		if member != e and _linked(member, pit) == null:
			# A nearby spare can cover a survivor. A distant orphan keeps its ordinary plan.
			var orphan: bool = e.gait is FoeSigPairGait or member.gait is FoeSigPairGait
			if not orphan or e.pos.distance_to(member.pos) <= e.arch.preferred_m:
				var index: int = rank / 2
				FoeSigPairGait.link(e, member, index)
				return member
		rank += 1
	return null


static func _linked(e: EnemyAgent, pit: EnemyPit) -> EnemyAgent:
	var gait: FoeSigPairGait = e.gait as FoeSigPairGait
	if gait != null:
		for member: EnemyAgent in pit.agents:
			if member.id == gait.partner_id and member.alive():
				var other: FoeSigPairGait = member.gait as FoeSigPairGait
				if other != null and other.partner_id == e.id:
					return member
		gait.clear_run()
	return null


func take_role(tick: int, holds: bool) -> void:
	role_tick = tick
	var role: Mode = Mode.FIGHT if holds else Mode.TRAVEL
	if mode != role:
		mode_since_tick = tick
	mode = role
	settle_until_tick = tick


func update(tick: int, want: Mode, now: bool, min_ticks: int, settle_ticks: int) -> void:
	if role_tick != tick:
		clear_run()
		super.update(tick, want, now, min_ticks, settle_ticks)


func speed_cap(arch: EnemyRoster.Archetype) -> float:
	var mind: SquadMind = _mind_ref.get_ref() if _mind_ref != null else null
	if mode == Mode.TRAVEL and not panic and mind != null:
		return arch.speed_mps * mind.agent.run_k
	return super.speed_cap(arch)


func watch(mind: SquadMind) -> void:
	if _mind_ref == null:
		_mind_ref = weakref(mind)


func unavailable(tick: int) -> bool:
	var mind: SquadMind = _mind_ref.get_ref() if _mind_ref != null else null
	return mind != null and (tick < mind.stun_until or mind.motion == EnemyAgent.State.PANIC)


## WINDUP is the tick the production trigger loads a burst. FIRE without a release spends
## one inter-round gap tick. Neither the trigger nor its cooldown advances while paused.
func observe_trigger(e: EnemyAgent, pit: EnemyPit) -> void:
	if e.shot_tick == pit.tick - 1:
		if not pit.roster.own_weapons and _shared_gap < 0:
			_shared_gap = CombatTuning.shipped().weapon(e.arch.production_weapon).burst_gap_ticks
		_gap = e.arch.weapon.burst_gap_ticks if pit.roster.own_weapons else _shared_gap
		_armed = false
	elif e.state == EnemyAgent.State.WINDUP:
		_armed = true
	elif e.state == EnemyAgent.State.FIRE:
		_gap = maxi(0, _gap - 1)
		_armed = true
	else:
		var mind: SquadMind = _mind_ref.get_ref() if _mind_ref != null else null
		_armed = mind != null and mind.paused_rounds > 0
	round_due = _armed and _gap == 0


func start_run(e: EnemyAgent, tick: int) -> void:
	_runner = weakref(e)
	e.run_k = e.arch.sig.run_k
	run_tick = tick
	swap_tick = tick + e.arch.sig.swap_ticks


func clear_run() -> void:
	if lead != null:
		lead.clear_run()
		return
	if _runner != null:
		var e: EnemyAgent = _runner.get_ref()
		if e != null:
			e.run_k = 1.0
		_runner = null
	run_tick = NEVER
	flank = Vector2.INF


func change_holder(id: int) -> void:
	suppressor_id = id
	clear_run()
