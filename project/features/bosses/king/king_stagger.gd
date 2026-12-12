class_name KingStagger
extends RefCounted
## n38 gap 4, the King's side (--boss-brain; king.json `defence.stagger`): defending him well
## pays through his own body. Verified in the base: a parried blow (KingWits.met) only rocked his
## drawing; in the sim his recovery ran its normal length with its normal punish window, so a
## perfect parrier earned nothing a blocker did not. Now:
## - a parried blow staggers him: his recovery is held open `parried_s` longer, and every tick of
##   that counts as the punish window (the row's punish_k on each hit): the free follow-up;
## - a blow a roll went through at the last moment (its active window met Rivet's i-frames) leaves
##   him over-committed `rolled_s` longer, punishable the same way.
## The hold stops the recovery's clock on its second tick (BossFight.hurt reads t <= punish), so
## the engine's own rules decide the damage; no shared code changes.

## Ticks of stagger left (0 = none), and the fight's count (telemetry).
var left: int = 0
var staggers: int = 0
var overcommits: int = 0
var parried_t: int = 0
var rolled_t: int = 0


func _init(cfg: Dictionary = {}) -> void:
	parried_t = BossAttack.ticks(BossAttack.opt(cfg, "parried_s", 0.0))
	rolled_t = BossAttack.ticks(BossAttack.opt(cfg, "rolled_s", 0.0))


## Every tick, after KingWits.watch has judged the blow (`met`, on the recovery's first tick).
func tick(f: BossFight, met: StringName, rolled: bool) -> void:
	if f.state != BossFight.State.RECOVER or f.attack == null:
		left = 0
		return
	if f.t == 1:
		left = 0
		if met == KingMemory.PARRIED and parried_t > 0:
			left = parried_t
			staggers += 1
		elif rolled and rolled_t > 0:
			left = rolled_t
			overcommits += 1
	elif left > 0 and f.t >= 3:
		left -= 1
		f.t -= 1  # the clock stands on its 2nd tick: the punish window while he reels


func reeling() -> bool:
	return left > 0


func telemetry() -> Dictionary:
	return {"staggers": staggers, "overcommits": overcommits}


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(left)
