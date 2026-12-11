class_name ServoStill
extends RefCounted
## Telemetry only (n38, gap 2; never hashed, never read by the fight): how much of the close fight
## Servo stands still, by what he is doing. A tick counts when Rivet is inside REACH_M of his
## centre; it is still when his body moved under STILL_M in it (a turn on the spot is still).
## The stage is the one he was in through that tick: idle (between blows), tell, blow, punish
## (the recovery). ServoMoves.tick steps it first thing each tick, so it reads the tick before.

const REACH_M: float = 4.5
## 0.3 m/s: under this he is standing.
const STILL_M: float = 0.005
const STAGES: Array[StringName] = [&"idle", &"tell", &"blow", &"punish"]

var near: Dictionary[StringName, int] = {}
var still: Dictionary[StringName, int] = {}
var _at: Vector2 = Vector2.INF
var _stage: StringName = &""
var _close: bool = false


## Every tick, before anything moves him: scores the tick before, then notes this one.
func step(f: BossFight, target: Vector2) -> void:
	if _at != Vector2.INF and _close and _stage != &"":
		near[_stage] = near.get(_stage, 0) + 1
		if f.body.pos.distance_to(_at) < STILL_M:
			still[_stage] = still.get(_stage, 0) + 1
	_at = f.body.pos
	_stage = stage_of(f)
	_close = f.body.pos.distance_to(target) <= REACH_M


static func stage_of(f: BossFight) -> StringName:
	match f.state:
		BossFight.State.IDLE:
			return &"idle" if f.dazed <= 0 else &""
		BossFight.State.WINDUP:
			return &"tell"
		BossFight.State.ACTIVE:
			return &"blow"
		BossFight.State.RECOVER:
			return &"punish"
	return &""


## {stage: [ticks close in, share of them still]} (ServoMoves.telemetry).
func telemetry() -> Dictionary:
	var out: Dictionary = {}
	for s: StringName in STAGES:
		var n: int = near.get(s, 0)
		var calm: int = still.get(s, 0)
		out[String(s)] = [n, snappedf(float(calm) / float(maxi(n, 1)), 0.001)]
	return out
