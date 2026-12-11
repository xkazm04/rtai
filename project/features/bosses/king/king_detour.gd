class_name KingDetour
extends RefCounted
## n37 agility: on foot he walks round his own stalled car (--boss-brain; KingMoves hooks it).
## The wreck is solid (KingMoves.WRECK_SOLID: three boxes along the car), and the mover walks
## straight at Rivet, so a Rivet beyond the car (a respawn down the boulevard, a Rivet who hides
## behind it) pinned him against it, dashing in place for 14 s (n37 session 2, seed 1). Now, while
## the straight line to Rivet runs into the car, his walk heads for the near end of the car on
## his own side, then round it to Rivet's side; the end he picked holds until the line is clear.
## Only the direction bends: the distance stays Rivet's, so his keep, dash and arrival read as
## before. Sim state: `side` (hashed by KingMoves).

## Room past the boxes' corners (each box is a circle of its half diagonal here).
const PAD_M: float = 0.25

## The car's end he walks round: -1 / +1 along the car's facing, 0 = the way is clear.
var side: int = 0


## Lends the mover the bent way for one step: `seen.rel` is bent in place and Rivet's own vector
## is returned for the caller to put back (the brain's picks read where he really stands).
func lend(seen: BossRead, pos: Vector2, car_at: Vector2, facing: Vector2, r: float) -> Vector2:
	var rel: Vector2 = seen.rel
	seen.rel = bend(pos, rel, car_at, facing, r)
	return rel


## The walk's vector from `pos` toward Rivet at `pos + rel`: `rel` itself when the way is clear,
## else bent toward the corner he goes round (same length). `r` = his body's radius.
func bend(pos: Vector2, rel: Vector2, car_at: Vector2, facing: Vector2, r: float) -> Vector2:
	var clear: float = clear_m(r)
	if (
		car_at == Vector2.INF
		or rel.length() < 0.01
		or not blocked(pos, pos + rel, car_at, facing, clear)
	):
		side = 0
		return rel
	if side == 0:
		side = pick(pos, pos + rel, car_at, facing, clear)
	var way: Vector2 = corner(pos, pos + rel, car_at, facing, clear, side)
	if pos.distance_to(way) < 0.01:
		return rel
	return (way - pos).normalized() * rel.length()


## How far off a box's centre his centre must pass.
static func clear_m(r: float) -> float:
	return KingMoves.WRECK_BOX_M * 0.5 * sqrt(2.0) + r + PAD_M


## The three boxes' centres along the car.
static func centres(car_at: Vector2, facing: Vector2) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for k: int in [-1, 0, 1]:
		out.append(car_at + facing * KingMoves.WRECK_STEP_M * k)
	return out


## The straight walk from `a` to `b` runs into the car (walking off a box beside him is free).
static func blocked(a: Vector2, b: Vector2, car_at: Vector2, facing: Vector2, clear: float) -> bool:
	var ab: Vector2 = b - a
	var len2: float = ab.length_squared()
	for c: Vector2 in centres(car_at, facing):
		var t: float = clampf((c - a).dot(ab) / len2, 0.0, 1.0) if len2 > 0.0 else 0.0
		if t > 0.0 and c.distance_to(a + ab * t) < clear:
			return true
	return false


## The end of the car with the shorter way round (+1 on a tie).
static func pick(a: Vector2, b: Vector2, car_at: Vector2, facing: Vector2, clear: float) -> int:
	var reach: float = KingMoves.WRECK_STEP_M + clear
	var plus: Vector2 = car_at + facing * reach
	var minus: Vector2 = car_at - facing * reach
	return (
		1
		if a.distance_to(plus) + plus.distance_to(b) <= a.distance_to(minus) + minus.distance_to(b)
		else -1
	)


## The corner to head for: the end's corner on his own side, and once he stands past the end,
## the corner on Rivet's side (so he comes round, not back across the car).
static func corner(
	a: Vector2, b: Vector2, car_at: Vector2, facing: Vector2, clear: float, end: int
) -> Vector2:
	var reach: float = KingMoves.WRECK_STEP_M + clear
	var past: bool = (a - car_at).dot(facing) * float(end) >= reach - 0.05
	var n: Vector2 = facing.orthogonal()
	var lat: float = signf(((b if past else a) - car_at).dot(n))
	return car_at + facing * reach * float(end) + n * (lat if lat != 0.0 else 1.0) * clear


func write_state(out: StreamPeerBuffer) -> void:
	out.put_8(side)
