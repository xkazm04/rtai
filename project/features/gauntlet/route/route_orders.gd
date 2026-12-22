class_name RouteOrders
extends RefCounted
## n43 run: the two things a goal asks of a squad member that no brain does by itself. A caller
## keeps to his post at the back of the block and faces the fight; once Rivet is on him he fights
## like any other. When the goal is met the living break: they drop the fight, run for the end of
## the street away from Rivet and are gone once they are out of the picture. They can still be
## caught on the way.

const FIGHT_M: float = 7.5
const POST_M: float = 0.6
## Past this from Rivet a runner has left the picture (the view is 20 m a side).
const OUT_M: float = 23.0
## A runner that is boxed in for this long is let go where he stands.
const GIVE_UP_TICKS: int = 12 * SimClock.TICK_RATE
const HURRY_K: float = 1.55
const EDGE_M: float = 1.2

## caller id -> his post.
var posts: Dictionary[int, Vector2] = {}
## runner id -> the tick he broke.
var runners: Dictionary[int, int] = {}


static func of(arena: CombatArena) -> RouteOrders:
	var squad: GauntletStreet.StreetSquad = arena.squad_ai as GauntletStreet.StreetSquad
	return squad.orders if squad != null else null


static func leaving(arena: CombatArena, foe: Fighter) -> bool:
	var orders: RouteOrders = of(arena)
	return orders != null and orders.runners.has(foe.id)


## Rooted guns, a real boss and the dead do not run.
static func can_run(squad: ArenaSquad, foe: Fighter) -> bool:
	return foe.alive() and squad.owns(foe) and squad.mind_for(foe).agent.arch.speed_mps > 0.0


func break_off(foe: Fighter, tick: int) -> void:
	@warning_ignore("return_value_discarded")
	posts.erase(foe.id)
	if not runners.has(foe.id):
		runners[foe.id] = tick


func clear() -> void:
	posts.clear()
	runners.clear()


## True when the order drove `h` this tick (his own brain stays out).
func step(h: Fighter, arena: CombatArena, squad: ArenaSquad, map: GuardRouteMap) -> bool:
	if posts.is_empty() and runners.is_empty():
		return false
	var mind: SquadMind = squad.minds[h.id]
	if arena.tick < mind.stun_until:
		return false
	if runners.has(h.id):
		_quiet(mind, h)
		_run(mind, h, squad, map)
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
		var far: bool = absf(h.pos.x - arena.rivet.pos.x) > OUT_M
		if far or arena.tick - runners[h.id] > GIVE_UP_TICKS:
			arena.hostiles.remove_at(i)
			@warning_ignore_start("return_value_discarded")
			arena.squad_ai._wave.erase(h)  # no casualty: the squad forgets him
			runners.erase(h.id)
			@warning_ignore_restore("return_value_discarded")
			out.append(h)
			if not far:
				Log.info("gauntlet", "runner %s stuck at %s" % [h.archetype, h.pos])
	return out


static func _quiet(mind: SquadMind, h: Fighter) -> void:
	mind.agent.pos = h.pos
	mind.agent.token = false
	mind.paused_rounds = 0
	h.burst_left = 0
	h.swing_left = 0
	h.cooldown = maxi(h.cooldown, SimClock.TICK_RATE)


static func _run(mind: SquadMind, h: Fighter, squad: ArenaSquad, map: GuardRouteMap) -> void:
	var pit: EnemyPit = squad.pit
	var region: Rect2 = map.region()
	var east: bool = h.pos.x >= pit.rivet_pos.x
	var end_x: float = region.end.x - EDGE_M if east else region.position.x + EDGE_M
	mind.motion = EnemyAgent.State.PANIC
	mind.agent.state = EnemyAgent.State.PANIC
	var want: Vector2 = mind.walk_to(Vector2(end_x, h.pos.y), map) * HURRY_K
	_walk(mind, h, squad, want)


static func _stand(mind: SquadMind, h: Fighter, squad: ArenaSquad, map: GuardRouteMap) -> void:
	var post: Vector2 = (squad as GauntletStreet.StreetSquad).orders.posts[h.id]
	if h.pos.distance_to(post) > POST_M:
		_walk(mind, h, squad, mind.walk_to(post, map))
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
