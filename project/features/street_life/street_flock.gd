class_name StreetFlock
extends RefCounted
## A few pigeons on a pavement (n43 street): they peck about, go up all at once when a shot is
## heard or somebody walks into them, and come down again when it has been quiet for a while.
## The first thing to move when a fight starts. World px; deterministic by place and tick.

enum State { DOWN, UP, AWAY, LANDING }

const PX: float = SimConst.PX_PER_M
const SCARE_M: float = 2.2
const UP_TICKS: int = 150
const LAND_TICKS: int = 80
const WAIT_TICKS: int = 260
const HOP_TICKS: int = 46


class Bird:
	extends RefCounted
	var salt: float
	var pos: Vector2
	## Height over the ground, px.
	var z: float = 0.0
	var left: bool = false
	## 0..1 of a wing beat; below 0 with the wings folded.
	var beat: float = -1.0
	var peck: bool = false
	var shown: bool = true


var birds: Array[Bird] = []
var state: State = State.DOWN
var _spot: Vector2
var _key: int
var _since: int = 0
var _away: Vector2 = Vector2.RIGHT


func _init(spot: Vector2, key: int) -> void:
	_spot = spot
	_key = key
	for i: int in 4 + int(StreetEnv.unit(key, 70) * 5.0):
		var b: Bird = Bird.new()
		b.salt = StreetEnv.unit(key + i * 53, 71)
		b.pos = _ground(b, i, 0)
		birds.append(b)


func step(env: StreetEnv, alarm: StreetAlarm) -> void:
	var age: int = env.tick - _since
	match state:
		State.DOWN:
			var walked: bool = (
				env.rivet != StreetEnv.NOWHERE and env.rivet.distance_to(_spot) < SCARE_M * PX
			)
			if not alarm.calm() or walked:
				var from: Vector2 = alarm.from if not alarm.calm() else env.rivet
				_away = Vector2(1.0 if _spot.x >= from.x else -1.0, -0.55)
				_enter(State.UP, env.tick)
		State.UP:
			if age > UP_TICKS:
				_enter(State.AWAY, env.tick)
		State.AWAY:
			if alarm.calm() and age > WAIT_TICKS and env.rain < 0.3:
				_enter(State.LANDING, env.tick)
		State.LANDING:
			if age > LAND_TICKS + 20:
				_enter(State.DOWN, env.tick)
	for i: int in birds.size():
		_pose(birds[i], i, env.tick)


func _enter(to: State, tick: int) -> void:
	state = to
	_since = tick


func _pose(b: Bird, i: int, tick: int) -> void:
	var t: float = (tick - _since) / 60.0 - b.salt * 0.22
	b.shown = state != State.AWAY
	b.beat = -1.0
	match state:
		State.DOWN:
			b.z = 0.0
			b.pos = _ground(b, i, tick)
			var hop: int = (tick + int(b.salt * 400.0)) / HOP_TICKS
			b.peck = StreetEnv.unit(_key + hop * 7 + i, 72) < 0.6 and tick % 14 < 8
			b.left = StreetEnv.unit(_key + hop * 5 + i, 73) < 0.5
		State.UP:
			if t > 0.0:
				_fly(b, i, t, tick)
		State.LANDING:
			var back: float = maxf((LAND_TICKS / 60.0) - maxf(t, 0.0), 0.0)
			if back > 0.0:
				_fly(b, i, back * 0.8, tick)
				b.left = not b.left
			else:
				b.z = 0.0


## `t` seconds along the way out: up first, then away, each on its own line.
func _fly(b: Bird, i: int, t: float, tick: int) -> void:
	var turn: float = (b.salt - 0.5) * 0.9
	var out: Vector2 = _away.rotated(turn) * (34.0 * t + 95.0 * t * t)
	b.pos = _ground(b, i, _since) + out
	b.z = 66.0 * t + 16.0 * t * t
	b.left = out.x < 0.0
	b.peck = false
	b.beat = fposmod(tick * 0.115 + b.salt, 1.0)


## Where bird i stands: a new spot every hop, reached in a third of a second.
func _ground(b: Bird, i: int, tick: int) -> Vector2:
	var at: int = tick + int(b.salt * 400.0)
	var hop: int = at / HOP_TICKS
	var k: float = clampf((at % HOP_TICKS) / 18.0, 0.0, 1.0)
	return _stand(i, hop - 1).lerp(_stand(i, hop), k)


func _stand(i: int, hop: int) -> Vector2:
	var k: int = _key + i * 131 + hop * 17
	var off: Vector2 = Vector2(StreetEnv.unit(k, 74) - 0.5, StreetEnv.unit(k, 75) - 0.5)
	var home: Vector2 = Vector2(
		StreetEnv.unit(_key + i, 76) - 0.5, StreetEnv.unit(_key + i, 77) - 0.5
	)
	return _spot + home * Vector2(64.0, 16.0) + off * Vector2(20.0, 8.0)


## On the ground, looking right, its feet at the item's origin.
static func draw_down(ci: CanvasItem, peck: bool, paper: Color, ink: Color, shade: Color) -> void:
	var head: Vector2 = Vector2(7.0, -1.5) if peck else Vector2(5.5, -9.0)
	var body: PackedVector2Array = [
		Vector2(-9.5, -3.5),
		Vector2(-2.0, -8.0),
		Vector2(4.5, -7.0),
		Vector2(4.5, -3.0),
		Vector2(0.0, -1.5),
		Vector2(-9.5, -3.5)
	]
	ci.draw_line(Vector2(0.5, -2.0), Vector2(0.5, 0.5), ink, 1.0)
	ci.draw_circle(head, 2.9, ink)
	ci.draw_circle(head, 1.8, paper)
	ci.draw_colored_polygon(body, paper)
	ci.draw_line(Vector2(-7.0, -3.8), Vector2(1.5, -5.0), shade, 1.8)
	ci.draw_polyline(body, ink, 1.0)


## On the wing, at its own place in the world.
static func draw_up(ci: CanvasItem, b: Bird, paper: Color, ink: Color, shade: Color) -> void:
	var way: float = -1.0 if b.left else 1.0
	ci.draw_set_transform(b.pos)
	ci.draw_line(Vector2(-4.0, 0.0), Vector2(4.0, 0.0), Color(ink, 0.35), 3.0)
	ci.draw_set_transform(b.pos - Vector2(0.0, b.z), 0.0, Vector2(way, 1.0))
	var lift: float = cos(b.beat * TAU) * 9.0
	for side: float in [-1.0, 1.0]:
		var tip: Vector2 = Vector2(-3.0 + side * 3.5, side * 3.0 - lift)
		var wing: PackedVector2Array = [Vector2(3.5, 0.0), tip * 1.25, Vector2(-4.0, 0.5)]
		var tint: Color = paper if side > 0.0 else shade
		# A triangle as it is: no cutting, no buffer of its own (n45).
		ci.draw_primitive(wing, PackedColorArray([tint, tint, tint]), PackedVector2Array())
		ci.draw_polyline(wing, ink, 1.4)
	ci.draw_line(Vector2(-6.0, 0.5), Vector2(6.0, -0.5), ink, 3.6)
	ci.draw_line(Vector2(-3.0, 0.4), Vector2(4.5, -0.4), shade, 1.6)
