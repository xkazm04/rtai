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


func take_role(tick: int, holds: bool) -> void:
	role_tick = tick
	var role: Mode = Mode.FIGHT if holds else Mode.TRAVEL
	if mode != role:
		mode_since_tick = tick
	mode = role
	settle_until_tick = tick


func update(tick: int, want: Mode, now: bool, min_ticks: int, settle_ticks: int) -> void:
	if role_tick != tick:
		super.update(tick, want, now, min_ticks, settle_ticks)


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


func clear_run() -> void:
	run_tick = NEVER
	flank = Vector2.INF


func change_holder(id: int) -> void:
	suppressor_id = id
	clear_run()
