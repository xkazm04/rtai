class_name KrumpFloor
extends RefCounted
## What Krump's body leaves on the ground (KrumpBodyView's helper; render only, n37 grounding):
## the contact shadow under his feet (it stays on the floor and shrinks when he lifts), a puff of
## dust and a fading sole mark at each footfall, a ring of dust where a jet dash, hop or lunge
## takes off and lands, the skid streaks behind a landing, and the suit's jets (amber: fire).
## Dust and marks are paper cream and ink: no danger colour is spent on them.

const PX: float = BossView.INK_PX_PER_M
const INK: Color = BossView.INK_INK
const DUST: Color = Color("#cfc6b4")
## Fire (the colour law's amber, Ink.AMBER): the suit's jets.
const AMBER: Color = Color("#edab42")
const SHADOW: Color = Color(0.09, 0.075, 0.106, 0.34)
## The floor is seen from above at an angle: a circle on it is drawn this flat.
const FLAT: float = 0.6
## Frames a dust puff and a sole mark live.
const PUFF_FRAMES: int = 22
const MARK_FRAMES: int = 150
const MOST: int = 48
## A body this wide or wider (m) leaves a sole mark at each footfall.
const SOLE_M: float = 2.0


class Mark:
	extends RefCounted
	var kind: KrumpGait.Event = KrumpGait.Event.FOOT
	var at: Vector2 = Vector2.ZERO
	var heading: Vector2 = Vector2.RIGHT
	## The body's width (m) and the mark's age (frames).
	var size: float = 1.0
	var age: int = 0


var _marks: Array[Mark] = []


## A footfall, take-off or landing of a body `size` metres across, travelling along `heading`.
func add(kind: KrumpGait.Event, at: Vector2, heading: Vector2, size: float) -> void:
	var m: Mark = Mark.new()
	m.kind = kind
	m.at = at
	m.heading = heading
	m.size = size
	_marks.append(m)
	if _marks.size() > MOST:
		_marks.pop_front()


## One frame older; the spent ones go.
func age() -> void:
	for m: Mark in _marks:
		m.age += 1
	_marks = _marks.filter(func(m: Mark) -> bool: return m.age < MARK_FRAMES)


func draw(ci: CanvasItem) -> void:
	for m: Mark in _marks:
		var at: Vector2 = BossView.ink_px(m.at)
		var r: float = m.size * PX
		var old: float = float(m.age) / float(MARK_FRAMES)
		var puff: float = float(m.age) / float(PUFF_FRAMES)
		if m.kind == KrumpGait.Event.FOOT:
			if m.size >= SOLE_M:  # only a heavy body leaves its sole on the floor
				_ellipse(ci, at, r * 0.25, Color(INK, 0.2 * (1.0 - old)))
			if puff < 1.0:
				_ring(ci, at, r * (0.25 + 0.4 * puff), Color(DUST, 0.55 * (1.0 - puff)), 3.0)
		elif puff < 1.0:
			_burst(ci, at, r, puff, m.heading)
		if m.kind == KrumpGait.Event.LAND:
			_skid(ci, at, r, m.heading, 1.0 - old)


## The contact shadow of a body of radius `r` (m) whose feet stand at `at`; `lift` 0..1 in the air.
func shadow(ci: CanvasItem, at: Vector2, r: float, lift: float) -> void:
	var c: Vector2 = BossView.ink_px(at)
	var k: float = 1.0 - 0.3 * lift
	_ellipse(ci, c, r * PX * 1.15 * k, Color(SHADOW, SHADOW.a * (1.0 - 0.45 * lift)))
	_ellipse(ci, c, r * PX * 0.75 * k, Color(SHADOW, SHADOW.a * 0.6 * (1.0 - 0.45 * lift)))


## The suit's jets: two flickering amber cones from the pack on his back (`at`, m, as drawn),
## blown down and away from his path; `r` = his radius (m).
func jets(ci: CanvasItem, at: Vector2, heading: Vector2, r: float, tick: int) -> void:
	var blow: Vector2 = (Vector2(-heading.x, -heading.y * FLAT) + Vector2(0.0, 0.8)).normalized()
	for k: int in [-1, 1]:
		var root: Vector2 = BossView.ink_px(at) + Vector2(r * PX * 0.95 * float(k), 0.0)
		var len: float = r * PX * (1.7 if (tick + k) % 4 < 2 else 1.25)
		var w: Vector2 = blow.orthogonal() * r * PX * 0.26
		ci.draw_colored_polygon(PackedVector2Array([root - w, root + w, root + blow * len]), AMBER)
		var core: PackedVector2Array = PackedVector2Array(
			[root - w * 0.45, root + w * 0.45, root + blow * len * 0.55]
		)
		ci.draw_colored_polygon(core, BossView.INK_CREAM)


## The jets' light on the floor under him.
func wash(ci: CanvasItem, at: Vector2, r: float, lift: float) -> void:
	_ellipse(ci, BossView.ink_px(at), r * PX * 1.5, Color(AMBER, 0.22 * lift))


func _ellipse(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	ci.draw_set_transform(c, 0.0, Vector2(1.0, FLAT))
	ci.draw_circle(Vector2.ZERO, r, col)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _ring(ci: CanvasItem, c: Vector2, r: float, col: Color, w: float) -> void:
	ci.draw_set_transform(c, 0.0, Vector2(1.0, FLAT))
	ci.draw_arc(Vector2.ZERO, r, 0.0, TAU, 24, col, w)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Take-off and landing: a ring that opens and six puffs thrown out, most of them along the path.
func _burst(ci: CanvasItem, at: Vector2, r: float, k: float, heading: Vector2) -> void:
	var fade: float = 1.0 - k
	_ring(ci, at, r * (0.5 + 0.9 * k), Color(DUST, 0.7 * fade), 2.0 + 4.0 * fade)
	for i: int in 6:
		var dir: Vector2 = Vector2.from_angle(TAU * float(i) / 6.0 + 0.4) + heading * 0.6
		var p: Vector2 = at + Vector2(dir.x, dir.y * FLAT) * r * (0.5 + 0.9 * k)
		ci.draw_circle(
			p + Vector2(0.0, -r * 0.25 * k), r * 0.2 * (0.6 + k), Color(DUST, 0.6 * fade)
		)


## The two streaks a landing drags along the path it came down.
func _skid(ci: CanvasItem, at: Vector2, r: float, heading: Vector2, fade: float) -> void:
	var side: Vector2 = heading.orthogonal() * r * 0.4
	for k: int in [-1, 1]:
		var a: Vector2 = at + side * float(k)
		ci.draw_line(a - heading * r * 1.1, a, Color(INK, 0.28 * fade), maxf(r * 0.16, 2.0))
