class_name TypeSparks
extends RefCounted
## n35 types T3: a hit reads its type on a robot. A resisted hit (TypeStagger.read -1: the type's
## k <= 0.5) draws a thin deflect ping, two short cream glints glancing off the near side; an
## effective one (k >= 1.5) a bigger bite spark, a cream starburst edged in ink with flung chips.
## Cream and ink only (colour law: no red, vermilion, amber or teal on a plain hit). Listens to
## CombatArena.wounded and kill_landed; FxView draws it on the print layer. View only, never read
## by the sim. Nothing with --damage-types off (TypeStagger.read is 0) or --feel=off.
## n35 types2 Y1: with `body` set (FxView) and --spark-body on, it draws on the robot as drawn
## (SparkBody: the card's chest, toward Rivet) and grows with the drawn figure, so it reads at 32.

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
## On the drawn body: the figure height that draws at BODY_BITE / BODY_PING x the base size.
const FIGURE_REF_M: float = 2.0
const BODY_BITE: float = 1.3
const BODY_PING: float = 1.9

var arena: CombatArena
var enabled: bool = true
## Where the robot is drawn (null: the contact point, the n35 T3 before).
var body: SparkBody = null
## (at.x, at.y, glance angle, tick) and the read (-1 ping, 1 bite) per spark, oldest first.
var marks: Array[Vector4] = []
var reads: Array[int] = []
## The size of each spark (1 = PING_M / BITE_M and the base line widths).
var sizes: Array[float] = []
var _struck: Array[Fighter] = []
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
	var size: float = 1.0
	var drawn: Vector3 = locate(victim)
	if drawn.z > 0.0:
		at = Vector2(drawn.x, drawn.y)
		size = (BODY_BITE if read > 0 else BODY_PING) * drawn.z / FIGURE_REF_M
	marks.append(Vector4(at.x, at.y, (-dir).angle(), arena.tick))
	reads.append(read)
	sizes.append(size)
	_struck.append(victim)
	if marks.size() > KEEP:
		marks.remove_at(0)
		reads.remove_at(0)
		sizes.remove_at(0)
		_struck.remove_at(0)
	return read


## A live contact can shove the chassis metres before its next draw. Seat the
## first three spark frames on that drawing, then let the chips leave that point.
func follow_plate(i: int, tick: int) -> void:
	var age: int = tick - int(marks[i].w)
	if age < 0 or age > 2 or not RobotHitAnswer.enabled() or not SparkBody.on():
		return
	var h: Fighter = _struck[i]
	if body == null or not h.alive():
		return
	var plate: Vector3 = body.plate(h)
	if plate.z <= 0.0:
		return
	marks[i].x = plate.x
	marks[i].y = plate.y
	sizes[i] = clampf(plate.z / FIGURE_REF_M, 0.65, 1.15)


## The drawn chest of `victim` (SparkBody), z = 0 when off or nothing is drawn for it.
func locate(victim: Fighter) -> Vector3:
	if body == null or not SparkBody.on():
		return Vector3.ZERO
	return body.locate(victim, arena.rivet.pos)


func draw(ci: CanvasItem, tick: int) -> void:
	ImpactFx.ensure(ci, arena, Ink.PX_PER_M)  # n39 impact (--impact): its layer, mounted once
	for i: int in marks.size():
		var t: float = progress(i, tick)
		if t < 0.0:
			continue
		follow_plate(i, tick)
		var m: Vector4 = marks[i]
		var at: Vector2 = Vector2(m.x, m.y)
		if reads[i] < 0:
			_ping(ci, at, m.z, t, sizes[i])
		else:
			_bite(ci, at, m.z, t, sizes[i])


## Mark `i`'s progress 0..1 at `tick` (the ping lasts PING_TICKS, the bite BITE_TICKS); -1 when
## it is not drawn (before its hit or after its life).
func progress(i: int, tick: int) -> float:
	var age: int = tick - int(marks[i].w)
	var life: int = PING_TICKS if reads[i] < 0 else BITE_TICKS
	if age < 0 or age >= life:
		return -1.0
	return float(age) / float(life)


## Two thin glints leaving the plate at +-PING_DEG off the way back to Rivet, running out.
func _ping(ci: CanvasItem, at: Vector2, back: float, t: float, k: float) -> void:
	var a: float = fade(t)
	var seg: Array[Vector2] = ping_segments(at, back, t, k)
	for i: int in range(0, seg.size(), 2):
		ci.draw_line(Ink.px(seg[i]), Ink.px(seg[i + 1]), Color(Ink.INK, a), 4.0 * k, true)
		ci.draw_line(Ink.px(seg[i]), Ink.px(seg[i + 1]), Color(Ink.CREAM, a), 1.6 * k, true)


## A starburst biting into the body, full on the hit frame and shrinking, with three chips flung.
func _bite(ci: CanvasItem, at: Vector2, back: float, t: float, k: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in bite_star(at, back, t, k):
		@warning_ignore("return_value_discarded")
		pts.push_back(Ink.px(p))
	var ring: PackedVector2Array = pts.duplicate()
	@warning_ignore("return_value_discarded")
	ring.push_back(pts[0])
	ci.draw_colored_polygon(pts, Color(Ink.CREAM, fade(t)))
	ci.draw_polyline(ring, Color(Ink.INK, 1.0 - t), 3.0 * k, true)
	for chip: Vector2 in bite_chips(at, back, t, k):
		ci.draw_circle(Ink.px(chip), 3.5 * k * (1.0 - t), Color(Ink.INK, 1.0 - t))
		ci.draw_circle(Ink.px(chip), 2.0 * k * (1.0 - t), Color(Ink.CREAM, 1.0 - t))


## Opacity at progress `t` (0..1): stays opaque, then drops (a linear fade greys cream on ink).
static func fade(t: float) -> float:
	return 1.0 - t * t


## The ping's two glints in metres as [tail, head, tail, head] at progress `t`, size `k`.
static func ping_segments(at: Vector2, back: float, t: float, k: float = 1.0) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for side: float in [-1.0, 1.0]:
		var dir: Vector2 = Vector2.from_angle(back + side * deg_to_rad(PING_DEG))
		out.append(at + dir * PING_M * k * t)
		out.append(at + dir * PING_M * k * minf(1.0, 0.35 + t * 1.3))
	return out


## The bite's star outline in metres: RAYS long points (BITE_M / 2) between short ones (x 0.42).
static func bite_star(at: Vector2, back: float, t: float, k: float = 1.0) -> PackedVector2Array:
	var r: float = BITE_M * k * 0.5 * (1.0 - 0.45 * t)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in RAYS * 2:
		var ray: float = 1.0 if i % 2 == 0 else 0.42
		@warning_ignore("return_value_discarded")
		pts.push_back(at + Vector2.from_angle(back + TAU * i / (RAYS * 2)) * r * ray)
	return pts


## The three chips flung back toward Rivet (-40, 0, +40 degrees), metres.
static func bite_chips(at: Vector2, back: float, t: float, k: float = 1.0) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for c: int in 3:
		var dir: Vector2 = Vector2.from_angle(back + deg_to_rad(-40.0 + 40.0 * c))
		out.append(at + dir * BITE_M * k * (0.45 + 0.9 * t))
	return out
