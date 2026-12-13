class_name RivetSway
extends RefCounted
## n39 rivet: his own weight in motion, for RivetBeats.drift: his acceleration over the tick, read
## from where the sim put him (RivetBeatsView steps it; render only).

## A step longer than this in one tick is a respawn or a warp, not motion (m).
const WARP_M: float = 1.0

var pos: Vector2 = Vector2.ZERO
var _step: Vector2 = Vector2.ZERO


func step(feel: RivetBeats, rivet: Fighter, ticks: int) -> void:
	var step_m: Vector2 = (rivet.pos - pos) / float(ticks)
	pos = rivet.pos
	if step_m.length() > WARP_M:
		step_m = Vector2.ZERO
		_step = Vector2.ZERO
	var acc: Vector2 = (step_m - _step) / (SimClock.TICK_DT * SimClock.TICK_DT)
	_step = step_m
	var k: float = ViewMode.shared().ground_k()
	for i: int in ticks:
		feel.drift(Vector2(acc.x, acc.y * k))
