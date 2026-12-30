class_name RivetDust
extends Node2D
## n39 rivet (`--rivet-feel`): his boots on the ground. A hard stop or a reversal out of a run
## kicks short dust streaks from his soles the way he was going (the skid), a start out of
## standing kicks a smaller puff behind him. RivetSway reads the motion and calls kick(); the
## streaks slow, thin and fade in LIFE ticks. Render only, under the figures; cream and ink.

const LIFE: int = 14
const DUST: Color = Color("#d9cdb8")
const INK: Color = Color("#17131b")
## Streaks per kick at full strength, their first speed (px a tick) and the fan (radians).
const STREAKS: int = 6
const SPEED_PX: float = 5.0
const FAN: float = 0.9
const DRAG: float = 0.84


class Streak:
	extends RefCounted
	var at: Vector2
	var vel: Vector2
	var age: int = 0
	var size: float = 1.0


var arena: CombatArena
var _streaks: Array[Streak] = []
var _tick: int = -1


static func attach(layer: Node, p_arena: CombatArena, z: int) -> RivetDust:
	var dust: RivetDust = RivetDust.new()
	dust.arena = p_arena
	dust.z_index = z
	layer.add_child(dust)
	return dust


## Dust from `at` (ground m) thrown along `along` (ground axes), `strength` 0..1.
func kick(at: Vector2, along: Vector2, strength: float) -> void:
	if along.length_squared() < 0.0001 or strength <= 0.0:
		return
	var n: int = maxi(2, roundi(STREAKS * strength))
	Log.debug("rivet", "dust %.2f at %d" % [strength, arena.tick if arena != null else 0])
	for i: int in n:
		var s: Streak = Streak.new()
		var turn: float = FAN * (float(i) / float(n - 1) - 0.5)
		var dir: Vector2 = along.normalized().rotated(turn)
		s.vel = dir * SPEED_PX * (0.6 + 0.4 * strength) * (1.0 - 0.35 * absf(turn))
		s.at = at * SimConst.PX_PER_M + dir * 4.0
		s.size = 0.6 + 0.4 * strength
		_streaks.append(s)


func count() -> int:
	return _streaks.size()


func _process(_delta: float) -> void:
	var ticks: int = clampi(arena.tick - _tick, 0, 8) if _tick >= 0 else 0
	_tick = arena.tick
	for i: int in ticks:
		step()
	if ticks > 0:
		queue_redraw()


## One sim tick: every streak drifts, slows and ages out.
func step() -> void:
	for s: Streak in _streaks:
		s.at += s.vel
		s.vel *= DRAG
		s.age += 1
	_streaks = _streaks.filter(func(s: Streak) -> bool: return s.age < LIFE)


func _draw() -> void:
	for s: Streak in _streaks:
		var k: float = 1.0 - float(s.age) / LIFE
		var tail: Vector2 = s.at - s.vel * 2.2
		var head: float = (3.0 + 5.0 * (1.0 - k)) * s.size
		draw_circle(s.at, head + 1.2, Color(INK, 0.5 * k))
		draw_line(tail, s.at, Color(INK, 0.6 * k), 5.0 * s.size * k + 1.5)
		draw_line(tail, s.at, Color(DUST, 0.95 * k), 3.6 * s.size * k)
		draw_circle(s.at, head, Color(DUST, 0.85 * k))
