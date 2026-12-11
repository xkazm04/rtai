class_name KrumpSight
extends RefCounted
## What Krump does about a Rivet he cannot see (--boss-brain, n37). The arena's cover is solid
## for bodies and rounds but not for a blow's zone, so he stood at the hub's wall and cut, jabbed
## and lunged THROUGH it at a Rivet who had just come back, and followed him along it so he could
## never round it: the respawn fed the spiral. Now no blow of his starts through solid cover
## except the ones that go over it by design (`OVER`: the airstrike, the megaphone), and once
## Rivet has been out of sight for `BLIND_TICKS` he stops hunting along the cover and falls back
## toward the middle of the floor, facing him: come out and fight. A Rivet who is OFF the floor
## behind cover (back at the hub after a death) is not shelled or shouted at either, and `way` is
## the way round that cover for him: KrumpMoves hands it to the bots through threat_away, because
## BossBot walks a respawned Rivet straight at the floor's middle, into the hub's wall, and stays
## there (a player walks out through the gap). Sim state: hashed through KrumpMoves.write_state.

## Blows that reach over or through cover by design.
const OVER: Array[StringName] = [&"airstrike", &"megaphone"]
## Ticks out of sight before he falls back (a second: a crate is rounded sooner than that).
const BLIND_TICKS: int = 60
## He stops this close to the floor's middle.
const HOME_M: float = 1.5
## A body rounds a box's end this far off it (on top of its radius), and has "reached" the end
## inside REACHED_M of that point.
const ROUND_M: float = 0.9
const REACHED_M: float = 0.7

## The middle of the fight's floor (KrumpHook sets it; INF = unknown: he never falls back).
var home: Vector2 = Vector2.INF
## The floor he keeps to, its edge strip left out (KrumpHook sets it; no area = no rule).
var inner: Rect2 = Rect2()
var edge_ticks: int = 0
var blind: int = 0
var fallbacks: int = 0
## Rivet is off the floor behind cover: the unit way round it for him (ZERO = he is not).
var way: Vector2 = Vector2.ZERO
## His own way to the middle round what stands between (ZERO = straight; KrumpHook sets it:
## he ejected into a corner behind his own wreck and walked into it for the rest of the fight).
var home_way: Vector2 = Vector2.ZERO
var _back: bool = false


## His IDLE step. True = he fell back this tick (the caller moves him no further).
func step(f: BossFight, brain: BossBrain) -> bool:
	blind = blind + 1 if brain.seen.los_blocked else 0
	if blind == 0:
		_back = false
		return _off_the_edge(f, brain)
	for id: StringName in f.spec.phases[f.phase].attacks:
		if not id in OVER or way != Vector2.ZERO:
			var was: int = f.ready_at.get(id, 0)
			f.ready_at[id] = maxi(was, f.now() + 2)
	var waits: bool = blind > BLIND_TICKS or way != Vector2.ZERO
	if not waits or home == Vector2.INF or brain.mover.lunging():
		return false
	fallbacks += 1 if not _back else 0
	_back = true
	var read: BossRead = brain.seen
	brain.mover.face(f, brain, read.rel / read.dist if read.dist > 0.01 else f.body.facing)
	var to: Vector2 = home - f.body.pos
	if to.length() > HOME_M:
		var mps: float = BossAttack.opt(f.spec.brain, "move_mps", f.spec.move_mps)
		var dir: Vector2 = home_way if home_way != Vector2.ZERO else to.normalized()
		f.body.pos += dir * mps * SimClock.TICK_DT
	return true


## He does not fight with his back on the floor's edge: outside `inner` he walks back in, still
## facing Rivet (his blows may start as he does). A duel wants room on every side, and BossBot
## will not stand within 3 m of the edge, so a boss on it cannot be reached.
func _off_the_edge(f: BossFight, brain: BossBrain) -> bool:
	if not inner.has_area() or inner.has_point(f.body.pos) or brain.mover.lunging():
		return false
	var read: BossRead = brain.seen
	brain.mover.face(f, brain, read.rel / read.dist if read.dist > 0.01 else f.body.facing)
	var mps: float = BossAttack.opt(f.spec.brain, "move_mps", f.spec.move_mps)
	f.body.pos += f.body.pos.direction_to(home) * mps * SimClock.TICK_DT
	edge_ticks += 1
	return true


## The unit direction a body of radius `r` at `from` takes to get to `to` round what is solid
## between them: toward a corner of a box (stood off it by r + ROUND_M) that he can walk to in a
## straight line and from which `to` is in sight, the one with the shortest whole path; at the
## corner, on to `to`. With no such corner, one from which only its own box hides `to` (he slides
## round it). ZERO when nothing is between them, or there is no corner at all.
static func route(walls: ArenaWalls, from: Vector2, to: Vector2, r: float) -> Vector2:
	if not walls.blocks(from, to):
		return Vector2.ZERO
	var best: Vector2 = _corner(walls, from, to, r, false)
	if best == Vector2.INF:
		best = _corner(walls, from, to, r, true)
	if best == Vector2.INF:
		return Vector2.ZERO
	return from.direction_to(to if from.distance_to(best) <= REACHED_M else best)


## The corner route() heads for, or INF. `slide`: its own box may stand between it and `to`.
static func _corner(
	walls: ArenaWalls, from: Vector2, to: Vector2, r: float, slide: bool
) -> Vector2:
	var best: Vector2 = Vector2.INF
	var least: float = INF
	var past: ArenaWalls = walls
	for box: Rect2 in walls.boxes:
		if slide:
			past = ArenaWalls.new()
			past.boxes = walls.boxes.filter(func(b: Rect2) -> bool: return b != box)
		var out: Rect2 = box.grow(r + ROUND_M)
		for c: Vector2 in [
			out.position,
			out.end,
			Vector2(out.end.x, out.position.y),
			Vector2(out.position.x, out.end.y)
		]:
			var path: float = from.distance_to(c) + c.distance_to(to)
			if path < least and not walls.blocks(from, c) and not past.blocks(c, to):
				least = path
				best = c
	return best


func telemetry() -> Dictionary:
	return {"fallbacks": fallbacks, "edge_ticks": edge_ticks}


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(blind)
