class_name AcidStrikes
extends Node2D
## Rivet's attacks as the brightest marks of the acid yard: his swing's arc burnt white over hot
## pink, an inked burst where a blow lands, a bigger one with a ring for a kill, sparks for a
## deflected round, each with a short banded light on the ground. On the emissive canvas.
## View only: it listens to the arena and ages on its tick.

## fx_bursts.png: 3 x 2 cells. Stars, fans along +x, then the ring.
const COLS: int = 3
const STARS: int = 3
const FAN: int = 3
const RING: int = 5
## How far ahead of Rivet a swing lights the ground (m): not on him.
const SWING_M: float = 2.4
## Ticks between two blows of one victim that each burst (the chainsaw lands every tick).
const GAP: int = 7
## Photosensitivity: a kill's big light at most this often (ticks): under three a second.
const KILL_GAP: int = 21


class Mark:
	var at: Vector2
	var turn: float
	var cell: int
	var size_m: float
	var born: int
	var life: int
	var grow: float


var arena: CombatArena
var lights: LightLayer
var calm: bool = false
var _swipe: RivetSwipeView
var _art: Texture2D = preload("res://features/fx/acid/art/fx_bursts.png")
var _glow: Color
var _core: Color
var _marks: Array[Mark] = []
var _last: Dictionary[int, int] = {}
var _kill_tick: int = -KILL_GAP
var _swinging: bool = false


static func make(rules: AcidRules, p_arena: CombatArena, p_lights: LightLayer) -> AcidStrikes:
	var out: AcidStrikes = AcidStrikes.new()
	out.arena = p_arena
	out.lights = p_lights
	var row: Dictionary = rules.section("strikes")
	out._glow = rules.colour(row, "glow")
	out._core = rules.colour(row, "core")
	@warning_ignore("return_value_discarded")
	p_arena.damaged.connect(out._on_damaged)
	@warning_ignore("return_value_discarded")
	p_arena.kill_landed.connect(out._on_kill)
	@warning_ignore("return_value_discarded")
	p_arena.deflected.connect(out.parry)
	if p_arena.duel != null:
		@warning_ignore("return_value_discarded")
		p_arena.duel.parried.connect(out.parry)
	return out


## The figure's own swing arc, found once on the actors' canvas.
func follow(actors: Node) -> void:
	for n: Node in actors.find_children("*", "Node2D", true, false):
		if n is RivetSwipeView:
			_swipe = n


func _on_damaged(victim: Fighter, _hp: float, _weapon: StringName, _at: Vector2, _k: float) -> void:
	if not victim.alive():  # the kill has its own burst
		return
	if victim == arena.rivet or arena.tick - _last.get(victim.id, -GAP) < GAP:
		return
	_last[victim.id] = arena.tick
	var dir: float = (victim.pos - arena.rivet.pos).angle()
	_mark(victim.pos, dir, FAN + victim.id % 2, Vector3(1.9, 8.0, 0.35))
	_light(&"acid_hit", victim.pos)


func _on_kill(
	victim: Fighter, _w: StringName, dir: Vector2, _at: Vector2, _kind: StringName
) -> void:
	_mark(victim.pos, dir.angle(), victim.id % STARS, Vector3(3.0, 12.0, 0.5))
	_mark(victim.pos, 0.0, RING, Vector3(2.6, 16.0, 1.6))
	if arena.tick - _kill_tick >= KILL_GAP:
		_kill_tick = arena.tick
		_light(&"acid_kill", victim.pos)


## A blow or a round turned aside at `at`, thrown back along `back`.
func parry(at: Vector2, back: Vector2) -> void:
	_mark(at, back.angle(), FAN, Vector3(2.6, 10.0, 0.5))
	_mark(at, 0.0, RING, Vector3(1.5, 12.0, 1.4))
	_light(&"acid_hit", at)


func marks() -> int:
	return _marks.size()


## `shape`: size (m), life (ticks), growth over that life.
func _mark(at: Vector2, turn: float, cell: int, shape: Vector3) -> void:
	var m: Mark = Mark.new()
	m.at = at
	m.turn = turn
	m.cell = cell
	m.size_m = shape.x
	m.born = arena.tick
	m.life = int(shape.y)
	m.grow = shape.z
	_marks.append(m)


func _light(kind: StringName, at: Vector2) -> void:
	if not calm:
		@warning_ignore("return_value_discarded")
		lights.add(kind, at * SimConst.PX_PER_M, 0.0, arena.tick)


func _process(_delta: float) -> void:
	_marks = _marks.filter(func(m: Mark) -> bool: return arena.tick - m.born < m.life)
	var arc: Vector4 = _swipe.lit_arc() if _swipe != null else Vector4.ZERO
	if arc.w > 0.0 and not _swinging:
		_light(&"acid_hit", arena.rivet.pos + arena.rivet.facing * SWING_M)
	_swinging = arc.w > 0.0
	queue_redraw()


func _draw() -> void:
	var lift: Vector2 = ShotLift.up_m() * SimConst.PX_PER_M
	for m: Mark in _marks:
		var t: float = float(arena.tick - m.born) / m.life
		var side: float = m.size_m * (1.0 + m.grow * t) * SimConst.PX_PER_M
		var cell: Vector2 = _art.get_size() / Vector2(COLS, 2.0)
		var src: Rect2 = Rect2(Vector2(m.cell % COLS, floorf(float(m.cell) / COLS)) * cell, cell)
		draw_set_transform(m.at * SimConst.PX_PER_M + lift, m.turn)
		var fade: Color = Color(1.0, 1.0, 1.0, 1.0 - t * t)
		draw_texture_rect_region(_art, Rect2(-side * 0.5, -side * 0.5, side, side), src, fade)
	if _swipe != null:
		_arc(_swipe.lit_arc())


## `arc`: trailing angle, leading angle, radius (px), fade.
func _arc(arc: Vector4) -> void:
	if arc.w <= 0.0:
		return
	draw_set_transform_matrix(
		get_global_transform().affine_inverse() * _swipe.get_global_transform()
	)
	for band: Vector3 in [
		Vector3(1.28, 0.75, 0.38), Vector3(1.16, 0.46, 0.85), Vector3(1.1, 0.24, 1.0)
	]:
		var col: Color = _core if band.z >= 1.0 else _glow
		_crescent(arc, band, Color(col, band.z * arc.w))


func _crescent(arc: Vector4, band: Vector3, col: Color) -> void:
	var steps: int = RivetSwipeView.STEPS
	var root: Vector2 = _swipe.arc_root()
	var last: PackedVector2Array = PackedVector2Array([Vector2.ZERO, Vector2.ZERO])
	for s: int in steps + 1:
		var t: float = float(s) / steps
		var d: Vector2 = Vector2.from_angle(lerpf(arc.x, arc.y, t))
		var wide: float = arc.z * band.y * t * (1.0 - 0.5 * smoothstep(0.85, 1.0, t))
		var out: Vector2 = root + d * (arc.z * (1.0 + (band.x - 1.0) * t))
		var inner: Vector2 = out - d * wide
		if s > 0:
			draw_primitive(
				PackedVector2Array([last[0], out, inner, last[1]]),
				PackedColorArray([col, col, col, col]),
				PackedVector2Array()
			)
		last = PackedVector2Array([out, inner])
