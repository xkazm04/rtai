class_name SoulDuel
extends RefCounted
## n39 ghosts, round 2: what a soul does for Rivet in a boss duel. It takes no hp there
## (SoulAnswer never strikes a boss). When a perfect parry of the boss's own blow is paid (the
## night's one definition, the street's gap), the soul that rode last steps out and holds him
## in the window Rivet has just earned: the boss's recovery clock stands for hold_ticks more
## inside its punish window, once any hold of his own (his reel, his stagger) has run out. A
## window that was never open stays shut: a blocked blow, a blow that landed, a roll, a parry
## of somebody else's round pay nothing here. ghost_n39.json duel; off with the lane's flag.

## Holds begun and the ticks the clock stood (a run's count).
var holds: int = 0
var held_ticks: int = 0
## View: the tick the running hold began (-1 = none), the ticks it still owes, and where Rivet
## stood when it began (the soul leaves him from there).
var began: int = -1
var left: int = 0
var from: Vector2 = Vector2.ZERO
var _wait: int = 0
var _recovering: bool = false


## The boss fight on the deploy's stage (null = none: the street).
static func fight_of(ghosts: GhostPilot) -> BossFight:
	var stage: ArenaStage = ghosts.deploy.dump.stage_now as ArenaStage
	if stage == null:
		return null
	for hook: ArenaHook in stage.hooks:
		var boss: BossHook = hook as BossHook
		if boss != null and boss.fight != null:
			return boss.fight
	return null


## SoulAnswer.pay, for a paid perfect PARRY with no street body to answer: true when the boss's
## blow is the one that was parried (he strikes, or his recovery has only just begun).
func begin(ghosts: GhostPilot, tuning: SoulsN39) -> bool:
	from = ghosts.deploy.dump.stage_now.arena.rivet.pos
	return begin_on(fight_of(ghosts), tuning)


func begin_on(f: BossFight, tuning: SoulsN39) -> bool:
	if f == null or tuning.duel_hold_ticks <= 0:
		return false
	var his: bool = f.state == BossFight.State.ACTIVE
	his = his or (f.state == BossFight.State.RECOVER and f.t <= 2)
	if not his:
		return false
	holds += 1
	var text: String = "duel hold %d: tick=%d frame=%d (the clock stood %d ticks so far)"
	Log.info("souls", text % [holds, f.now(), Engine.get_frames_drawn(), held_ticks])
	began = f.now()
	left = tuning.duel_hold_ticks
	_wait = tuning.duel_wait_ticks
	_recovering = false
	return true


## One tick, before the fight steps: the clock stands while the hold is owed.
func step(ghosts: GhostPilot) -> void:
	if left > 0:
		step_on(fight_of(ghosts))


func step_on(f: BossFight) -> void:
	if left <= 0:
		return
	_wait -= 1
	if f == null or _wait <= 0:
		left = 0
		return
	if f.state != BossFight.State.RECOVER:
		if _recovering:
			left = 0  # the recovery ended (he went down, changed phase, was dazed out of it)
		return
	_recovering = true
	if holdable(f):
		f.t -= 1
		left -= 1
		held_ticks += 1


## True on a tick the recovery's clock may stand: inside the punish window, past the ticks his
## script judges the blow on, in a window Rivet earned, and no hold of the boss's own running.
static func holdable(f: BossFight) -> bool:
	if f.attack == null or f.t < 3 or f.t > f.attack.punish:
		return false
	var own: BossDefenceOwn = null
	if f.brain != null and f.brain.defence != null:
		own = f.brain.defence.own
	return own == null or (own.earned(f) and own.held(f) == 0)


func write_state(out: StreamPeerBuffer) -> void:
	if left <= 0:
		return
	out.put_utf8_string("soul_duel")
	out.put_32(left)
	out.put_32(_wait)
	out.put_8(int(_recovering))
