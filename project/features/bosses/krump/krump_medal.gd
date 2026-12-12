class_name KrumpMedal
extends RefCounted
## The medal shield turns Rivet's blade too (krump.json `stride.medal`, --boss-brain, n38 gap 4).
## The shield already turns his rounds; now through each of his BLOWS (its tell and its active
## window) with Rivet at the suit's front (within `reach_m` of its skin, inside `arc_deg` of its
## facing), nothing of his reaches the suit: a claw or blade mashed into the tell clangs off the
## medal (it flashes and sparks). Trading into his blows is not how he falls: the openings are
## the gaps between his blows, his recoveries (the punish window: the medal drops), a parried
## blow, a reel, a stance break, a breath (he vents: Rivet's turn) and his back.
## Sim state: hashed through KrumpMoves.write_state (only while on).

var clangs: int = 0
var _cfg: Dictionary = {}
var _was_covered: bool = false


func setup(cfg: Dictionary) -> void:
	_cfg = cfg


func on() -> bool:
	return not _cfg.is_empty()


## Once per tick after the fight stepped (KrumpHook): true = the medal covers him for the next
## tick (the caller clears his `exposed`). `swung`: Rivet began a swing this tick; `breathing`:
## he is in a breath (KrumpTempo: he vents, his guard is down: Rivet's turn).
func step(f: BossFight, rivet: Fighter, ejected: bool, swung: bool, breathing: bool) -> bool:
	var blow: bool = f.state == BossFight.State.WINDUP or f.state == BossFight.State.ACTIVE
	var up: bool = KrumpShield.up(f, ejected) and blow and not breathing
	var covered: bool = on() and f.brain != null and up and front(f, rivet)
	if covered and swung:
		clangs += 1
	_was_covered = covered
	return covered


## Rivet stands at the suit's front: within reach_m of its skin, inside arc_deg of its facing.
func front(f: BossFight, rivet: Fighter) -> bool:
	var rel: Vector2 = rivet.pos - f.body.pos
	var reach: float = f.body.radius_m + rivet.radius_m + BossAttack.opt(_cfg, "reach_m", 0.0)
	if rel.length() > reach or rel.length() < 0.01:
		return false
	var half: float = deg_to_rad(BossAttack.opt(_cfg, "arc_deg", 0.0)) * 0.5
	return f.body.facing.dot(rel.normalized()) >= cos(half)


func telemetry() -> Dictionary:
	return {"clangs": clangs}


func write_state(out: StreamPeerBuffer) -> void:
	if not on():
		return
	out.put_32(clangs)
	out.put_8(int(_was_covered))
