class_name BossRespawn
extends RefCounted
## n38 core: under `--boss-brain` a destroyed Rivet comes back DIST_M from the boss, not at the
## arena's hub ~98 m away (the walk back and the empty plaza after every death, n37 King call 7).
## The arena respawns him at the hub as always (ArenaStage._respawn); on that same tick BossBrain
## moves him to the first open spot on the fight's floor, facing the boss. The spot is searched
## from the floor's middle outwards (the side with room), then round the boss: clear of every
## wall with the boss in sight first, then clear of walls only, then the nearest floor point.
## The gauntlet's embedded fight keeps its own respawn. Sim state (the brain flag only).

## How far from the boss he comes back (the owner's 20-25 m), and the band the search may use.
const DIST_M: float = 22.0
const DISTS: Array[float] = [22.0, 20.0, 25.0]
## Kept off the floor's edge.
const EDGE_M: float = 1.5
## Angles tried round the preferred side: 0, +-22.5, +-45 ... +-180 degrees.
const STEP_DEG: float = 22.5

var moved: int = 0
## n39 unify round 4: a death gives the boss back his phase's hp (the stack only).
var back: BossPhaseBack = BossPhaseBack.new()
var _deaths: int = 0


## BossBrain.tick: a death since the last tick puts Rivet back near the boss.
func step(stage: ArenaStage, hook: BossHook) -> void:
	if stage.deaths == _deaths:
		return
	_deaths = stage.deaths
	if hook.fight.brain.mind != null:
		hook.fight.brain.mind.died()
	@warning_ignore("return_value_discarded")
	back.apply(hook.fight)
	if hook.embedded or not stage.arena.rivet.alive():
		return
	var r: Fighter = stage.arena.rivet
	var b: Vector2 = hook.fight.body.pos
	var prefer: Vector2 = hook.bounds.get_center() - b
	if prefer.length() < 1.0:
		prefer = r.pos - b  # the boss on the floor's middle: the hub's side
	r.pos = spot(b, prefer, hook.bounds, clear_fn(stage.walls, stage.cells, r.radius_m, b))
	r.facing = (b - r.pos).normalized() if r.pos.distance_to(b) > 0.01 else r.facing
	moved += 1
	Log.info("bosses", "Rivet back %.1f m from the boss at %s" % [r.pos.distance_to(b), r.pos])


## The respawn point: DIST_M (then the other DISTS) from `boss`, nearest in angle to `prefer`,
## inside `floor` less EDGE_M, where `clear` holds (a Callable(p, need_sight) -> bool).
static func spot(boss: Vector2, prefer: Vector2, floor_r: Rect2, clear: Callable) -> Vector2:
	var inner: Rect2 = floor_r.grow(-EDGE_M)
	var dir: Vector2 = prefer.normalized() if prefer.length() > 0.001 else Vector2.LEFT
	for need_sight: bool in [true, false]:
		for d: float in DISTS:
			for a: float in angles():
				var p: Vector2 = boss + dir.rotated(deg_to_rad(a)) * d
				if inner.has_point(p) and clear.call(p, need_sight):
					return p
	var best: Vector2 = (boss + dir * DIST_M).clamp(inner.position, inner.end)
	var most: float = -1.0
	for a: float in angles():  # a floor too small for 20 m: as far as it reaches, up to DIST_M
		var u: Vector2 = dir.rotated(deg_to_rad(a))
		var p: Vector2 = boss + u * minf(DIST_M, reach(boss, u, inner))
		if p.distance_to(boss) > most + 0.01 and clear.call(p, false):
			best = p
			most = p.distance_to(boss)
	return best


## How far a ray from `from` along the unit `u` runs inside `r` (0 when it starts outside).
static func reach(from: Vector2, u: Vector2, r: Rect2) -> float:
	if not r.has_point(from):
		return 0.0
	var t: float = INF
	if u.x > 0.0001:
		t = minf(t, (r.end.x - from.x) / u.x)
	elif u.x < -0.0001:
		t = minf(t, (r.position.x - from.x) / u.x)
	if u.y > 0.0001:
		t = minf(t, (r.end.y - from.y) / u.y)
	elif u.y < -0.0001:
		t = minf(t, (r.position.y - from.y) / u.y)
	return t if t < INF else 0.0


## 0, +STEP, -STEP, +2 STEP ... up to 180.
static func angles() -> Array[float]:
	var out: Array[float] = [0.0]
	var n: int = roundi(180.0 / STEP_DEG)
	for i: int in range(1, n + 1):
		out.append(STEP_DEG * i)
		if i < n:
			out.append(-STEP_DEG * i)
	return out


## Open ground on this stage: no wall (or city cell) overlaps a body of radius `r` there, and with
## `need_sight` the boss is in sight.
static func clear_fn(walls: ArenaWalls, cells: StageCells, r: float, boss: Vector2) -> Callable:
	return func(p: Vector2, need_sight: bool) -> bool:
		if walls != null and not walls.push_out(p, r).is_equal_approx(p):
			return false
		if cells != null and not cells.clear(p, r):
			return false
		return not need_sight or walls == null or not walls.blocks(p, boss)
