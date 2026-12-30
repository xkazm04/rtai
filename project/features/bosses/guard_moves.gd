class_name GuardMoves
extends BossMoves
## n45 (`--guard-room-n45`): a helper's walk between blows when GuardRoom gives him a place. He
## heads for `way` instead of straight at Rivet, at his own pace and with the same detour round
## cover, and never takes his eyes off Rivet. No way (Vector2.INF): he walks as they all did.

const ARRIVED_M: float = 0.1

var way: Vector2 = Vector2.INF
## His pace, 1 = his own: a step aside on the way in comes on top of his pace to Rivet, not off it.
var hurry: float = 1.0


static func give(f: BossFight) -> void:
	var m: GuardMoves = GuardMoves.new()
	m.keep_m = f.moves.keep_m
	f.moves = m


func idle_step(f: BossFight, target: Vector2) -> void:
	if way == Vector2.INF:
		super.idle_step(f, target)
		return
	var own: Vector2 = Vector2(keep_m, speed_k)
	keep_m = ARRIVED_M
	speed_k *= hurry
	super.idle_step(f, way)
	keep_m = own.x
	speed_k = own.y
	var look: Vector2 = target - f.body.pos
	if look.length() > 0.01:
		f.body.facing = look.normalized()
