class_name SolidPress
extends RefCounted
## One short piece of Rivet's step against the bodies in its way (SolidBodies). He never ends it
## deeper in anybody than he began: what cannot give way stops him.

## He pushes at a robot, not past it, when the way to it is this much his way (a cosine).
const HEAD_ON: float = 0.3
const SIDE_M: float = 0.01

var blocked: bool = false
var contacts: int = 0
var _own: SolidBodies
var _arena: CombatArena
var _from: Vector2
var _piece: Vector2
var _read: RivetRead


func _init(own: SolidBodies, arena: CombatArena, from: Vector2, piece: Vector2) -> void:
	_own = own
	_arena = arena
	_from = from
	_piece = piece
	_read = RivetRead.of(arena)


## Where the piece ends.
func solve(solid: Array[Fighter], clear: Callable) -> Vector2:
	var at: Vector2 = _from + _piece
	for i: int in SolidBodies.PASSES:
		var moved: bool = false
		for h: Fighter in solid:
			var next: Vector2 = _meet(h, at)
			moved = moved or next != at
			at = next
		if not moved:
			return at
		_arena.rivet.pos = _from
		at = clear.call(at)
	return at if _free(solid, at) else _from


func _free(solid: Array[Fighter], at: Vector2) -> bool:
	for h: Fighter in solid:
		if (
			not _own.fallen.has(h.id)
			and at.distance_to(h.pos) < _keep(h) - 2.0 * SolidBodies.TOUCH_M
		):
			return false
	return true


## The distance he keeps from `h`: touching it, or as deep in it as he already was.
func _keep(h: Fighter) -> float:
	return minf(_own.rules.reach(h), _from.distance_to(h.pos))


## Rivet's spot after meeting `h` on the way to `at`.
func _meet(h: Fighter, at: Vector2) -> Vector2:
	if _own.fallen.has(h.id):
		return at
	var keep: float = _keep(h)
	var to: Vector2 = h.pos - at
	var d: float = to.length()
	if d >= keep - SolidBodies.TOUCH_M or d < 0.0001:
		return at
	contacts += 1
	var n: Vector2 = to / d
	var table: BodyTable = ArenaBodies.table()
	var who: StringName = SolidRules.class_of(h)
	var rule: BodyRule = table.rule(RivetBody.CLASS, who)
	var closing: float = _own.step_mps * _piece.normalized().dot(n)
	var got: StringName = rule.result(closing, table.run_mps(RivetBody.CLASS))
	if got == &"knockdown" and not _swings():
		_own.tackle(_arena, h, n, rule)
		return at
	if who == SolidRules.ROBOT:
		blocked = true
		if not _own.stuck() or SolidRules.pinned(_arena, h):
			return _round(h, n, keep)
	_shove(h, n, (keep - d) * table.share(RivetBody.CLASS, who))
	var left: Vector2 = h.pos - at
	return h.pos - left.normalized() * maxf(left.length(), keep)


func _swings() -> bool:
	return _read != null and _read.swinging


## A man gives way: back by his share of the overlap, and out of Rivet's line by the side he is on
## (not while Rivet swings: straight back, so he stays in front of the blow).
func _shove(h: Fighter, n: Vector2, back: float) -> void:
	var line: Vector2 = _piece.normalized()
	var off: float = line.cross(n)
	if absf(off) < 0.001:
		off = 1.0 if h.id % 2 == 0 else -1.0
	var out: Vector2 = line.orthogonal() * -signf(off)
	var aside: float = _piece.length() * _own.rules.aside_k * (0.5 if h.machine else 1.0)
	if _swings():  # his lunge would put the man out of his own blade's way
		aside = 0.0
	var had: Vector2 = h.pos
	h.pos = SolidBodies.off_walls(_arena, h, h.pos + n * back + out * aside)
	_own.note(h, had)


## A robot stands: he goes round it, by the side he is already on, and no slower than slide_k of
## his pace while he pushes straight at it. Stuck between two, he keeps his side and goes round
## both. With a swing under way he just stands against it.
func _round(h: Fighter, n: Vector2, keep: float) -> Vector2:
	var turn: Vector2 = n.orthogonal()
	var along: float = _piece.dot(turn)
	if absf(along) >= SIDE_M and (_own.side == 0.0 or not _own.stuck()):
		_own.side = signf(along)
	elif _own.side == 0.0:
		_own.side = 1.0 if h.id % 2 == 0 else -1.0
	var more: float = 0.0
	if not _swings() and _piece.normalized().dot(n) > HEAD_ON:
		more = maxf(_piece.length() * _own.rules.slide_k - along * _own.side, 0.0)
	return h.pos + (turn * more * _own.side - n * keep).normalized() * keep
