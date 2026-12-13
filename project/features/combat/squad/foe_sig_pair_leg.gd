class_name FoeSigPairLeg
extends RefCounted
## wk 04 AI-03: a SWAT pair's started leg runs to its end. n34 found legs cancelled after about
## 1 s by FoeSigPair._decide (either member inside danger_m, a holder that cannot hold, a mover
## that is unavailable). With commit, a leg under way runs until the mover arrives (ARRIVAL_M) or
## swap_s ends; only the mover inside danger_m (or its death, which ends the pair) cancels it, and
## a holder that lost its line swaps at the leg's end. `--foe-legs=cancel` (or the SWAT row's
## signature.leg_commit false, the shipped default) is n34's cancel; `=commit` forces this.

const FLAG: String = "--foe-legs"


static func on(sig: FoeSigRow) -> bool:
	var m: String = LaunchArgs.value(FLAG) if LaunchArgs.has(FLAG) else ""
	if m == "cancel":
		return false
	return m == "commit" or sig.leg_commit


## True when the leg under way is kept this tick: _decide then changes nothing.
static func keeps(mover: EnemyAgent, pair: FoeSigPairGait, pit: EnemyPit) -> bool:
	if pair.run_tick == FoeGait.NEVER or not pair.flank.is_finite() or not on(mover.arch.sig):
		return false
	if mover.pos.distance_to(pit.rivet_pos) < mover.arch.danger_m:
		return false
	return mover.pos.distance_to(pair.flank) > FoeSigPair.ARRIVAL_M and pit.tick < pair.swap_tick


## The holder can keep the lane: available, within attack_m and with a line to Rivet.
static func can_cover(e: EnemyAgent, pit: EnemyPit, map: GuardRouteMap) -> bool:
	var gait: FoeSigPairGait = e.gait as FoeSigPairGait
	if gait.unavailable(pit.tick) or e.pos.distance_to(pit.rivet_pos) > e.arch.attack_m:
		return false
	if pit.tactics != null and SquadLanes.blocker(e, pit) != null:  # n39: a mate on its lane
		return false
	return map.sight_line(e.pos, pit.rivet_pos) if map != null else e.sees
