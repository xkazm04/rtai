class_name StreetAlarm
extends RefCounted
## One place's nerve (n43 street): CALM until news of a bang reaches it (the news travels outward
## at `news_mps`), FLEE while people bolt, SHUT until it has been quiet for a while, PEEK while a
## shutter lifts a third and a face looks out, then CALM again. A bang at any point starts it
## over. Integrated a tick at a time, so shutters never jump. Draw only.

enum Phase { CALM, FLEE, SHUT, PEEK }

var phase: Phase = Phase.CALM
## Tick the phase began.
var since: int = 0
## The last bang this place heard, and where (world px).
var last: int = -1
var from: Vector2 = Vector2.ZERO
## How far the shutters are down, 0 open .. 1 shut.
var shut: float = 0.0
## Ticks the slats still shake (they just landed, or a bang went off close by).
var rattle: int = 0
var _due: int = -1
var _speed: float = 0.0
var _salt: float
var _t: StreetLifeTable


func _init(table: StreetLifeTable, salt: float) -> void:
	_t = table
	_salt = salt


## A bang at `at` (world px), `dist_m` from the place.
func hear(tick: int, at: Vector2, dist_m: float) -> void:
	last = tick
	from = at
	if dist_m < 9.0 and shut >= 1.0:
		rattle = maxi(rattle, 5)
	if (phase == Phase.CALM or phase == Phase.PEEK) and _due < 0:
		var news_mps: float = maxf(_t.num(&"news_mps"), 1.0)
		_due = tick + roundi((dist_m / news_mps + 0.12 * _salt) * SimClock.TICK_RATE)


## The fight is still on in front of the place: the quiet has not begun.
func hold(tick: int) -> void:
	if phase != Phase.CALM or _due >= 0:
		last = tick


func calm() -> bool:
	return phase == Phase.CALM


func age(tick: int) -> int:
	return tick - since


func step(tick: int) -> void:
	if _due >= 0 and tick >= _due:
		_due = -1
		_enter(Phase.FLEE, tick)
	match phase:
		Phase.FLEE:
			if age(tick) > _t.ticks(&"shut_after_s") + roundi(24.0 * _salt):
				_enter(Phase.SHUT, tick)
		Phase.SHUT:
			var wait: float = _t.num(&"quiet_s") + _t.num(&"stagger_s") * _salt
			if tick - last > roundi(wait * SimClock.TICK_RATE):
				_enter(Phase.PEEK, tick)
		Phase.PEEK:
			if age(tick) > _t.ticks(&"peek_s") + roundi(50.0 * _salt):
				_enter(Phase.CALM, tick)
	_shutter()


func _enter(to: Phase, tick: int) -> void:
	phase = to
	since = tick


## Falls under its own weight and lands with a shake; goes up hand over hand.
func _shutter() -> void:
	rattle = maxi(rattle - 1, 0)
	var goal: float = 0.0
	match phase:
		Phase.SHUT:
			goal = 1.0
		Phase.PEEK:
			goal = 1.0 - _t.num(&"peek_open")
		Phase.FLEE:
			goal = shut
	if shut < goal:
		_speed += 2.0 / pow(maxf(_t.ticks(&"shut_s"), 1.0), 2.0)
		shut = minf(shut + _speed, 1.0)
		if shut >= 1.0:
			rattle = 14
			_speed = 0.0
	elif shut > goal:
		_speed = 0.0
		shut = maxf(shut - 1.0 / maxf(_t.ticks(&"lift_s"), 1.0), goal)
