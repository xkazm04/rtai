extends RefCounted
## Recovery of the brass key arms the remote train releases. Both the
## low spring and the high gold throw free exactly the same trapped crew.
## Keep this separate from freight stamps, which pay out for a physical landing.

const OPEN := 0
const MIDDLE := 12
const END := 26
const LAST_TRAIN := 30
const LAST_PRESS := 33
const CUT_DELAY := 42

var start := -1
var blast := -1
var breach := -1
var breached := -1
var key := -1
var relay := -1
var first := -1
var saved: Dictionary[int,int] = {}
var pursuit: Dictionary[int,int] = {}
var remote: int
var rescue_tick := -1
var remote_tick := -1


func advance(f: YardRunner) -> void:
	if f.respawn > 0:
		return
	if start < 0 and f.p.x > 184.:
		start = f.tick
	if blast < 0 and start >= 0 and (f.p.x > 256. or f.tick - start > 19):
		blast = f.tick
	if first < 0 and f.line.enabled and f.line.at == OPEN:
		first = f.tick
	if key < 0 and absf(f.p.x - pickup(f).x) <= 85. and f.p.y <= f.map.at(1).origin.y + 16.:
		key = f.tick
	if f.coins.last_stamp == f.tick:
		_pull(f.tick, f.coins.sealed[-1], false)
	if f.line.release == f.tick and key >= 0:
		var deck := f.map.at(f.line.at)
		if deck.link == YardPier.Link.FORK:
			_pull(f.tick, deck.id, true)
	for id: int in [MIDDLE, END]:
		if not pursuit.has(id) and f.p.x >= f.map.at(id).origin.x - 267.:
			pursuit[id] = f.tick
	if f.latest in [MIDDLE, END] and f.latest > breached and f.floor_id == f.latest:
		breached = f.latest
		breach = f.tick


## The last train's welder takes a service lift to the overhead breaker.
## Arm on a position crossing, so waiting at a previous pier cannot spend it.
func signal_breaker(f: YardRunner) -> void:
	if relay >= 0 or not saved.has(LAST_TRAIN) or f.respawn > 0:
		return
	if f.map.at(LAST_PRESS).press() - f.p.x <= 827.:
		relay = f.tick


func isolated(id: int, tick: int) -> bool:
	return id == LAST_PRESS and relay >= 0 and tick >= relay + CUT_DELAY


func count() -> int:
	return int(first >= 0) + saved.size()


func pickup(f: YardRunner) -> Vector2:
	return f.map.at(1).origin + Vector2(286., -19.)


func _pull(tick: int, id: int, high: bool) -> void:
	if saved.has(id):
		return
	saved[id] = tick
	rescue_tick = tick
	if high:
		remote_tick = tick
		remote += 1
