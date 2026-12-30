class_name RouteOrders
extends RefCounted
## n43 run: the two things a goal asks of a squad member that no brain does by itself. A caller
## comes no nearer than his distance and faces the fight from there; once Rivet is on him he fights
## like any other. When the goal is met the living break: they drop the fight, run for the end of
## the street away from Rivet and are gone once they are out of the picture. They can still be
## caught on the way.

const FIGHT_M: float = 7.5
## Once he has stopped, Rivet may go this much farther before he follows.
const STAY_M: float = 3.5
## Past this from Rivet a runner is let go (n45: the picture is 22.2 m a side, see `out_m`).
const OUT_M: float = 21.5
## A runner that is boxed in for this long is let go where he stands.
const GIVE_UP_TICKS: int = 7 * SimClock.TICK_RATE
## --road-ahead-n45: long enough to run past Rivet from the other end of the picture and out.
const PATIENT_TICKS: int = 14 * SimClock.TICK_RATE
## Running for his life, everyone is at least this fast (Rivet still catches him).
const RUN_MPS: float = 5.4
const RUN_ACCEL: float = 18.0
const HURRY_K: float = 1.55
const EDGE_M: float = 1.2

## How much a bot is drawn to a caller or a gun, and to a man who is running off.
const WANTED_PULL: float = 4.0
const RUNNER_PULL: float = 0.0

## Ids of those the goal is about.
var wanted: Array[int] = []
## Groups a caller has brought, and where he stood at the last one (the sound of it).
var calls: int = 0
var call_at: Vector2 = Vector2.ZERO
## caller's or guard's id -> how far from Rivet he stops. A distance, no spot: the fight moves on,
## and a spot chosen on the way in had him walk through it.
var posts: Dictionary[int, float] = {}
## runner id -> the tick he broke.
var runners: Dictionary[int, int] = {}
## runner id -> the point he runs for, chosen once: away from Rivet if that road is long enough.
var exits: Dictionary[int, Vector2] = {}
## OUT_M, or with --road-ahead-n45 where the picture has let him go (RouteWaves).
var out_m: float = OUT_M
var patient: bool = false
var _stopped: Dictionary[int, bool] = {}


static func of(arena: CombatArena) -> RouteOrders:
	var squad: GauntletStreet.StreetSquad = arena.squad_ai as GauntletStreet.StreetSquad
	return squad.orders if squad != null else null


static func leaving(arena: CombatArena, foe: Fighter) -> bool:
	var orders: RouteOrders = of(arena)
	return orders != null and orders.runners.has(foe.id)


static func pull(arena: CombatArena, foe: Fighter) -> float:
	var orders: RouteOrders = of(arena)
	if orders == null:
		return 1.0
	if orders.runners.has(foe.id):
		return RUNNER_PULL
	return WANTED_PULL if orders.wanted.has(foe.id) else 1.0


## Rooted guns, a real boss and the dead do not run.
static func can_run(squad: ArenaSquad, foe: Fighter) -> bool:
	return foe.alive() and squad.owns(foe) and squad.mind_for(foe).agent.arch.speed_mps > 0.0


func break_off(foe: Fighter, tick: int, rivet_x: float, road: Rect2) -> void:
	@warning_ignore("return_value_discarded")
	posts.erase(foe.id)
	if not runners.has(foe.id):
		runners[foe.id] = tick
		var east: bool = foe.pos.x >= rivet_x
		var ahead: float = road.end.x - rivet_x
		var behind: float = rivet_x - road.position.x
		if (ahead if east else behind) < out_m + EDGE_M * 2.0:
			east = ahead > behind  # his end of the street is still in the picture: he runs past
		var end_x: float = road.end.x - EDGE_M if east else road.position.x + EDGE_M
		exits[foe.id] = Vector2(end_x, foe.pos.y)


## A spot in a parked car is no way out: then he runs for the middle of the street.
func open_exit(foe: Fighter, map: GuardRouteMap) -> void:
	if patient and map.route(foe.pos, exits[foe.id], true).is_empty():
		exits[foe.id].y = 0.0


func clear() -> void:
	wanted.clear()
	posts.clear()
	_stopped.clear()
	runners.clear()
	exits.clear()


func call_out(at: Vector2) -> void:
	calls += 1
	call_at = at


## True when the order drove `h` this tick (his own brain stays out).
func step(h: Fighter, arena: CombatArena, squad: ArenaSquad, map: GuardRouteMap) -> bool:
	if posts.is_empty() and runners.is_empty():
		return false
	var mind: SquadMind = squad.minds[h.id]
	if arena.tick < mind.stun_until:
		return false
	if runners.has(h.id):
		_quiet(mind, h)
		_run(mind, h, squad, map, exits[h.id])
		return true
	if not posts.has(h.id) or h.pos.distance_to(arena.rivet.pos) < FIGHT_M:
		return false
	_quiet(mind, h)
	_stand(mind, h, squad, map)
	return true


## Runners out of the picture; their fighters leave the street with them.
func gone(arena: CombatArena) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for i: int in range(arena.hostiles.size() - 1, -1, -1):
		var h: Fighter = arena.hostiles[i]
		if not runners.has(h.id) or not h.alive():
			continue
		var far: bool = absf(h.pos.x - arena.rivet.pos.x) > out_m
		if far or arena.tick - runners[h.id] > (PATIENT_TICKS if patient else GIVE_UP_TICKS):
			arena.hostiles.remove_at(i)
			@warning_ignore_start("return_value_discarded")
			arena.squad_ai._wave.erase(h)  # no casualty: the squad forgets him
			runners.erase(h.id)
			@warning_ignore_restore("return_value_discarded")
			out.append(h)
			if not far:
				Log.info("gauntlet", "runner %s let go at %s" % [h.archetype, h.pos])
	return out


static func _quiet(mind: SquadMind, h: Fighter) -> void:
	mind.agent.pos = h.pos
	mind.agent.token = false
	mind.paused_rounds = 0
	h.burst_left = 0
	h.swing_left = 0
	h.cooldown = maxi(h.cooldown, SimClock.TICK_RATE)


static func _run(
	mind: SquadMind, h: Fighter, squad: ArenaSquad, map: GuardRouteMap, exit: Vector2
) -> void:
	var pit: EnemyPit = squad.pit
	mind.motion = EnemyAgent.State.PANIC
	mind.agent.state = EnemyAgent.State.PANIC
	var want: Vector2 = mind.walk_to(exit, map)
	if mind.route_pending:  # no search left this tick: his old route may lead back to the fight
		want = h.pos.direction_to(exit) * mind.agent.arch.speed_mps
	want = want.normalized() * maxf(want.length() * HURRY_K, RUN_MPS)
	var e: EnemyAgent = mind.agent
	want += EnemyMotor.separation(e, pit.agents, pit, SquadMind.SPACING_GAP_M, true)
	# The motor would hold a slow kind to his marching pace; nobody marches out of a rout.
	EnemyMotor.dash(e, e.vel.move_toward(want, RUN_ACCEL * SimClock.TICK_DT), pit)
	EnemyMotor.turn_toward(e, e.vel)
	h.pos = e.pos
	h.facing = e.facing


## True once he is near enough to call from: he stops, and follows only when left behind.
func stops(id: int, off: float) -> bool:
	_stopped[id] = off <= posts[id] + (STAY_M if _stopped.get(id, false) else 0.0)
	return _stopped[id]


func _stand(mind: SquadMind, h: Fighter, squad: ArenaSquad, map: GuardRouteMap) -> void:
	if not stops(h.id, h.pos.distance_to(squad.pit.rivet_pos)):
		_walk(mind, h, squad, mind.walk_to(squad.pit.rivet_pos, map))
		return
	var e: EnemyAgent = mind.agent
	e.vel = Vector2.ZERO
	EnemyMotor.turn_toward(e, squad.pit.rivet_pos - e.pos)
	h.facing = e.facing


static func _walk(mind: SquadMind, h: Fighter, squad: ArenaSquad, want: Vector2) -> void:
	var e: EnemyAgent = mind.agent
	want += EnemyMotor.separation(e, squad.pit.agents, squad.pit, SquadMind.SPACING_GAP_M, true)
	squad.gaits.steer(mind, want, squad.pit)
	h.pos = e.pos
	h.facing = e.facing
