class_name BossMeter
extends RefCounted
## Telemetry only, with --boss-brain on or off (so the two can be compared): how long the boss
## left Rivet alone and how much of the fight Rivet spent far away. Never hashed, reads only.

const BETWEEN: Array[BossFight.State] = [
	BossFight.State.IDLE,
	BossFight.State.RECOVER,
	BossFight.State.CHECK,
]

var ticks: int = 0
## Ticks Rivet stood beyond boss_brain.json meter.far_m.
var far: int = 0
## The longest run of ticks with no tell, no active attack and no late hazard on Rivet.
var idle_longest: int = 0
var idle_total: int = 0
## Move variety, reaction latency and the dead-time histogram (BossFeel).
var feel: BossFeel = BossFeel.new()
## n38: idle in reach, lost target, longest lock (BossGaps).
var gaps: BossGaps = BossGaps.new()
## n39: the share of the fight Rivet hugged him, and hit him from behind (BossCrowd).
var crowd: BossCrowd = BossCrowd.new()
var _idle: int = 0


## BossHook, each tick before the fight steps: Rivet's hands for the reaction latency.
func watch(stage: ArenaStage) -> void:
	feel.hands(stage, ticks + 1)  # `step` counts this tick after


func step(f: BossFight, r: Fighter) -> void:
	if f.state == BossFight.State.DEFEATED or not r.alive():
		return
	ticks += 1
	far += 1 if f.body.pos.distance_to(r.pos) > BossBrainTable.shipped().far_m else 0
	var calm: bool = f.state in BETWEEN
	calm = calm and f.moves.threat_away(r.pos, r.radius_m) == Vector2.ZERO
	calm = calm and not (f.brain != null and f.brain.mover.dashing())
	if f.state == BossFight.State.TRANSITION or f.state == BossFight.State.DOWN:
		feel.stretch(_idle)  # a scripted beat or a break: neither idle nor pressure, and it ends
		_idle = 0  # the stretch before it (idle stretches never join across a break)
		return
	gaps.step(f, r)
	crowd.step(f, r)
	feel.pick(f, ticks)
	if not calm:
		feel.stretch(_idle)
	_idle = _idle + 1 if calm else 0
	idle_total += 1 if calm else 0
	idle_longest = maxi(idle_longest, _idle)


## BossHook's `brain` block: the meter, plus the brain's own numbers under the flag.
func telemetry(brain: BossBrain) -> Dictionary:
	var out: Dictionary = brain.telemetry() if brain != null else {}
	out["on"] = brain != null
	out["ticks"] = ticks
	out["far_share"] = snappedf(float(far) / float(maxi(ticks, 1)), 0.001)
	out["idle_longest"] = idle_longest
	out["idle_share"] = snappedf(float(idle_total) / float(maxi(ticks, 1)), 0.001)
	if brain != null:
		out.merge(brain.respawn.back.telemetry())  # n39 unify: the phase a death gave back
	var gauge: Dictionary = feel.telemetry(_idle)
	if brain != null:  # the instant layer's latency rides the feel block (tools/bosses/feel.mjs)
		gauge.merge(brain.reactions.telemetry())
	gauge.merge(gaps.telemetry())
	gauge.merge(crowd.telemetry(ticks))
	out["feel"] = gauge
	return out
