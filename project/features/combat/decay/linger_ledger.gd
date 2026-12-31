class_name LingerLedger
extends DecayLedger
## n45 dead-linger: the dead as the picture keeps them (render only; the sim's DecayLedger runs on
## untouched beside it). A body whose old time is up goes when it lies `beyond_m` outside the
## picture. More than `cap` bodies: first the farthest that nobody sees goes; are all of them in
## the picture, the farthest, and of equals the oldest, fades out over fade_ticks (alpha() falls,
## nothing turns black or shrinks). A body whose time is not up never goes.

## A body this far outside the edge can still reach into the picture (m).
const EDGE_M: float = 2.5

var beyond_m: float = 20.0
## What the camera shows (m) and where Rivet is: CorpseLinger sets both before each step.
var picture: Rect2 = Rect2()
var near: Vector2 = Vector2.ZERO
var _at: Dictionary[int, Vector2] = {}
var _stepped: int = -1


static func keeping(
	clock: DecayLedger, keep: int, fade_s: float, p_beyond_m: float
) -> LingerLedger:
	var l: LingerLedger = LingerLedger.new()
	l.linger_ticks = clock.linger_ticks + clock.fade_ticks
	l.fade_ticks = maxi(1, roundi(fade_s / SimClock.TICK_DT))
	l.cap = maxi(1, keep)
	l.room = 0
	l.beyond_m = p_beyond_m
	return l


## Body `key` lies at `at` (m).
func place(key: int, at: Vector2) -> void:
	_at[key] = at


func step(tick: int) -> void:
	if tick == _stepped:
		return
	_stepped = tick
	_tick = tick
	released.clear()
	if not picture.has_area():
		return
	for i: int in range(_keys.size() - 1, -1, -1):
		var faded: bool = _fade_from[i] >= 0 and tick - _fade_from[i] >= fade_ticks
		if faded or (_due(i) and not picture.grow(beyond_m).has_point(_spot(i))):
			_release(i)
	_thin_out()
	peak = maxi(peak, _keys.size())


func _thin_out() -> void:
	var over: int = solid() - cap
	while over > 0:
		over -= 1
		var i: int = _farthest(false)
		if i >= 0:
			_release(i)
			continue
		i = _farthest(true)
		if i < 0:
			return
		_fade_from[i] = _tick
		early += 1


## The farthest body from Rivet whose time is up and that is not fading, in the picture or out of
## it; the keys lie oldest first, so of equals the oldest. -1 = none.
func _farthest(seen: bool) -> int:
	var out: int = -1
	var most: float = -1.0
	for i: int in _keys.size():
		if _fade_from[i] >= 0 or not _due(i) or picture.grow(EDGE_M).has_point(_spot(i)) != seen:
			continue
		var d: float = _spot(i).distance_to(near)
		if d > most:
			most = d
			out = i
	return out


func _due(i: int) -> bool:
	return _tick - _born[i] >= linger_ticks


func _spot(i: int) -> Vector2:
	return _at.get(_keys[i], near)


func _remove(i: int) -> void:
	@warning_ignore("return_value_discarded")
	_at.erase(_keys[i])
	super._remove(i)
