class_name HeldFrame
extends RefCounted
## n39 impact: the held frame has ONE owner. A contact row with stop_ticks asks for it; the
## camera's answer (kick, shake, stop) goes through FeelCam, then the hold is topped up to the
## row's stop_ticks past the camera's own cooldown and caps: an earned beat is rare by design and
## its reward must be felt. Rules, all view side (SimClock.hold is wall time; no tick changes):
## - two held contacts within OWNER_TICKS (a perfect parry whose doubled stance cost also breaks
##   him, a break and the finisher on it): the longer stop keeps the frame, the other is dropped
##   whole (one flare, one set of focus lines, one stack of cues);
## - a row's stop_gap_ticks refuses the top-up inside so many ticks of the last one (the street:
##   three cops feed parries faster than a boss), the camera's own short stop still plays;
## - another lane's stop asked on the same tick (a car crash, a soul's stomp) is not added:
##   the clock keeps the longer hold.

const OWNER_TICKS: int = 3
const NEVER: int = -1000000

## The burst that owns the frame, and the tick it took it.
var owner: ClashBurst = null
var tick: int = NEVER
## The last topped-up hold (tick), and how many were given and refused (evidence).
var top_tick: int = NEVER
var topped: int = 0
var refused: int = 0


## False: a heavier held contact already owns this frame and `row` is dropped. When `row` is
## the heavier one the old owner is taken out of `bursts`.
func owns(row: ImpactTable.Row, now: int, bursts: Array[ClashBurst]) -> bool:
	if row.stop_ticks <= 0 or owner == null or now - tick > OWNER_TICKS:
		return true
	if row.stop_ticks <= owner.row.stop_ticks:
		refused += 1
		return false
	bursts.erase(owner)
	return true


## `burst` (just landed) takes the frame when its row holds one.
func take(burst: ClashBurst, now: int) -> void:
	if burst.row.stop_ticks > 0:
		owner = burst
		tick = now


## The camera's answer for `row`, then the hold topped up. Returns the ticks topped up (0: none).
func feel(c: FeelCam, row: ImpactTable.Row, dir: Vector2, now: int) -> int:
	if c == null or row.feel_class == &"":
		return 0
	@warning_ignore("return_value_discarded")
	c.hit(&"", row.feel_class, dir, false, now)
	if not c.feel.enabled or c.reduced_motion or c.clock == null or row.stop_ticks <= 0:
		return 0
	if now - top_tick < row.stop_gap:
		return 0
	top_tick = now
	topped += 1
	c.clock.hold(row.stop_ticks * SimClock.TICK_DT)
	return row.stop_ticks
