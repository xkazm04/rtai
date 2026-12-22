class_name PoseCarry
extends RefCounted
## n43 weight (render only, on the sim's ticks, no RNG): a body's limbs keep their place and their
## speed when its drawing changes. Every mark of the new drawing starts where that limb was on
## screen a tick ago and a damped spring pulls it home, so a blow has a path, a heavy body arrives
## late and goes past, and a parry throws him from where he stood. One drawing at a time, bent
## through its marks (PoseMesh): never two at once, and once the springs rest the sprite draws
## itself again. The fight is not asked for anything but its beat; nothing here moves a tick.

## A mark is never carried further than this share of the drawing's height off its place.
const FAR_K: float = 0.62
## Under these (px, px a tick) a spring is at rest.
const STILL: float = 0.6
const SUB: int = 2
## A mark slower than this (px a tick) does not have the drawing made again.
const CREEP: float = 0.08

var body: StringName = &""
## An ink rim this wide (px of the host) under the drawing, or none.
var rim: float = 0.0
var rim_ink: Color = Color.BLACK
var _now: PoseDrawing = null
var _old: PoseDrawing = null
var _ahead: PoseDrawing = null
var _rest: PackedVector2Array = []
## Each mark's distance from its place in the drawing, and its speed (px a tick).
var _off: PackedVector2Array = []
var _vel: PackedVector2Array = []
var _kind: PoseBeat.Kind = PoseBeat.Kind.REST
var _age: int = 0
var _live: bool = false
## Ticks since the limbs set out for the blow ahead, or began to load for it.
var _out: int = 0
var _loads: bool = false
var _stirs: bool = false


func _init(p_body: StringName) -> void:
	body = p_body


## The drawing the body shows now, `ticks` sim ticks after the last call (0: a held frame).
## `kind`: the beat, should this be a new drawing. `ahead`: the blow about to land, or null.
func follow(d: PoseDrawing, kind: PoseBeat.Kind, ticks: int, ahead: PoseDrawing = null) -> void:
	_stirs = _stirs and ticks == 0
	var rest: PackedVector2Array = d.rest()
	if rest.is_empty() or _now == null or rest.size() != _rest.size():
		_forget(d, rest)
		return
	if not d.same(_now):
		_change(d, rest, kind)
	_now = d
	_rest = rest
	ahead = ahead if ahead != null and ahead.marks() != null else null
	var loads: bool = ahead != null and ahead.due > PoseBeat.SET_OUT
	_out = _out if ahead != null and ahead.same(_ahead) and loads == _loads else 0
	_ahead = ahead
	_loads = loads
	_live = _live or _ahead != null
	for i: int in mini(ticks, 8) if _live else 0:
		_step()


## True while the drawing is bent (the host asks its sprite to draw itself again, once more after).
func live() -> bool:
	return _live


## Has the bend changed since the last call? A body that holds its load need not draw again.
func stirs() -> bool:
	return _stirs


## How far each mark still is from its place in the drawing (px).
func offsets() -> PackedVector2Array:
	return _off.duplicate()


## Is `d` the drawing on screen (the one it took over from may still be up)?
func shows(d: PoseDrawing) -> bool:
	return d.same(_old if _old != null else _now)


func _forget(d: PoseDrawing, rest: PackedVector2Array) -> void:
	_now = d
	_old = null
	_rest = rest
	_off = PackedVector2Array()
	var a: Error = _off.resize(rest.size()) as Error
	_off.fill(Vector2.ZERO)
	_vel = _off.duplicate()
	_live = false
	assert(a == OK)


func _change(d: PoseDrawing, rest: PackedVector2Array, kind: PoseBeat.Kind) -> void:
	if d.stepping and _now.stepping:
		return
	var turned: bool = d.mirrored != _now.mirrored
	var same_row: bool = d.path == _now.path and d.cell.y == _now.cell.y
	_kind = PoseBeat.Kind.TURN if same_row else kind
	_stirs = true
	_old = null if turned or _kind == PoseBeat.Kind.STRIKE else _now
	_age = 0
	_live = true
	if turned:
		_trade(d, rest)
	for i: int in rest.size():
		_off[i] += _rest[i] - rest[i]
	if turned:
		_vel.fill(Vector2.ZERO)
	if _kind == PoseBeat.Kind.STRIKE:
		for i: int in rest.size():
			_off[i] = _off[i].limit_length(PoseBeat.LAND_K * _rest[i].distance_to(rest[i]) + 4.0)


## Mirrored, his left hand is drawn where his right was: carry whichever is the shorter way.
func _trade(d: PoseDrawing, rest: PackedVector2Array) -> void:
	var pairs: PackedInt32Array = d.marks().pairs
	for i: int in range(0, pairs.size(), 2):
		var a: int = pairs[i]
		var b: int = pairs[i + 1]
		var own: float = _rest[a].distance_to(rest[a]) + _rest[b].distance_to(rest[b])
		var other: float = _rest[a].distance_to(rest[b]) + _rest[b].distance_to(rest[a])
		if other < own:
			var at: Vector2 = _rest[a]
			var off: Vector2 = _off[a]
			_rest[a] = _rest[b]
			_rest[b] = at
			_off[a] = _off[b]
			_off[b] = off


func _step() -> void:
	_age += 1
	var set_out: bool = _ahead != null
	var kind: PoseBeat.Kind = PoseBeat.Kind.STRIKE if set_out and not _loads else _kind
	var pull: float = PoseBeat.pull(kind, body) / float(SUB)
	var drag: float = 2.0 * PoseBeat.DAMP[kind] * pull
	var pace: PackedFloat32Array = _now.marks().pace
	var goal: PackedVector2Array = _ahead.rest() if set_out else PackedVector2Array()
	var far: float = FAR_K * _now.marks().box(_now.cell).size.y * absf(_now.place.y.length())
	var moving: bool = set_out
	_out += int(set_out)
	var gone: float = PoseBeat.gone(_out, _loads)
	for i: int in _off.size():
		var home: Vector2 = (goal[i] - _rest[i]) * gone if set_out else Vector2.ZERO
		var k: float = pull * (pace[i] if kind != PoseBeat.Kind.STRIKE else 1.0)
		var off: Vector2 = _off[i]
		var vel: Vector2 = _vel[i]
		for _s: int in SUB:
			vel += (home - off) * k * k * SUB - vel * minf(drag, 0.9)
			off += vel / SUB
		_off[i] = off.limit_length(far) if _old == null else off
		_vel[i] = vel
		moving = moving or off.length() > STILL or vel.length() > STILL
		_stirs = _stirs or vel.length() > CREEP
	_live = moving
	if not moving:
		_off.fill(Vector2.ZERO)
		_vel.fill(Vector2.ZERO)
	if _old != null and (_age > PoseBeat.LINGER[_kind] or _nearer_new()):
		_old = null
		_stirs = true


## Are the limbs nearer to the new drawing than to the one it took over from?
func _nearer_new() -> bool:
	var was: PackedVector2Array = _old.rest()
	var to_new: float = 0.0
	var to_old: float = 0.0
	for i: int in _off.size():
		to_new += _off[i].length()
		to_old += (_rest[i] + _off[i]).distance_to(was[i])
	return to_new <= to_old


## Draws the body into `item`, whose own space `into` maps from px about his ground point. False:
## nothing is bent, the host's own drawing stands.
func draw(item: RID, into: Transform2D, tint: PackedColorArray = []) -> bool:
	if not _live:
		return false
	var d: PoseDrawing = _old if _old != null else _now
	var m: PoseMarks = d.marks()
	var back: Transform2D = d.place.affine_inverse()
	var to: PackedVector2Array = []
	for i: int in _off.size():
		to.append_array([back * (_rest[i] + _off[i])])
	var mesh: PoseMesh = m.mesh(d.cell)
	PoseSettle.bend(mesh, m.points(d.cell), to, PoseSettle.Leash.new(m, d.cell))
	for i: int in 8 if rim > 0.0 else 0:
		var off: Vector2 = Vector2.from_angle(TAU * float(i) / 8.0) * rim
		var out: Transform2D = Transform2D(0.0, off) * into * d.place
		mesh.draw(item, d.tex, out, PackedColorArray([rim_ink]))
	mesh.draw(item, d.tex, into * d.place, tint)
	return true
