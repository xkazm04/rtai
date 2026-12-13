class_name ImpactMeter
extends RefCounted
## n39 impact: what the layer itself costs, measured where it runs (the frame-time guard rail).
## ImpactFx brackets its own _process and _draw; the sum per frame is the layer's CPU time: the
## work of landing contacts and the draw commands it hands the renderer. It does not see the
## GPU, but it is the same on a loaded machine and a quiet one, which a frame time is not.
## One log line when the layer leaves the tree (a take's log keeps it).

## Microseconds in the layer since it was mounted, the worst single frame, frames seen.
var us: int = 0
var worst: int = 0
var frames: int = 0
var _t0: int = 0
var _frame: int = 0


## The layer's _process opens a frame: the one before it is booked.
func frame() -> void:
	us += _frame
	worst = maxi(worst, _frame)
	frames += 1
	_frame = 0
	open()


func open() -> void:
	_t0 = Time.get_ticks_usec()


func close() -> void:
	_frame += Time.get_ticks_usec() - _t0


func mean_us() -> float:
	return float(us) / float(maxi(frames, 1))


## The evidence lines of a run: the contacts answered, the held frames, the wrecks, the cost.
func report(fx: ImpactFx) -> void:
	if fx.answered.is_empty():
		return
	Log.info("impact", "answered %s, holds %d" % [fx.answered, fx.frame.topped])
	var cues: Array = [fx.wrecks.booked, fx.sound.asked, fx.sound.refused]
	Log.info("impact", "wrecks %s, cues %d (%d refused)" % cues)
	var cost: Array = [mean_us(), worst, frames]
	Log.info("impact", "cost: mean %.1f us, worst %d us a frame over %d frames" % cost)
