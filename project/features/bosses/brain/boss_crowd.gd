class_name BossCrowd
extends RefCounted
## n39 unify, telemetry only (never hashed, reads only; BossMeter steps it with the brain on or
## off): how much of the fight Rivet spent hugging the boss (inside boss_brain.json
## when.hug_max_m of his skin), how much of that in his rear 120 degrees, and how many of
## Rivet's hits landed from there. A hugger is answered when these fall, not when a bot dies.

var near: int = 0
var behind: int = 0
var hits: int = 0
var hits_behind: int = 0
var _hurt_seen: int = -1000000


func step(f: BossFight, r: Fighter) -> void:
	var rel: Vector2 = r.pos - f.body.pos
	var dist: float = rel.length()
	var close: bool = dist - f.body.radius_m <= BossBrainTable.shipped().when["hug_max_m"]
	var back: bool = dist > 0.01 and f.body.facing.dot(rel / dist) <= BossBrain.BEHIND_DOT
	near += 1 if close else 0
	behind += 1 if close and back else 0
	if f.body.hurt_tick > _hurt_seen:
		hits += 1
		hits_behind += 1 if back else 0
	_hurt_seen = f.body.hurt_tick


func telemetry(ticks: int) -> Dictionary:
	var n: float = float(maxi(ticks, 1))
	return {
		"hug_share": snappedf(float(near) / n, 0.001),
		"hug_behind_share": snappedf(float(behind) / n, 0.001),
		"hit_ticks": hits,
		"hit_ticks_behind": hits_behind,
	}
