class_name StanceMarks
extends Node2D
## Weekend lab --stance, drawn over the fight in screen px (CombatOverlays' layer). Tells: a ring
## that closes on the attacker and meets his body as the blow lands = parry it; a standing spiked
## star = it cannot be parried, get out. Two shapes, so a crowd reads without colour. A broken enemy
## stands in a pulsing bracket that shrinks as his break runs out. Render only.

const BAR_H: float = 3.0
const BAR_GAP: float = 3.0
## A parryable tell's ring starts this far outside the body (m) and closes onto it.
const FAR_M: float = 1.1
const SPIKES: int = 8
## Marks sit on the drawn body, this share of the way up: a crowd cannot hide whose they are.
const BODY_UP: float = 0.42
const BURST_TICKS: int = 14
const RING_TICKS: int = 18


## One short burst: where (m), when, how big (m), a wave (the finisher's ring) or a star.
class Burst:
	var at: Vector2
	var tick: int
	var size_m: float
	var wave: bool


var arena: CombatArena
var figures: FigureTop
var overlays: CombatOverlays
var _bursts: Array[Burst] = []
var _xf: Transform2D
## The drawn body a tell or a break belongs to (screen px); INF = draw on the ground at the point.
var _body: Vector2 = Vector2.INF


## Adds the marks to a fight's overlays; does nothing with --stance off.
static func mount(host: CombatOverlays) -> void:
	if not DuelParry.on(host.arena):
		return
	var m: StanceMarks = StanceMarks.new()
	m.overlays = host
	m.arena = host.arena
	m.figures = host.figures
	var tally: StanceTally = host.arena.duel.stance.tally
	@warning_ignore_start("return_value_discarded")
	tally.parried.connect(m._on_parried)
	tally.broke.connect(m._on_broke)
	tally.finished.connect(m._on_finished)
	tally.knocked.connect(m._on_knocked)
	@warning_ignore_restore("return_value_discarded")
	host.add_child(m)
	m.add_child(StanceSlump.over(host))


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	_xf = figures.world_xf()
	var book: StanceBook = arena.duel.stance
	for h: Fighter in arena.hostiles:
		if not h.alive() or StanceBreak.row_of(h) == null:
			continue
		var at: Vector4 = figures.locate(h)
		_body = Vector2(at.z, at.w).lerp(Vector2(at.x, at.y), BODY_UP)
		if book.broken(h.id):
			_broken(h, book, at)
			continue
		var tell: StanceTell = StanceTell.of(arena, h)
		if tell != null:
			_tell(h, tell)
		if book.share(h.id) < 1.0:
			_bar(h, book.share(h.id), at)
	_body = Vector2.INF
	_draw_bursts()


func _tell(h: Fighter, tell: StanceTell) -> void:
	var left: float = clampf(float(tell.left) / float(tell.total), 0.0, 1.0)
	if WarStomp.on() and tell.weapon == WarStomp.ID:  # n45: its raised leg says get out
		return
	if not tell.parryable:
		_star(h.pos, h.radius_m + 0.75, 0.74, DuelParry.UNPARRYABLE)
		return
	var ring: PackedVector2Array = _circle(h.pos, h.radius_m + 0.1 + FAR_M * left)
	var now: bool = tell.left <= StanceTable.shipped().window_ticks
	draw_polyline(ring, Ink.INK, 6.0 if now else 4.5, true)
	draw_polyline(ring, Ink.CREAM if now else Ink.VERMILION, 3.5 if now else 2.0, true)


func _broken(h: Fighter, book: StanceBook, at: Vector4) -> void:
	var row: StanceTable.Foe = StanceBreak.row_of(h)
	var left: float = float(book.down_left(h.id)) / float(row.broken_ticks)
	var near: bool = StanceFinish.pick(arena, arena.rivet.pos.direction_to(h.pos)) == h
	var beat: float = 0.5 + 0.5 * sin(arena.tick * 0.35)
	var r: float = h.radius_m + 0.28 + (0.12 * beat if near else 0.0)
	for quarter: int in 4:
		var mid: float = TAU * (quarter + 0.5) / 4.0
		var arc: PackedVector2Array = _arc(h.pos, r, mid - 0.62 * left, mid + 0.62 * left)
		draw_polyline(arc, Ink.INK, 7.0, true)
		draw_polyline(arc, Ink.CREAM, 4.0 if near else 2.0, true)
	if is_finite(at.x):  # two ink sparks turn over a slumped head
		for side: float in [0.0, PI]:
			var turn: float = arena.tick * 0.12 + side
			_spark(Vector2(at.x + cos(turn) * 13.0, at.y + 2.0 + sin(turn) * 4.0), 5.0)


func _bar(h: Fighter, share: float, at: Vector4) -> void:
	if not is_finite(at.x):
		return
	var hp: Rect2 = EnemyBars.rect_of(at, h.max_hp)
	var r: Rect2 = Rect2(hp.position + Vector2(0.0, hp.size.y + BAR_GAP), hp.size)
	r.size.y = BAR_H
	draw_rect(r.grow(1.5), Ink.INK, true)
	draw_rect(Rect2(r.position, Vector2(r.size.x * share, r.size.y)), Ink.CREAM, true)


func _draw_bursts() -> void:
	var now: int = arena.tick
	for i: int in range(_bursts.size() - 1, -1, -1):
		var b: Burst = _bursts[i]
		var t: float = float(now - b.tick) / float(RING_TICKS if b.wave else BURST_TICKS)
		if t >= 1.0 or t < 0.0 or HoldMarks.takes(arena, b):  # n43 claw: under a held man
			_bursts.remove_at(i)
		elif b.wave:
			var ring: PackedVector2Array = _circle(b.at, b.size_m * (1.0 - pow(1.0 - t, 3.0)))
			draw_polyline(ring, Color(Ink.INK, 1.0 - t), 9.0 * (1.0 - t) + 3.0, true)
			draw_polyline(ring, Color(Ink.CREAM, 1.0 - t * t), 6.0 * (1.0 - t) + 1.0, true)
		else:
			_star(b.at, b.size_m * (0.6 + 0.4 * t), 0.35, Color(Ink.CREAM, 1.0 - t * t))


## A spiked outline about `at` (m): `waist` is the inner radius as a share of the outer.
func _star(at: Vector2, r: float, waist: float, colour: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in SPIKES * 2 + 1:
		var k: float = 1.0 if i % 2 == 0 else waist
		@warning_ignore("return_value_discarded")
		pts.append(_px(at, Vector2.from_angle(TAU * i / (SPIKES * 2)) * r * k))
	draw_polyline(pts, Color(Ink.INK, colour.a), 7.0, true)
	draw_polyline(pts, colour, 4.0, true)


func _spark(at: Vector2, r: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 9:
		@warning_ignore("return_value_discarded")
		pts.append(at + Vector2.from_angle(TAU * i / 8.0) * (r if i % 2 == 0 else r * 0.35))
	draw_colored_polygon(pts.slice(0, 8), Ink.CREAM)
	draw_polyline(pts, Ink.INK, 1.5, true)


func _circle(at: Vector2, r: float) -> PackedVector2Array:
	return _arc(at, r, 0.0, TAU)


func _arc(at: Vector2, r: float, from: float, to: float) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 33:
		@warning_ignore("return_value_discarded")
		pts.append(_px(at, Vector2.from_angle(lerpf(from, to, i / 32.0)) * r))
	return pts


## `off` metres from the marked body's middle (upright), or from `at` on the ground.
func _px(at: Vector2, off: Vector2) -> Vector2:
	if _body.is_finite():
		return _body + off * SimConst.PX_PER_M * _xf.get_scale().x
	return _xf * ((at + off) * SimConst.PX_PER_M)


func _on_parried(foe: Fighter) -> void:
	var r: Fighter = arena.rivet
	_burst(r.pos + r.pos.direction_to(foe.pos) * (r.radius_m + 0.2), ImpactFlag.star(0.9), false)
	_feel(&"stance_parry", &"melee_heavy", foe.pos)


func _on_broke(foe: Fighter) -> void:
	_burst(foe.pos, 1.2, false)


## n44: a thrown body meets him: the burst of a blow that knocks a man off balance.
func _on_knocked(foe: Fighter, line: Vector2) -> void:
	_burst(foe.pos - line * foe.radius_m, 1.2, false)
	_feel(&"stance_parry", &"melee_heavy", foe.pos)


func _on_finished(foe: Fighter, at: Vector2) -> void:
	_burst(at, StanceTable.shipped().ring_m, true)
	_feel(&"stance_finish", &"slam" if foe.machine else &"melee_heavy", at)


## The shared hit feel: a kick toward `at` and its class's hit-stop, inside FeelBudget's caps.
func _feel(id: StringName, hit_class: StringName, at: Vector2) -> void:
	if overlays.view == null or overlays.view.feel_cam == null:
		return
	var dir: Vector2 = arena.rivet.pos.direction_to(at)
	@warning_ignore("return_value_discarded")
	overlays.view.feel_cam.hit(id, hit_class, dir, false, arena.tick)


func _burst(at: Vector2, size_m: float, wave: bool) -> void:
	var b: Burst = Burst.new()
	b.at = at
	b.tick = arena.tick
	b.size_m = size_m
	b.wave = wave
	_bursts.append(b)
