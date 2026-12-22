class_name FoeSigPlant
extends FoeSig
## The gunner tracks with its barrel through the tell and burst, then crosses its firing line.

var _planted: bool = false
var _can_arm: bool = false
var _side: float = 1.0
var _side_dir: Vector2 = Vector2.ZERO
var _side_left: float = 0.0
var _hold_until: int = -1


## In a clear firing lane the gunner waits for a token and settles its gait on the spot.
func engages(mind: SquadMind, h: Fighter, squad: ArenaSquad) -> bool:
	var e: EnemyAgent = mind.agent
	var pit: EnemyPit = squad.pit
	h.cooldown = maxi(0, h.cooldown - 1)
	var distance: float = e.pos.distance_to(pit.rivet_pos)
	var can_reach: bool = distance <= e.arch.attack_m
	var recovering: bool = e.shot_tick >= 0 and (h.cooldown > 0 or _side_left > 0.0)
	var in_lane: bool = e.sees and distance >= e.arch.danger_m and (can_reach or recovering)
	if e.sees:
		e.last_seen = pit.rivet_pos
		_hold_until = pit.tick + e.arch.sig.plant_ticks if in_lane else -1
	if in_lane and squad.gaits.uses(e):
		e.gait.update(
			pit.tick,
			FoeGait.Mode.FIGHT,
			false,
			pit.roster.gait_min_ticks,
			pit.roster.gait_settle_ticks
		)
	_can_arm = in_lane and can_reach and e.token and squad.gaits.may_fire(mind, pit.tick)
	if _can_arm and not SquadTactics.lane_open(e, pit):  # n39: a mate on the line: step off it
		_can_arm = false
		if _side_left <= 0.0:
			_side_dir = SquadLanes.sidestep(e, pit).normalized()
			_side_left = e.arch.sig.side_step_m
	if not _can_arm:
		if _planted and h.tell_left > 0:
			ConductorShells.broken_off(e, pit)  # n44
		_planted = false
		h.tell_left = 0
		h.burst_left = 0
	if not in_lane:
		_side_left = 0.0
	return in_lane or (not e.sees and pit.tick <= _hold_until)


## The normal ranged trigger must also stay closed on ticks when the squad does the walking.
func may_fire(_mind: SquadMind, _tick: int) -> bool:
	return false


func turn_cap(mind: SquadMind) -> float:
	return mind.agent.arch.sig.planted_turn_rad_per_tick if _planted else -1.0


func step(mind: SquadMind, h: Fighter, squad: ArenaSquad, map: GuardRouteMap) -> Shot:
	var pit: EnemyPit = squad.pit
	var e: EnemyAgent = mind.agent
	var row: FoeSigRow = e.arch.sig
	if not _can_arm or (not _planted and (_side_left > 0.0 or h.cooldown > 0)):
		if _side_left == row.side_step_m and pit.tactics != null and pit.tactics.reconsider:
			_side_dir = SquadShoulder.step_side(e, squad, map, _side_dir)
		_recover(e, h, pit, map)
		return null
	if not _planted or h.burst_left == 0:
		if not ConductorShells.starts(e, pit):  # n44 --turns-n44: not his turn
			_recover(e, h, pit, map)
			return null
		_planted = true
		h.tell_left = row.plant_ticks
		h.burst_left = row.burst_rounds
		h.burst_gap = 0
		_side = -_side
	elif h.tell_left > 0:
		h.tell_left -= 1
	e.vel = Vector2.ZERO
	var to: Vector2 = pit.rivet_pos - e.pos
	var flight: float = to.length() / e.arch.weapon.speed_mps
	EnemyMotor.turn_toward(
		e, EnemyBrain.led_offset(to, pit.rivet_vel, flight, pit.roster.aim_lead), turn_cap(mind)
	)
	h.facing = e.facing
	e.aim = e.facing
	e.timer = h.tell_left
	if h.tell_left > 0:
		e.state = EnemyAgent.State.WINDUP
		return null
	e.state = EnemyAgent.State.FIRE
	if h.burst_gap > 0:
		h.burst_gap -= 1
		return null
	return _release(e, h, pit)


func _release(e: EnemyAgent, h: Fighter, pit: EnemyPit) -> Shot:
	var row: FoeSigRow = e.arch.sig
	var w: EnemyWeapon = e.arch.weapon
	var shot: Shot = FoeAttacks.round_from(h, w)
	shot.size = w.round
	shot.damage = pit.roster.own_damage[w.id] * row.burst_damage_scale / row.burst_rounds
	e.shot_tick = pit.tick
	h.burst_gap = row.burst_gap_ticks - 1
	h.burst_left -= 1
	if h.burst_left == 0:
		_planted = false
		h.cooldown = w.cooldown_ticks
		_side_dir = e.pos.direction_to(pit.rivet_pos).orthogonal() * _side * e.strafe_sign
		_side_left = row.side_step_m
	return shot


func _recover(e: EnemyAgent, h: Fighter, pit: EnemyPit, map: GuardRouteMap) -> void:
	e.state = EnemyAgent.State.RECOVER
	var distance: float = minf(_side_left, e.arch.sig.side_step_mps * SimClock.TICK_DT)
	var next: Vector2 = e.pos + _side_dir * distance
	if (
		distance > 0.0
		and (not map.clear_line(e.pos, next) or not map.sight_line(next, pit.rivet_pos))
	):
		_side_left = 0.0
		distance = 0.0
	EnemyMotor.dash(e, _side_dir * distance * SimClock.TICK_RATE, pit)
	_side_left = maxf(0.0, _side_left - distance)
	EnemyMotor.turn_toward(e, e.last_seen - e.pos)
	h.pos = e.pos
	h.facing = e.facing
