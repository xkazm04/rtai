class_name BossPhaseBack
extends RefCounted
## n39 unify, round 4 (the owner's verdict; `--duel-stack`, also under `--n39=on`): a death resets
## the boss in a duel. When Rivet dies, the boss gets back the hp his current phase began at (the
## first phase: all of it), so a fight is won inside one life's hold on the phase, never by
## chipping him down over several deaths. A phase line Rivet already crossed stays crossed (a
## change pending or played is never undone), and nothing is tuned: the hp comes back to the value
## the phase table already holds. Sim state (the boss's hp); the counts are telemetry.

## Deaths that gave hp back, and the boss hp they gave (a fraction of his whole bar, summed).
var resets: int = 0
var given: float = 0.0


## BossRespawn.step, on the tick a death is counted. True: hp was given back.
func apply(f: BossFight) -> bool:
	if not DuelStack.on():
		return false
	var at: float = start_hp(f)
	if at < 0.0 or f.body.hp >= at:
		return false
	given += (at - f.body.hp) / f.spec.hp
	f.body.hp = at
	resets += 1
	Log.info("bosses", "%s back to his phase's %.0f hp (Rivet died)" % [f.spec.id, at])
	return true


## The hp his current phase began at; -1 when nothing is to be given back: he is down for good,
## changing phase, or held at the next phase's line (the change is pending).
static func start_hp(f: BossFight) -> float:
	if f.state in [BossFight.State.DEFEATED, BossFight.State.TRANSITION]:
		return -1.0
	var phases: Array[BossSpec.Phase] = f.spec.phases
	var next: int = f.phase + 1
	var line: float = f.spec.hp * phases[next].hp_below if next < phases.size() else 0.0
	if next < phases.size() and f.body.hp <= line:
		return -1.0
	return f.spec.hp * phases[f.phase].hp_below


func telemetry() -> Dictionary:
	return {"phase_resets": resets, "hp_given_back": snappedf(given, 0.001)}
