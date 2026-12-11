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
var blind: int = 0
var fallbacks: int = 0
## Rivet is off the floor behind cover: the unit way round it for him (ZERO = he is not).
var way: Vector2 = Vector2.ZERO
var _back: bool = false


## His IDLE step. True = he fell back this tick (the caller moves him no further).
func step(f: BossFight, brain: BossBrain) -> bool:
	blind = blind + 1 if brain.seen.los_blocked else 0
	if blind == 0:
		_back = false
		return false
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
		f.body.pos += to.normalized() * mps * SimClock.TICK_DT
	return true


## The unit direction a body of radius `r` at `from` takes to get to `to` round what is solid
## between them: toward the end of a box from which `to` is in sight and which no OTHER box
## hides from him (his own box he slides along), the one with the shortest whole path; then on
## to `to`. ZERO when nothing is between them, or there is no such end.
static func route(walls: ArenaWalls, from: Vector2, to: Vector2, r: float) -> Vector2:
	if not walls.blocks(from, to):
		return Vector2.ZERO
	var best: Vector2 = Vector2.INF
	var least: float = INF
	var others: ArenaWalls = ArenaWalls.new()
	for box: Rect2 in walls.boxes:
		others.boxes = walls.boxes.filter(func(b: Rect2) -> bool: return b != box)
		var reach: Vector2 = box.size * 0.5 + Vector2.ONE * (r + ROUND_M)
		var wide: bool = box.size.x >= box.size.y
		var long: Vector2 = Vector2(reach.x, 0.0) if wide else Vector2(0.0, reach.y)
		for end: Vector2 in [box.get_center() - long, box.get_center() + long]:
			var path: float = from.distance_to(end) + end.distance_to(to)
			if path < least and not walls.blocks(end, to) and not others.blocks(from, end):
				least = path
				best = end
	if best == Vector2.INF:
		return Vector2.ZERO
	return from.direction_to(to if from.distance_to(best) <= REACHED_M else best)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(blind)
