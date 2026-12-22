class_name SquadTurtle
extends RefCounted
## n40 squad: the turtle answered by the wave's feet. Round a Rivet who has stood STAND_TICKS behind
## his raised guard, up to RUNNERS gunmen at a time (the ones that strafe or take cover, no move of
## their own) that stand in front of the guard inside NEAR_M leave their barricade or slot and run
## round him to his back: BACK_RAD off straight behind, on their own side, RING_M out, by the arc
## (never through him). The man nearest the guard's edge goes first. A runner that arrives, a
## Rivet who moves or lowers the guard, or RUN_TICKS end the run; his own brain takes over there.
## The guard holds an arc (GuardTuning.arc_deg): a round from his back is not deflected.

const STAND_TICKS: int = 48
const NEAR_M: float = 16.0
const RING_M: float = 9.0
const BACK_RAD: float = 0.6
const RUNNERS: int = 2
const RUN_TICKS: int = 480
const ARRIVED_M: float = 2.5
## Degrees past the guard's half arc that still count as in front of it.
const FRONT_MARGIN_DEG: float = 25.0
## The arc step a runner takes round Rivet (SquadSlots' run step).
const STEP_RAD: float = 0.9
const RUN_K: float = 1.25
const EDGE_M: float = 0.6

## Runner id -> the tick it was sent, and the bearing from Rivet of the back it runs to (fixed
## when sent: the guard turns to the nearest man, so a back read every tick runs away from him).
var runs: Dictionary[int, int] = {}
var back_of: Dictionary[int, float] = {}
var sent: int = 0
var arrived: int = 0
var _still: int = 0
var _facing: Vector2 = Vector2.RIGHT
## n43 --hunters-n43: the bearing a camper's cover leaves open (NAN: not flushing one).
var _open: float = NAN
## n43: the squad called the run, so men with a signature move of their own go too.
var _called: bool = false


func note(arena: CombatArena, pit: EnemyPit, busy: Callable, map: GuardRouteMap = null) -> void:
	_still = _still + 1 if pit.rivet_vel.length() < SquadSpin.STILL_MPS else 0
	var up: bool = arena.guard != null and arena.guard.up()
	var play: SquadPlaybook = pit.tactics.playbook if pit.tactics != null else null
	var called: bool = play != null and play.goes_round() and pit.tactics.memory.blind == 0
	if SquadMemory.of(pit) != null:
		up = up and pit.tactics.memory.blind == 0  # n43: nobody sees the guard: nobody answers it
	_called = called
	_open = play.run_to(pit, map, RING_M) if called and play.aims() else NAN
	if (not called and (_still <= STAND_TICKS or not up)) or (called and _shut(play)):
		runs.clear()
		back_of.clear()
		return
	_facing = arena.rivet.facing if not arena.rivet.facing.is_zero_approx() else _facing
	var best: EnemyAgent = _next(arena, pit, busy)
	var alive: Dictionary[int, bool] = {}
	for e: EnemyAgent in pit.agents:
		alive[e.id] = e.alive()
	for id: int in runs.keys():
		if not alive.get(id, false) or pit.tick - runs[id] > RUN_TICKS:
			_drop(id)
		elif play != null and play.plan == SquadPlaybook.CUT_OFF and not is_nan(_open):
			back_of[id] = _open  # a kiter turns, and the runner with him
	if best != null and runs.size() < RUNNERS and not (called and _enough(pit)):
		_send(best, pit)


## n43: he camps where no side is open: nobody has anywhere to run.
func _shut(play: SquadPlaybook) -> bool:
	return play.aims() and is_nan(_open)


## n43: half the men who can go are on the far side of him, or on their way: the rest hold him.
func _enough(pit: EnemyPit) -> bool:
	var men: int = 0
	var far: int = 0
	var back: Vector2 = -_facing if is_nan(_open) else Vector2.from_angle(_open)
	for e: EnemyAgent in pit.agents:
		if not e.alive() or not _runs_kind(e, pit) or e.pos.distance_to(pit.rivet_pos) > NEAR_M:
			continue
		men += 1
		far += int(runs.has(e.id) or back.dot(e.pos - pit.rivet_pos) > 0.0)
	return far * 2 >= men


func sent_to(mind: SquadMind) -> bool:
	return runs.has(mind.agent.id) and (_called or mind.sig == null)


## The man in front of the guard nearest its edge (or, n43, of a camper: the one with least of the
## way round left to run).
func _next(arena: CombatArena, pit: EnemyPit, busy: Callable) -> EnemyAgent:
	var half: float = PI
	if is_nan(_open) and arena.guard != null:
		half = deg_to_rad(arena.guard.tuning.arc_deg * 0.5 + FRONT_MARGIN_DEG)
	var best: EnemyAgent = null
	var best_a: float = -1.0
	for e: EnemyAgent in pit.agents:
		if not e.alive() or runs.has(e.id) or busy.call(e.id) or not _runs_kind(e, pit):
			continue
		var to: Vector2 = e.pos - pit.rivet_pos
		var a: float = absf(_facing.angle_to(to))
		if not is_nan(_open):
			a = PI - absf(angle_difference(to.angle(), _open))
		if to.length() <= NEAR_M and a <= half and a > best_a:
			best = e
			best_a = a
	return best


func _send(e: EnemyAgent, pit: EnemyPit) -> void:
	runs[e.id] = pit.tick
	var turn: float = signf(_facing.cross(e.pos - pit.rivet_pos))
	turn = turn if turn != 0.0 else (1.0 if e.id % 2 == 0 else -1.0)
	back_of[e.id] = (-_facing).angle() - turn * BACK_RAD if is_nan(_open) else _open
	sent += 1


func _runs_kind(e: EnemyAgent, pit: EnemyPit) -> bool:
	var own_move: bool = e.arch.sig != null and FoeSig.on(pit.roster, e.arch.id)
	if _called:
		own_move = e.arch.weapon.id in SquadSlots.OWN_GROUND or NewFoes.is_kind(e.arch.id)
	return not e.melee() and e.arch.cover_bias > 0.0 and not own_move and e.arch.speed_mps > 0.0


func _drop(id: int) -> void:
	@warning_ignore("return_value_discarded")
	runs.erase(id)
	@warning_ignore("return_value_discarded")
	back_of.erase(id)


## The run of a runner round Rivet to his back (INF: not a runner, or it arrived).
func order(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	if not sent_to(mind):
		return Vector2.INF
	var back: float = back_of[e.id]
	var goal: Vector2 = _inside(pit, pit.rivet_pos + Vector2.from_angle(back) * RING_M)
	if e.pos.distance_to(goal) <= ARRIVED_M:
		_drop(e.id)
		arrived += 1
		return Vector2.INF
	var out: Vector2 = e.pos - pit.rivet_pos
	var err: float = angle_difference(out.angle(), back)
	var a: float = out.angle() + clampf(err, -STEP_RAD, STEP_RAD)
	var r: float = clampf(out.length(), RING_M, RING_M + 2.0)  # the arc cuts in to the ring
	var step: Vector2 = pit.rivet_pos + Vector2.from_angle(a) * r
	var to: Vector2 = goal if absf(err) <= STEP_RAD else _inside(pit, step)
	mind.motion = EnemyAgent.State.FLANK
	e.state = EnemyAgent.State.FLANK
	e.goal = to
	if not map.clear_line(e.pos, to):
		return mind.walk_to(to, map)
	return EnemyMotor.arrive(e, to, e.arch.speed_mps * RUN_K, 0.03)


## `p` pulled into the street (a back 9 m out across a 12 m street is the wall).
static func _inside(pit: EnemyPit, p: Vector2) -> Vector2:
	var room: Rect2 = pit.bounds.grow(-EDGE_M)
	return p.clamp(room.position, room.end) if room.has_area() else p
