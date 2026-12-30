class_name BodySettle
extends RefCounted
## --hunt-n43: where a pushed body comes to rest (found by tools/fuzz). Without it a body is moved
## first and taken out of the walls after, by the shortest way: a man run down against the yard
## wall, or thrown by a ghost, came out on its far side. Here the way from where he stood is walked
## in short steps, each taken out of the walls, so he stops at the near face. And a blow that moves
## a body more than SNAP_M in one tick (a tackle, a stomp, a ghost's shove: each of a dozen places
## adds its whole length at once) is slid over some ticks, with the same length and way.

const FLAG: String = "--hunt-n43"
## Shorter than a body's radius, so no step can put its centre past a wall's middle.
const STEP_M: float = 0.3
## No walk, leap or dash of a foe moves this far in one tick (the fastest leaps at 15 m/s).
const SNAP_M: float = 0.5
const EASE_M: float = 0.3
## Rivet's longest step in one tick (a dash) with room to spare.
const RIVET_STEP_M: float = 1.5
## A dying body leaves the wall it was killed at this fast (9 m/s, inside its fall).
const LAY_M: float = 0.15
## A man wedged between a prop and the kerb works himself free at least this fast (1.2 m/s).
const CREEP_M: float = 0.02
## A boss walks out of a prop at 4.5 m/s, his own pace.
const UNWEDGE_M: float = 0.075


class Slide:
	var left: Vector2
	var ticks: int


## The street between its kerbs (GauntletStreet), or null: a yard or a room is all walls.
var ground: GauntletRest = null
## Where every live or still sliding hostile was when the tick began, by id.
var _from: Dictionary[int, Vector2] = {}
var _slides: Dictionary[int, Slide] = {}
var _steps_out: bool = LaunchArgs.on(BodyPath.FLAG)


## null with the flag off: nothing is built, stepped or hashed.
static func make() -> BodySettle:
	return BodySettle.new() if LaunchArgs.on(FLAG) else null


func begin(hostiles: Array[Fighter]) -> void:
	_from.clear()
	for h: Fighter in hostiles:
		if h.alive() or _slides.has(h.id):
			_from[h.id] = h.pos


## `h` out of the walls, on the side it came from. A boss's own leaps come after this, in his hook.
func place(h: Fighter, walls: ArenaWalls) -> Vector2:
	var from: Vector2 = _from.get(h.id, h.pos)
	if from.distance_to(h.pos) > SNAP_M:
		throw(h, h.pos - from)
		h.pos = from
		_ease(h)
	var at: Vector2 = walk(from, h.pos, h.radius_m, walls)
	if ground == null or h.brain_owned:
		return at
	at = ground.kerbed(at, h.radius_m)
	if ground.open_at(at, h.radius_m):
		return at
	# Wedged between a prop and the kerb: round the prop on the street's side, never over the kerb.
	at = walk(from, ground.inward(from, maxf(from.distance_to(h.pos), CREEP_M)), h.radius_m, walls)
	at = ground.kerbed(at, h.radius_m)
	return at if ground.open_at(at, h.radius_m) else freed(h, ground.nearest(from, h.radius_m))


## n45 (--body-jumps-n45): a wedged body goes to its free spot, up to 4.5 m off, in steps no longer
## than a slide's; before, it was there on the next tick.
func freed(h: Fighter, free: Vector2) -> Vector2:
	if not _steps_out:
		return free
	var from: Vector2 = _from.get(h.id, h.pos)
	return from.move_toward(free, EASE_M)


## The free spot for a man who joins the fight at `at`.
func entry(at: Vector2, radius: float, walls: ArenaWalls) -> Vector2:
	return ground.nearest(at, radius) if ground != null else walls.push_out(at, radius)


## A boss on his fight's floor; `settle` null (the flag off) is the clamp alone.
static func kept_in(settle: BodySettle, f: BossFight, inner: Rect2) -> Vector2:
	f.body.pos = f.body.pos.clamp(inner.position, inner.end)
	if settle == null or f.state == BossFight.State.ACTIVE:
		return f.body.pos
	return settle.unwedge(f.body)


## A boss a prop has pushed against the kerb stands in it (his floor's edge holds him there): a
## step of his way out, to the nearest free spot of the street, longer than his own step into it.
func unwedge(h: Fighter) -> Vector2:
	if ground == null or ground.open_at(h.pos, h.radius_m):
		return h.pos
	var from: Vector2 = _from.get(h.id, h.pos)
	var own: float = minf(h.pos.distance_to(from), STEP_M)
	return h.pos.move_toward(ground.nearest(h.pos, h.radius_m), own + UNWEDGE_M)


## Where a body going `from` - `to` ends: against the first wall on its way, slid along it.
## Between a prop and a wall the way out of the one can lead through the other: there he stays.
static func walk(from: Vector2, to: Vector2, radius: float, walls: ArenaWalls) -> Vector2:
	var steps: int = maxi(1, ceili(from.distance_to(to) / STEP_M))
	var at: Vector2 = from
	# A step shorter than the radius whose end is clear of every box by the radius crossed none:
	# nearly every body's every tick, so the test of all the boxes is kept for the others.
	var short: bool = radius > STEP_M and walls.moving.is_empty()
	for i: int in steps:
		var end: Vector2 = at + (to - from) / steps
		var next: Vector2 = walls.push_out(end, radius)
		if short and next == end:
			at = next
			continue
		if walls.blocks(at, next) and not walls.blocks(at, at):
			return at
		at = next
	return at


## Rivet's own step from `from` to a blocked `to`. A spot further off is somebody asking about it
## (cover, a vault's landing), not a step.
static func step_of(from: Vector2, to: Vector2, radius: float, walls: ArenaWalls) -> Vector2:
	if from.distance_to(to) > RIVET_STEP_M:
		return walls.push_out(to, radius)
	return walk(from, to, radius, walls)


## Rivet out of a body that blocks him: as far as he came in this tick and EASE_M more, so a roll
## that ends inside a boss is carried out of him over some ticks; never through a wall.
func clear_of(arena: CombatArena, out: Vector2, rivet_vel: Vector2) -> Vector2:
	var at: Vector2 = arena.rivet.pos
	var to: Vector2 = at + (out - at).limit_length(rivet_vel.length() * SimClock.TICK_DT + EASE_M)
	if arena.walls == null or not arena.walls.blocks(at, to):
		return to
	return walk(at, to, arena.rivet.radius_m, arena.walls)


## A man the blow killed is thrown like a living one, for as long as the throw lasts.
func fall(h: Fighter, walls: ArenaWalls) -> void:
	if _from.has(h.id):
		h.pos = place(h, walls)


## A blow throws `h` along `by`; a second one on the way starts the slide again. The first tick of
## a slide is its longest and is never over STEP_M.
func throw(h: Fighter, by: Vector2) -> void:
	var thrown: Slide = Slide.new()
	thrown.left = by
	thrown.ticks = maxi(1, ceili(2.0 * by.length() / STEP_M) - 1)
	_slides[h.id] = thrown


## One tick of every slide, before the bodies meet.
func slide(hostiles: Array[Fighter]) -> void:
	if _slides.is_empty():
		return
	for h: Fighter in hostiles:
		if _slides.has(h.id):
			_ease(h)


func _ease(h: Fighter) -> void:
	var s: Slide = _slides[h.id]
	var by: Vector2 = s.left * (2.0 / (s.ticks + 1))
	h.pos += by
	s.left -= by
	s.ticks -= 1
	if s.ticks == 0:
		@warning_ignore("return_value_discarded")
		_slides.erase(h.id)


func write_state(out: StreamPeerBuffer) -> void:
	for id: int in _slides:
		out.put_32(id)
		out.put_32(_slides[id].ticks)
		out.put_float(_slides[id].left.x)
		out.put_float(_slides[id].left.y)
