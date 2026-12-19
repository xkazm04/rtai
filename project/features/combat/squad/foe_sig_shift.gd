class_name FoeSigShift
extends FoeSig
## A rifle burst buys one change of firing angle, with the gun up through the strafe.

const ARRIVAL_M: float = 0.5
const SHORT_M: float = 2.4

var _last_block: int = -1
var _held: int = 0
var _fighter: Fighter
var _spot: Vector2 = Vector2.INF
var _driving: bool = false
var _gait: ShiftGait = ShiftGait.new()


func _init(fighter: Fighter) -> void:
	_fighter = fighter


func velocity(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	var dist: float = e.pos.distance_to(pit.rivet_pos)
	if not e.sees or dist < e.arch.danger_m:
		if _driving:
			mind.forget_route()
			mind.motion = EnemyAgent.State.ENGAGE
			_driving = false
		_spot = Vector2.INF
		return Vector2.INF
	_driving = true
	mind.strafing = true
	if e.shot_tick == pit.tick - 1 and _fighter.burst_left == 0 and mind.paused_rounds == 0:
		_spot = _next_spot(e, pit, map)
	elif not _spot.is_finite() and pit.tactics != null and e.token:
		if not pit.tactics.may_fire(e, pit):  # n39: no line (a mate, a fresh parry): shift now
			_spot = _next_spot(e, pit, map)
			if mind.decision != null and _spot == e.pos:
				_spot = _make_room(mind, pit, map)
	if _spot.is_finite() and e.pos.distance_to(_spot) > ARRIVAL_M:
		return _shift(mind, pit, map)
	_spot = Vector2.INF
	mind.motion = EnemyAgent.State.ENGAGE
	e.state = mind.motion
	e.goal = e.pos
	if dist > e.arch.attack_m:
		return EnemyBrain.strafe(e, pit.rivet_pos, e.arch.preferred_m)
	return Vector2.ZERO


## A crossing partner usually clears the way. Only after a continuous wait, with
## neither normal destination available, try a short step inside the block.
func _make_room(m: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = m.agent
	if not e.vel.is_zero_approx() or not e.has_shot_at(pit.rivet_pos):
		return e.pos
	if (
		_fighter.cooldown > 0
		or e.cooldown > 0
		or m.paused_rounds > 0
		or pit.tactics.allies.reeling
		or pit.tactics.calling(e.id, pit.tick)
		or pit.tactics.parry.wary(e, pit)
	):
		return e.pos
	var other: EnemyAgent = SquadLanes.blocker(e, pit)
	if other == null or not map.clear_line(e.pos, other.pos):
		return e.pos
	_held = _held + 1 if _last_block == pit.tick - 1 else 1
	_last_block = pit.tick
	if _held < SquadDetour.STUCK:
		return e.pos
	_held = 0
	var side: float = pit.tactics.slots.side(e, pit)
	var tangent: Vector2 = e.pos.direction_to(pit.rivet_pos).orthogonal()
	for sign_side: float in [side, -side]:
		var goal: Vector2 = e.pos + tangent * sign_side * SHORT_M
		if not pit.bounds.has_point(goal) or not map.clear_line(e.pos, goal):
			continue
		if not map.clear_line(goal, pit.rivet_pos) or not _free(m, pit, goal):
			continue
		var nearest: Vector2 = Geometry2D.get_closest_point_to_segment(
			other.pos, goal, pit.rivet_pos
		)
		if other.pos.distance_to(nearest) > other.radius() + SquadLanes.PAD_M:
			m.decision.note(SquadDecision.Why.BLOCKED, pit.tick, goal)
			return goal
	return e.pos


static func _free(m: SquadMind, pit: EnemyPit, goal: Vector2) -> bool:
	if SquadPosts.occupied(m, pit, goal):
		return false
	for o: EnemyAgent in pit.agents:
		if o == m.agent or not o.alive():
			continue
		if o.pos.distance_to(goal) < SquadPosts.GAP_M:
			return false
		if o.state == EnemyAgent.State.FLANK and o.goal.distance_to(goal) < SquadPosts.GAP_M:
			return false
	return true


static func _next_spot(e: EnemyAgent, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var offset: Vector2 = e.pos - pit.rivet_pos
	var ring: float = e.arch.preferred_m
	var arm: Vector2 = offset.normalized() * clampf(offset.length(), ring - 1.0, ring + 1.0)
	var angle: float = deg_to_rad(e.arch.sig.shift_deg) * e.strafe_sign
	if pit.tactics != null:  # n39 --squad-tactics: shift toward its slot
		angle = absf(angle) * pit.tactics.slots.side(e, pit)
	for turn: float in [angle, -angle]:
		var spot: Vector2 = pit.rivet_pos + arm.rotated(turn)
		if pit.bounds.has_point(spot) and map.clear_line(spot, pit.rivet_pos):
			return spot
	return e.pos


func _shift(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	mind.motion = EnemyAgent.State.FLANK
	e.state = mind.motion
	e.goal = _spot
	e.gait = _gait
	_gait.shift_tick = pit.tick
	# The ordinary trigger is gated for this entire step, so spend its recovery here (FoePress
	# spends it in the gated trigger instead).
	if not FoePress.reload_always(pit.roster):
		_fighter.cooldown = maxi(0, _fighter.cooldown - 1)
	var dir: Vector2 = e.pos.direction_to(_spot)
	if not map.clear_line(e.pos, _spot):
		dir = mind.walk_to(_spot, map).normalized()
	return dir * e.arch.sig.shift_mps


func may_fire(_mind: SquadMind, tick: int) -> bool:
	return _gait.shift_tick != tick


class ShiftGait:
	extends FoeGait
	var shift_tick: int = NEVER
	var shifting: bool = false

	func update(tick: int, want: Mode, now: bool, min_ticks: int, settle_ticks: int) -> void:
		shifting = tick == shift_tick
		super.update(tick, Mode.FIGHT if shifting else want, now, min_ticks, settle_ticks)

	func speed_cap(arch: EnemyRoster.Archetype) -> float:
		return arch.sig.shift_mps if shifting else super.speed_cap(arch)
