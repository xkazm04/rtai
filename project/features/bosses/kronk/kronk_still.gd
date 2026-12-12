class_name KronkStill
extends RefCounted
## The turret meter (KronkPress, telemetry only, never hashed): the ticks he is live (idle,
## telling, striking, recovering), the ticks of them he neither moved nor turned, the slams he
## dropped and Rivet's distance from the ring's centre at each drop.

const LIVE: Array[BossFight.State] = [
	BossFight.State.IDLE, BossFight.State.WINDUP, BossFight.State.ACTIVE, BossFight.State.RECOVER
]

var live_ticks: int = 0
var still_ticks: int = 0
var drops: int = 0
var miss_m: float = 0.0
var _was: Vector2 = Vector2.INF
var _was_face: Vector2 = Vector2.ZERO


func step(f: BossFight) -> void:
	if f.state in LIVE and _was != Vector2.INF:
		live_ticks += 1
		var turned: bool = absf(_was_face.angle_to(f.body.facing)) > 0.002
		if f.body.pos.distance_to(_was) < 0.002 and not turned:
			still_ticks += 1
	_was = f.body.pos
	_was_face = f.body.facing


## A slam's ring at `ring` came down with Rivet at `rivet`.
func drop(rivet: Vector2, ring: Vector2) -> void:
	drops += 1
	miss_m += rivet.distance_to(ring)


func telemetry() -> Dictionary:
	return {
		"still_share": snappedf(float(still_ticks) / float(maxi(live_ticks, 1)), 0.001),
		"drops": drops,
		"drop_miss_m": snappedf(miss_m / float(maxi(drops, 1)), 0.01),
	}
