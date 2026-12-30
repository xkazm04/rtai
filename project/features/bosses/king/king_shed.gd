class_name KingShed
extends RefCounted
## n45 (`--kings-men-n45`, render only): a man the worn car shakes off (KingBeats.RIDER_OFF) is
## flung off to his side and lies where he fell, then sinks away like any beaten guard. Shipped, he
## was gone from one frame to the next.


class Fall:
	var tick: int = 0
	var from: Vector2 = Vector2.ZERO
	var out: Vector2 = Vector2.ZERO


## Rider -> his fall.
var _falls: Dictionary[int, Fall] = {}


func has(i: int) -> bool:
	return _falls.has(i)


## Rider `i` leaves his place `at` (px) now, to the side `out` of the car.
func throw(i: int, now: int, at: Vector2, out: Vector2) -> void:
	var fall: Fall = Fall.new()
	fall.tick = now
	fall.from = at
	fall.out = out.normalized()
	_falls[i] = fall


## `steps` ticks of every fall; where one hit the street goes to `marks` (KingGroundFx).
func step(
	men: KingMenBody, rigs: Dictionary[int, CutRig], now: int, steps: int, marks: Array[Array]
) -> void:
	for i: int in _falls:
		var rig: CutRig = rigs.get(KingRigs.RIDER_ID + i)
		if rig == null or steps <= 0:
			continue
		var fall: Fall = _falls[i]
		var since: int = now - fall.tick
		if not rig.visible and since > KingMenBody.FLY:
			continue
		rig.visible = true
		men.fall(rig, since, fall.from, fall.out)
		if since >= KingMenBody.FLY and since - steps < KingMenBody.FLY:
			marks.append([&"drop", rig.position / BossView.INK_PX_PER_M, Vector2.ZERO])
