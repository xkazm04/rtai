class_name TypeSparks
extends RefCounted
## n35 types T3: a hit reads its type on a robot. A resisted hit (TypeStagger.read -1: the type's
## k <= 0.5) draws a thin deflect ping, two short cream glints glancing off the near side; an
## effective one (k >= 1.5) a bigger bite spark, a cream starburst edged in ink with flung chips.
## Cream and ink only (colour law: no red, vermilion, amber or teal on a plain hit). Listens to
## CombatArena.wounded and kill_landed; FxView draws it on the print layer. View only, never read
## by the sim. Nothing with --damage-types off (TypeStagger.read is 0) or --feel=off.

const PING_TICKS: int = 7
const BITE_TICKS: int = 11
const PING_M: float = 0.4
const BITE_M: float = 1.0
## A victim sparks at most once per this many ticks (the gatling and the saw land every few).
const GAP_TICKS: int = 6
const KEEP: int = 16
const RAYS: int = 7
const PING_DEG: float = 55.0
## Where it draws: the hit's contact point (CombatArena.hit_at, where the robot's own sparks and
## oil spray) when it lies within HIT_AT_RADII of the body, else BODY_K radii from the body's
## centre toward Rivet. A point from the sim radius alone drew inside Rivet's figure.
const BODY_K: float = 0.25
const HIT_AT_RADII: float = 3.0

var arena: CombatArena
var enabled: bool = true
## (at.x, at.y, glance angle, tick) and the read (-1 ping, 1 bite) per spark, oldest first.
var marks: Array[Vector4] = []
var reads: Array[int] = []
var _last: Dictionary[int, int] = {}


static func attach(p_arena: CombatArena) -> TypeSparks:
	var s: TypeSparks = TypeSparks.new()
	s.arena = p_arena
	s.enabled = HitFeel.feel_flag() != "off"
	@warning_ignore("return_value_discarded")
	p_arena.wounded.connect(s.on_hit)
	@warning_ignore("return_value_discarded")
	p_arena.kill_landed.connect(
		func(v: Fighter, w: StringName, _d: Vector2, _a: Vector2, _k: StringName) -> void:
			s.on_hit(v, w)
	)
	return s


## One landed hit: records a ping or a bite; returns the read it drew (0 = none).
func on_hit(victim: Fighter, weapon: StringName) -> int:
	if not enabled or victim == null or victim == arena.rivet:
		return 0
	var read: int = TypeStagger.read(victim, weapon)
	if read == 0 or arena.tick - _last.get(victim.id, -GAP_TICKS) < GAP_TICKS:
		return 0
	_last[victim.id] = arena.tick
	var dir: Vector2 = victim.pos - arena.rivet.pos
	dir = dir.normalized() if dir.length() > 0.001 else -victim.facing
	var at: Vector2 = victim.pos - dir * victim.radius_m * BODY_K
	if arena.hit_at.distance_to(victim.pos) <= victim.radius_m * HIT_AT_RADII:
		at = arena.hit_at  # the contact point the robot's own sparks spray from
	marks.append(Vector4(at.x, at.y, (-dir).angle(), arena.tick))
	reads.append(read)
	if marks.size() > KEEP:
		marks.remove_at(0)
		reads.remove_at(0)
	return read


func draw(ci: CanvasItem, tick: int) -> void:
	for i: int in marks.size():
		var t: float = progress(i, tick)
		if t < 0.0:
			continue
		var m: Vector4 = marks[i]
		var at: Vector2 = Vector2(m.x, m.y)
		if reads[i] < 0:
			_ping(ci, at, m.z, t)
		else:
			_bite(ci, at, m.z, t)


## Mark `i`'s progress 0..1 at `tick` (the ping lasts PING_TICKS, the bite BITE_TICKS); -1 when
## it is not drawn (before its hit or after its life).
func progress(i: int, tick: int) -> float:
	var age: int = tick - int(marks[i].w)
	var life: int = PING_TICKS if reads[i] < 0 else BITE_TICKS
	if age < 0 or age >= life:
		return -1.0
	return float(age) / float(life)


## Two thin glints leaving the plate at +-PING_DEG off the way back to Rivet, running out.
func _ping(ci: CanvasItem, at: Vector2, back: float, t: float) -> void:
	var a: float = fade(t)
	var seg: Array[Vector2] = ping_segments(at, back, t)
	for i: int in range(0, seg.size(), 2):
		ci.draw_line(Ink.px(seg[i]), Ink.px(seg[i + 1]), Color(Ink.INK, a), 4.0, true)
		ci.draw_line(Ink.px(seg[i]), Ink.px(seg[i + 1]), Color(Ink.CREAM, a), 1.6, true)


## A starburst biting into the body, full on the hit frame and shrinking, with three chips flung.
func _bite(ci: CanvasItem, at: Vector2, back: float, t: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in bite_star(at, back, t):
		@warning_ignore("return_value_discarded")
		pts.push_back(Ink.px(p))
	var ring: PackedVector2Array = pts.duplicate()
	@warning_ignore("return_value_discarded")
	ring.push_back(pts[0])
	ci.draw_colored_polygon(pts, Color(Ink.CREAM, fade(t)))
	ci.draw_polyline(ring, Color(Ink.INK, 1.0 - t), 3.0, true)
	for chip: Vector2 in bite_chips(at, back, t):
		ci.draw_circle(Ink.px(chip), 3.5 * (1.0 - t), Color(Ink.INK, 1.0 - t))
		ci.draw_circle(Ink.px(chip), 2.0 * (1.0 - t), Color(Ink.CREAM, 1.0 - t))


## Opacity at progress `t` (0..1): stays opaque, then drops (a linear fade greys cream on ink).
static func fade(t: float) -> float:
	return 1.0 - t * t


## The ping's two glints in metres as [tail, head, tail, head] at progress `t`.
static func ping_segments(at: Vector2, back: float, t: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for side: float in [-1.0, 1.0]:
		var dir: Vector2 = Vector2.from_angle(back + side * deg_to_rad(PING_DEG))
		out.append(at + dir * PING_M * t)
		out.append(at + dir * PING_M * minf(1.0, 0.35 + t * 1.3))
	return out


## The bite's star outline in metres: RAYS long points (BITE_M / 2) between short ones (x 0.42).
static func bite_star(at: Vector2, back: float, t: float) -> PackedVector2Array:
	var r: float = BITE_M * 0.5 * (1.0 - 0.45 * t)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in RAYS * 2:
		var k: float = 1.0 if i % 2 == 0 else 0.42
		@warning_ignore("return_value_discarded")
		pts.push_back(at + Vector2.from_angle(back + TAU * i / (RAYS * 2)) * r * k)
	return pts


## The three chips flung back toward Rivet (-40, 0, +40 degrees), metres.
static func bite_chips(at: Vector2, back: float, t: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for c: int in 3:
		var dir: Vector2 = Vector2.from_angle(back + deg_to_rad(-40.0 + 40.0 * c))
		out.append(at + dir * BITE_M * (0.45 + 0.9 * t))
	return out
