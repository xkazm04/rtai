class_name RoomLamp
extends RefCounted
## n43 light: one light of a boss room (boss_rooms.json `lights`), as it stands and moves: nailed to
## the floor plan, swaying on its cable, sweeping like a searchlight, following a fighter with a
## lag, or carried by a parked car. Only arithmetic on ticks and positions: BossRoom holds the
## LightLayer handle and tells it where everyone is. Render only.

const TICK: float = SimClock.TICK_DT

var kind: StringName = &""
## Metres from the arena's centre; the start point of a light that follows.
var at: Vector2 = Vector2.ZERO
var heading: float = 0.0
## Whom it follows and whom it points at: &"boss", &"rivet", &"mid" (between them) or &"".
var follow: StringName = &""
var aim: StringName = &""
## The fastest a following light travels (m/s) and an aimed one turns (rad/s).
var speed: float = 6.0
var turn: float = 1.2
var sway_m: Vector2 = Vector2.ZERO
var sway_s: float = 4.0
var sweep: float = 0.0
var sweep_s: float = 6.0
## The parked car (boss row `parked` index) that carries it; -1 = none.
var car: int = -1
## It switches on this many ticks after its phase begins.
var after: int = 0
## What stands there and casts it: &"lamp", &"drum", &"flame" (on something already there) or &"",
## its foot this far from the light (m). RoomProps draws it.
var prop: StringName = &""
var prop_at: Vector2 = Vector2.ZERO
## On for the first half of every such period (an alarm); 0 = always on.
var blink_s: float = 0.0
## BossRoom's handle on the light layer (-1 = dark).
var handle: int = -1

var _pos: Vector2 = Vector2.INF
var _dir: float = 0.0
var _age: int = 0


static func of(row: Dictionary) -> RoomLamp:
	var l: RoomLamp = RoomLamp.new()
	l.kind = StringName(str(row["kind"]))
	l.at = _vec(row, "at")
	l.heading = deg_to_rad(_num(row, "deg", 0.0))
	l.follow = StringName(str(row.get("follow", "")))
	l.aim = StringName(str(row.get("aim", "")))
	l.speed = _num(row, "speed_mps", l.speed)
	l.turn = deg_to_rad(_num(row, "turn_dps", rad_to_deg(l.turn)))
	l.sway_m = _vec(row, "sway_m")
	l.sway_s = _num(row, "sway_s", l.sway_s)
	l.sweep = deg_to_rad(_num(row, "sweep_deg", 0.0))
	l.sweep_s = _num(row, "sweep_s", l.sweep_s)
	l.car = roundi(_num(row, "car", -1.0))
	l.after = roundi(_num(row, "after_s", 0.0) / TICK)
	l.blink_s = _num(row, "blink_s", 0.0)
	l.prop = StringName(str(row.get("prop", "")))
	l.prop_at = _vec(row, "prop_at")
	l._dir = l.heading
	return l


## Reduced motion: the lamp hangs still, points one way and never blinks.
func hold() -> void:
	sway_m = Vector2.ZERO
	sweep = 0.0
	blink_s = 0.0


## A light that stood here a phase ago goes on from where it was (the same follow light).
func take_over(from: RoomLamp) -> void:
	_pos = from._pos
	_dir = from._dir


## The light `ticks` later: `who` holds the followed points (m), `origin` the arena's centre.
func step(ticks: int, origin: Vector2, who: Dictionary[StringName, Vector2]) -> void:
	_age += ticks
	var rest: Vector2 = origin + at
	if follow != &"":
		if not _pos.is_finite():
			_pos = who[follow] + at
		_pos = _pos.move_toward(who[follow] + at, _pace(_pos.distance_to(who[follow] + at)) * ticks)
		rest = _pos
	_pos = rest
	if aim != &"":
		var want: float = (who[aim] - spot()).angle()
		var off: float = angle_difference(_dir, want)
		_dir += clampf(off * 0.12 * ticks, -turn * TICK * ticks, turn * TICK * ticks)
	else:
		_dir = heading + sweep * sin(TAU * _age * TICK / sweep_s)


## Eased: slower as it closes in, never faster than `speed`.
func _pace(gap: float) -> float:
	return minf(gap * 0.08, speed * TICK)


## Where it hangs now (m), its sway added.
func spot() -> Vector2:
	var a: float = TAU * _age * TICK / maxf(sway_s, 0.1)
	return _pos + Vector2(sway_m.x * sin(a), sway_m.y * sin(a * 0.73 + 1.0))


## True when it shines `since` ticks into its phase.
func lit(since: int) -> bool:
	if since < after:
		return false
	return blink_s <= 0.0 or fposmod((since - after) * TICK, blink_s) < blink_s * 0.5


## True for a light that is a fire.
func burns() -> bool:
	return prop == &"drum" or prop == &"flame"


func angle() -> float:
	return _dir


static func _num(row: Dictionary, key: String, otherwise: float) -> float:
	var v: float = row.get(key, otherwise)
	return v


static func _vec(row: Dictionary, key: String) -> Vector2:
	var a: Array = row.get(key, [0.0, 0.0])
	var x: float = a[0]
	var y: float = a[1]
	return Vector2(x, y)
