class_name ServoAnswer
extends RefCounted
## n38 gap 2, "the boss does not answer Rivet" (--boss-brain only; servo.json `duel.track` and
## `duel.pivot`; docs/bosses/servo.md section 10): his close tells follow Rivet until their lock
## (ServoTrack), and between blows a Rivet far off his facing is met by a burst pivot
## (ServoPivot). ServoStill measures what is left of his standing still (telemetry only).

var track: ServoTrack = ServoTrack.new()
var pivot: ServoPivot = ServoPivot.new()
var still: ServoStill = ServoStill.new()


static func from_row(duel: Dictionary) -> ServoAnswer:
	var a: ServoAnswer = ServoAnswer.new()
	a.track = ServoTrack.from_row(duel)
	a.pivot = ServoPivot.from_row(duel)
	return a


## Every tick, first in ServoDuel.step (before the lunge and the kit read the lock).
func step(f: BossFight, target: Vector2) -> void:
	still.step(f, target)
	track.step(f, target)


## Between blows close in (ServoDuel.stands): true while a pivot moves him.
func pivots(f: BossFight, read: BossRead) -> bool:
	return pivot.step(f, read)


## His answers and openings over the fight (ServoMoves.telemetry).
func telemetry(duel: ServoDuel) -> Dictionary:
	var out: Dictionary = track.telemetry()
	out["pivots"] = pivot.count
	out["reels"] = duel.stutter.reels
	out["breaths"] = duel.breath.count
	out["caught"] = duel.breath.caught
	out["still"] = still.telemetry()
	return out


func write_state(out: StreamPeerBuffer) -> void:
	pivot.write_state(out)
