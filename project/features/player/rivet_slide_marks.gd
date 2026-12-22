class_name RivetSlideMarks
extends Node2D
## n44 slide (`--slide-n44`): the road answers Rivet's slide. While he is down his claw and his
## leading boot scrape it where the drawing touches it (rivet_slide.json, read off the packed
## cells): scratches that stay a moment, sparks off the claw, a plume of dust off the boot,
## a last push of dust when he brakes. Render only, under the figures; every piece is a fixed
## function of the tick, so a film repeats. Reduced motion: scratches and dust alone.

const FLAG: String = "--slide-n44"
const MOVE: StringName = &"slide"
const TABLE: String = "res://data/tables/rivet_slide.json"
const SCHEMA: String = "gtai.rivet-slide/1"
const MAX_BITS: int = 48
const MAX_LINES: int = 4
## Poses of the strip that touch the road: drop, slide, brake.
const POSES: int = 3
const LINE_STAY: int = 26
const LINE_FADE: int = 34
const DUST: Color = Color("#a89c8c")
const INK: Color = Color("#17131b")
const EMBER: Color = Color("#ffb347")
const HOT: Color = Color("#fff1c9")
## Gravity on a spark, m a tick a tick.
const FALL: float = 0.0032


## A spark (it flies: `up` m over `at`) or a puff of dust.
class Bit:
	extends RefCounted
	var hot: bool
	var at: Vector2
	var vel: Vector2
	var up: float = 0.0
	var rise: float = 0.0
	var age: int = 0
	var life: int
	var size: float


## One scratch on the road, from where a part touched down to where it is now.
class Scratch:
	extends RefCounted
	var claw: bool
	var points: PackedVector2Array = []
	var side: Vector2
	var age: int = 0


static var _touch: Dictionary = {}

var arena: CombatArena
var _rigs: CharacterRigs
var _bits: Array[Bit] = []
var _lines: Array[Scratch] = []
var _open: Dictionary[StringName, Scratch] = {}
var _tick: int = -1
var _pose: int = -1
var _key: int = 0


## Null with the flag off: nothing is added.
static func attach(layer: Node, p_arena: CombatArena, rigs: CharacterRigs) -> RivetSlideMarks:
	if not LaunchArgs.on(FLAG):
		return null
	var marks: RivetSlideMarks = RivetSlideMarks.new()
	marks.arena = p_arena
	marks._rigs = rigs
	marks.z_index = rigs.z_index + 1
	marks.process_priority = 12  # after the figure of this frame is placed
	layer.add_child(marks)
	return marks


## Where `part` (claw, boot) touches the road in pose `pose`: texels of the strip off the ground
## point, drawn for `octant` under view art `art`. The drop has the brake's reach.
static func touch_px(part: StringName, art: String, pose: int, octant: int) -> Vector2:
	if _touch.is_empty():
		_touch = DataTable.open(TABLE, SCHEMA).raw
	var by_art: Dictionary = _touch.get(String(part), {})
	var poses: Array = by_art.get(art, [])
	if poses.is_empty():
		return Vector2.ZERO
	var row: Array = poses[0 if pose == 1 else 1]
	var pair: Array = row[octant]
	var x: float = pair[0]
	var y: float = pair[1]
	return Vector2(x, y)


func count() -> int:
	return _bits.size() + _lines.size()


func _process(_delta: float) -> void:
	var ticks: int = clampi(arena.tick - _tick, 0, 8) if _tick >= 0 else 0
	_tick = arena.tick
	if ticks == 0:
		return
	var had: bool = count() > 0
	for i: int in ticks:
		_age()
	_follow(_rigs.rig_for(arena.rivet.id))
	if had or count() > 0:
		queue_redraw()


func _follow(rig: CutRig) -> void:
	var dodge: RivetDodge = RivetDodge.of(rig) if rig != null else null
	var pose: int = -1
	if dodge != null and dodge.move.id == MOVE and RivetDodge.shows(rig):
		pose = dodge.move.col(dodge.tick(rig))
	if pose < 0 or pose >= POSES:
		_open.clear()
		_pose = -1
		return
	var art: String = ViewMode.shared().art
	var claw: Vector2 = _on_road(rig, touch_px(&"claw", art, pose, dodge.octant))
	var boot: Vector2 = _on_road(rig, touch_px(&"boot", art, pose, dodge.octant))
	if pose > 0:
		_scratch(&"claw", claw, dodge.along)
	if pose == 1:
		_scratch(&"boot", boot, dodge.along)
	_throw(pose, claw, boot, dodge.along)
	_pose = pose


func _on_road(rig: CutRig, texel: Vector2) -> Vector2:
	return to_local(rig.head_card.global_transform * texel)


func _scratch(part: StringName, at: Vector2, along: Vector2) -> void:
	var line: Scratch = _open.get(part)
	if line == null:
		line = Scratch.new()
		line.claw = part == &"claw"
		line.side = along.orthogonal()
		_open[part] = line
		_lines.append(line)
		if _lines.size() > MAX_LINES:
			_lines.remove_at(0)
	@warning_ignore("return_value_discarded")
	line.points.append(at)
	line.age = 0


## What flies off the road this tick.
func _throw(pose: int, claw: Vector2, boot: Vector2, along: Vector2) -> void:
	_key += 1
	if pose == 1:
		_puff(boot, along * 1.2 + along.orthogonal() * (0.5 - _rnd(0)) * 1.8, 0.85)
		for i: int in 0 if MotionPolicy.reduced() else 2:
			_spark(claw, along, i)
	elif pose == 2 and _pose != 2:  # the boot bites: the dust goes on without him
		for i: int in 5:
			_puff(boot, along.rotated((i - 2) * 0.45) * 2.0, 0.9)
	elif pose == 0 and _pose != 0:
		for i: int in 3:
			_puff(boot, -along.rotated((i - 1) * 0.7), 0.9)


func _puff(at: Vector2, vel: Vector2, size: float) -> void:
	var b: Bit = Bit.new()
	b.at = at
	b.vel = vel
	b.life = 11 + roundi(7.0 * _rnd(1))
	b.size = size * (0.8 + 0.4 * _rnd(2))
	_add(b)


func _spark(at: Vector2, along: Vector2, i: int) -> void:
	var b: Bit = Bit.new()
	b.hot = true
	b.at = at
	b.vel = along.rotated(PI + (_rnd(3 + i) - 0.5) * 1.5) * (1.5 + 3.5 * _rnd(5 + i))
	b.rise = 0.012 + 0.025 * _rnd(7 + i)
	b.life = 6 + roundi(6.0 * _rnd(9 + i))
	b.size = 0.7 + 0.6 * _rnd(11 + i)
	_add(b)


func _add(b: Bit) -> void:
	_bits.append(b)
	if _bits.size() > MAX_BITS:
		_bits.remove_at(0)


## A repeatable draw in 0..1 (ClashBurst.rnd's hash).
func _rnd(salt: int) -> float:
	return fposmod(sin(float(_key % 4096) * 12.9898 + float(salt) * 78.233) * 43758.5453, 1.0)


func _age() -> void:
	for b: Bit in _bits:
		b.age += 1
		b.at += b.vel
		b.vel *= 0.94 if b.hot else 0.86
		b.rise -= FALL
		b.up = maxf(b.up + b.rise, 0.0) if b.hot else 0.0
	_bits = _bits.filter(func(b: Bit) -> bool: return b.age < b.life)
	for line: Scratch in _lines:
		line.age += 1
	_lines = _lines.filter(func(l: Scratch) -> bool: return l.age < LINE_STAY + LINE_FADE)


func _draw() -> void:
	for line: Scratch in _lines:
		if line.points.size() > 1:
			_draw_scratch(line)
	for layer: int in 3:  # the thin old dust, all the ink, all the fresh dust: one cloud, one outline
		for b: Bit in _bits:
			if not b.hot:
				_draw_puff(b, layer)
	for b: Bit in _bits:
		if b.hot:
			_draw_spark(b)


## Three finger lines behind the claw, one broad scuff behind the boot.
func _draw_scratch(line: Scratch) -> void:
	var k: float = 1.0 - clampf(float(line.age - LINE_STAY) / LINE_FADE, 0.0, 1.0)
	if not line.claw:
		draw_polyline(line.points, Color(INK, 0.38 * k), 7.0)
		draw_polyline(line.points, Color(DUST, 0.16 * k), 3.0)
		return
	for i: int in 3:
		draw_set_transform(line.side * (i - 1) * 3.4)
		draw_polyline(line.points, Color(INK, 0.6 * k), 2.4)
		draw_polyline(line.points, Color(DUST, 0.5 * k), 1.0)
	draw_set_transform(Vector2.ZERO)


## Fresh dust is opaque and inked; past half its life a puff thins out where it hangs, as the
## game's other dust does.
func _draw_puff(b: Bit, layer: int) -> void:
	var t: float = float(b.age) / b.life
	var r: float = 6.0 * b.size * (0.6 + 0.6 * t)
	if t > 0.5:
		if layer == 0:
			draw_circle(b.at, r, Color(DUST, 0.7 * (1.0 - t)))
	elif layer > 0:
		draw_circle(b.at, r + 0.9 if layer == 1 else r, INK if layer == 1 else DUST)


func _draw_spark(b: Bit) -> void:
	var lift: Vector2 = ViewMode.shared().lift_px(b.up)
	var head: Vector2 = b.at + lift
	var long: float = minf(b.age, 2.6)  # not longer than it has flown
	var tail: Vector2 = head - b.vel * long - ViewMode.shared().lift_px(b.rise * long)
	var k: float = 1.0 - float(b.age) / b.life
	draw_line(tail, head, Color(EMBER, k), 1.5 * b.size)
	draw_line(head.lerp(tail, 0.4), head, Color(HOT, k), 0.8 * b.size)
