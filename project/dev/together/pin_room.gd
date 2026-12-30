class_name PinRoom
extends RefCounted
## Has Rivet a way out right now, and by what? Asked in the game's own steps from where he stands:
## on FOOT round every robot and boss, by a DODGE (a roll goes through street enemies, never through
## a boss), by a VAULT over something low, or by NONE. PocketRoom asks only the first, on a coarse
## grid that misses a gap barely wider than he is.

enum Way { FOOT, DODGE, VAULT, NONE }

const NAMES: Array[String] = ["foot", "dodge", "vault", "none"]
const REACH_M: float = 7.0
const COARSE_M: float = 0.25
const FINE_M: float = 0.1
## A step counts when it ends this near its aim (in cells).
const FIT: float = 0.48
const NEXT: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const TURNS: int = 24
## Vaults are tried from spots this far apart.
const APART_M: float = 0.3
const WALK_MPS: float = 6.75
const WALK_TICKS: int = 60

## The spots reached by the last fine search that found no way (how big his cage is).
var cage: Array[Vector2] = []
## Without the boss there would be a way on foot.
var by_boss: bool = false

var _arena: CombatArena


func look(stage: ArenaStage) -> Way:
	_arena = stage.arena
	by_boss = false
	var from: Vector2 = _arena.rivet.pos
	var all: Array[Fighter] = _bodies(false)
	if _leaves(from, all, COARSE_M) or _leaves(from, all, FINE_M) or _walks(stage, all):
		return Way.FOOT
	var bosses: Array[Fighter] = _bodies(true)
	@warning_ignore("return_value_discarded")
	_leaves(from, all, FINE_M)
	var spots: Array[Vector2] = cage.duplicate()
	if bosses.size() < all.size() and _leaves(from, bosses, FINE_M):
		return Way.DODGE
	if _vaults(stage, spots, all):
		return Way.VAULT
	by_boss = _leaves(from, [], FINE_M)
	cage = spots
	return Way.NONE


func cage_m2() -> float:
	return cage.size() * FINE_M * FINE_M


func _bodies(bosses: bool) -> Array[Fighter]:
	return _arena.hostiles.filter(
		func(h: Fighter) -> bool:
			return h.alive() and (h.brain_owned if bosses else PocketRoom._reach(h) > 0.85)
	)


## A vault from one of `spots` that lands free of bodies, with a way on from there.
func _vaults(stage: ArenaStage, spots: Array[Vector2], bodies: Array[Fighter]) -> bool:
	var vault: PlayerVault = stage.pilot.motion.vault
	if not vault.enabled:
		return false
	vault.bind_solids(stage)
	var tried: Array[Vector2] = []
	for p: Vector2 in spots:
		if tried.any(func(q: Vector2) -> bool: return q.distance_to(p) < APART_M):
			continue
		tried.append(p)
		for i: int in TURNS:
			var dir: Vector2 = Vector2.from_angle(TAU * i / TURNS)
			var hit: VaultProbe.Hit = vault.probe.find(
				p, _arena.rivet.radius_m, dir * WALK_MPS, dir
			)
			if hit.reason != &"ok" or VaultProbe.landing_occupied(_arena, hit.landing):
				continue
			if _leaves(hit.landing, bodies, COARSE_M) or _leaves(hit.landing, bodies, FINE_M):
				return true
	return false


## The stick held one way for WALK_TICKS from where he stands, by the game's own step with its
## guard (PlayerVault.guard_move): a gap narrower than he is lets him slide where no grid step fits.
func _walks(stage: ArenaStage, bodies: Array[Fighter]) -> bool:
	var me: Fighter = _arena.rivet
	var stood: Vector2 = me.pos
	var asked: Vector2 = stage.intent.move_by
	var out: bool = false
	for i: int in TURNS:
		var by: Vector2 = Vector2.from_angle(TAU * i / TURNS) * WALK_MPS * SimClock.TICK_DT
		me.pos = stood
		for k: int in WALK_TICKS:
			stage.intent.move_by = by
			stage.pilot.motion.vault.guard_move(stage)
			var next: Vector2 = stage.collide_preview(me.pos + stage.intent.move_by)
			if next.distance_to(me.pos) < 0.001 or _hits(me.pos, next, bodies):
				break
			me.pos = next
		if me.pos.distance_to(stood) > APART_M and _leaves(me.pos, bodies, FINE_M):
			out = true
			break
	me.pos = stood
	stage.intent.move_by = asked
	return out


## A flood from `from`: does it get REACH_M away? Leaves the spots it reached in `cage`.
func _leaves(from: Vector2, bodies: Array[Fighter], cell_m: float) -> bool:
	var seen: Dictionary[Vector2i, bool] = {Vector2i.ZERO: true}
	var open: Array[Vector2i] = [Vector2i.ZERO]
	cage = [from]
	while not open.is_empty():
		var cell: Vector2i = open.pop_back()
		if Vector2(cell).length() * cell_m > REACH_M:
			return true
		var here: Vector2 = from + Vector2(cell) * cell_m
		for step: Vector2i in NEXT:
			var to: Vector2i = cell + step
			var at: Vector2 = from + Vector2(to) * cell_m
			if seen.has(to) or not _steps(here, at, bodies, cell_m * FIT):
				continue
			seen[to] = true
			open.append(to)
			cage.append(at)
	return false


## One step of his. A body that already touches him never bars the way off it.
func _steps(from: Vector2, at: Vector2, bodies: Array[Fighter], fit_m: float) -> bool:
	var r: float = _arena.rivet.radius_m
	if BodySettle.step_of(from, at, r, _arena.walls).distance_to(at) > fit_m:
		return false
	return not _hits(from, at, bodies)


func _hits(from: Vector2, at: Vector2, bodies: Array[Fighter]) -> bool:
	for h: Fighter in bodies:
		var d: float = at.distance_to(h.pos)
		if d < PocketRoom._reach(h) and d <= from.distance_to(h.pos):
			return true
	return false
