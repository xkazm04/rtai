class_name KronkSteps
extends RefCounted
## What Kronk's feet leave on the yard (render only): each footfall is a dent mark that fades
## over MARK_TICKS, a ring of dust thrown out for DUST_TICKS and a short shock line. Ink and
## paper-dust only (colour law: no vermilion here, that is the tells'). Positions in metres,
## ages in sim ticks.

const MARK_TICKS: int = 420
const DUST_TICKS: int = 34
const RING_TICKS: int = 12
const KEEP: int = 28
const PUFFS: int = 7
## A footfall's weight (1 = a walking step; a landing or a stomp is heavier).
const HEAVY: float = 1.8

## x, y (m), the tick it fell, its weight.
var _falls: Array[Vector4] = []


func add(at: Vector2, tick: int, weight: float = 1.0) -> void:
	_falls.append(Vector4(at.x, at.y, tick, weight))
	if _falls.size() > KEEP:
		_falls.remove_at(0)


func count() -> int:
	return _falls.size()


## The tick and weight of the newest footfall (-1 when none).
func last() -> Vector2:
	if _falls.is_empty():
		return Vector2(-1.0, 0.0)
	var f: Vector4 = _falls[-1]
	return Vector2(f.z, f.w)


func draw(ci: CanvasItem, now: int, px_per_m: float, ink: Color, dust: Color) -> void:
	for f: Vector4 in _falls:
		var age: int = now - int(f.z)
		if age < 0 or age > MARK_TICKS:
			continue
		var at: Vector2 = Vector2(f.x, f.y) * px_per_m
		var w: float = f.w
		var fade: float = 1.0 - float(age) / float(MARK_TICKS)
		ci.draw_set_transform(at, 0.0, Vector2(1.0, 0.62))
		ci.draw_circle(Vector2.ZERO, 0.62 * w * px_per_m, Color(ink, 0.3 * fade))
		ci.draw_arc(Vector2.ZERO, 0.7 * w * px_per_m, 0.0, TAU, 20, Color(ink, 0.45 * fade), 2.0)
		if age <= RING_TICKS:
			var rk: float = float(age) / float(RING_TICKS)
			var r: float = lerpf(0.7, 2.1, sqrt(rk)) * w * px_per_m
			ci.draw_arc(Vector2.ZERO, r, 0.0, TAU, 28, Color(ink, 0.5 * (1.0 - rk)), 3.0)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if age <= DUST_TICKS:
			_dust(ci, at, float(age) / float(DUST_TICKS), w * px_per_m, dust)


static func _dust(ci: CanvasItem, at: Vector2, k: float, scale: float, dust: Color) -> void:
	for i: int in PUFFS:
		var ang: float = TAU * (float(i) + 0.37 * float(i % 3)) / float(PUFFS)
		var out: float = lerpf(0.5, 1.7, 1.0 - pow(1.0 - k, 2.0)) * scale
		var c: Vector2 = at + Vector2(cos(ang), sin(ang) * 0.62) * out
		c.y -= 0.35 * scale * sin(k * PI)
		ci.draw_circle(c, lerpf(0.16, 0.42, k) * scale, Color(dust, 0.55 * (1.0 - k)))
