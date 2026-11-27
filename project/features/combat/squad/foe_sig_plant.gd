class_name FoeSigPlant
extends FoeSig
## The gunner tracks with its barrel through the tell and burst, then crosses its firing line.

var _planted: bool = false
var _can_arm: bool = false
var _side: float = 1.0
var _side_dir: Vector2 = Vector2.ZERO
var _side_left: float = 0.0


## In a clear firing lane the gunner waits for a token and settles its gait on the spot.
func engages(mind: SquadMind, h: Fighter, squad: ArenaSquad) -> bool:
	var e: EnemyAgent = mind.agent
	var pit: EnemyPit = squad.pit
	var in_lane: bool = (
		e.has_shot_at(pit.rivet_pos) and e.pos.distance_to(pit.rivet_pos) >= e.arch.danger_m
	)
	h.cooldown = maxi(0, h.cooldown - 1)
	if in_lane and squad.gaits.uses(e):
		e.gait.update(
			pit.tick,
			FoeGait.Mode.FIGHT,
			false,
			pit.roster.gait_min_ticks,
			pit.roster.gait_settle_ticks
		)
	_can_arm = in_lane and e.token and squad.gaits.may_fire(mind, pit.tick)
	if not _can_arm:
		_planted = false
		h.tell_left = 0
		h.burst_left = 0
	if not in_lane:
		_side_left = 0.0
	return in_lane


## The normal ranged trigger must also stay closed on ticks when the squad does the walking.
func may_fire(_mind: SquadMind, _tick: int) -> bool:
	return false


func turn_cap(mind: SquadMind) -> float:
	return mind.agent.arch.sig.planted_turn_rad_per_tick if _planted else -1.0


func step(mind: SquadMind, h: Fighter, pit: EnemyPit, map: GuardRouteMap) -> Shot:
	var e: EnemyAgent = mind.agent
	var row: FoeSigRow = e.arch.sig
	if not _can_arm or (not _planted and (_side_left > 0.0 or h.cooldown > 0)):
		_recover(e, h, pit, map)
		return null
	if not _planted or h.burst_left == 0:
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
	if distance > 0.0 and not map.clear_line(e.pos, e.pos + _side_dir * distance):
		_side_left = 0.0
		distance = 0.0
	EnemyMotor.dash(e, _side_dir * distance * SimClock.TICK_RATE, pit)
	_side_left = maxf(0.0, _side_left - distance)
	EnemyMotor.turn_toward(e, pit.rivet_pos - e.pos)
	h.pos = e.pos
	h.facing = e.facing
