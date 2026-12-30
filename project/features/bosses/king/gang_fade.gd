class_name GangFade
extends RefCounted
## A downed guard lies LINGER_S, then inks out and sinks into its oil over FADE_S (the arena's
## CorpseFade look: never alpha, the part print discards it), then leaves the floor.

const LINGER_S: float = 6.0
const FADE_S: float = 1.5

var _down_at: Dictionary[int, int] = {}


func step(rig: CutRig, f: BossFight, now: int) -> void:
	if f.state != BossFight.State.DEFEATED:
		return
	var at: int = _down_at.get(f.body.id, -1)
	if at < 0:
		_down_at[f.body.id] = now
		return
	sink(rig, now - at)


## `since` ticks on the ground.
static func sink(rig: CutRig, since: int) -> void:
	var k: float = (float(since) * SimClock.TICK_DT - LINGER_S) / FADE_S
	if k <= 0.0:
		return
	rig.visible = k < 1.0
	rig.modulate = Color.WHITE.lerp(BossView.INK_INK, clampf(k, 0.0, 1.0))
	rig.scale = Vector2.ONE * CutRig.SC * rig.plan.size_k * lerpf(1.0, 0.45, clampf(k, 0.0, 1.0))
