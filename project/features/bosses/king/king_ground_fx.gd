class_name KingGroundFx
extends Node2D
## n37 grounding (render only, on the fight's ticks, no RNG): what the King's feet leave on the
## street. KingMotion reports footfalls of the bounding run, the push-off, the stop, a skid and
## a landing; each throws dust (cream puffs with an ink edge, the stall smoke's look) low over the
## ground, and a skid or a hard stop leaves ink scuffs that fade. Drawn under his rig.

const DUST: Color = Color("#EFE6D2")
const PUFF_TICKS: int = 26
const SCUFF_TICKS: int = 110
const MAX_PUFFS: int = 96
const MAX_SCUFFS: int = 220
## A tyre's black mark (KingCarSway): its `which way` is the stretch it covers (m); it stays longer.
const TYRE: StringName = &"tyre"
const TYRE_TICKS: int = 260
const TYRE_W: float = 5.0
## Per mark kind: puffs, spread (radians about the throw), throw (px), radius (px).
const KINDS: Dictionary[StringName, Array] = {
	&"step": [3, 0.9, 12.0, 5.0],
	&"push": [6, 1.2, 22.0, 7.0],
	&"stop": [6, 1.0, 20.0, 7.0],
	&"skid": [2, 0.7, 10.0, 5.0],
	&"land": [12, TAU, 30.0, 7.5],
	&"tyre_dust": [1, 1.1, 16.0, 6.0],
}
## Kinds that scuff the street, and the scuff's length (px).
const SCUFFS: Dictionary[StringName, float] = {&"stop": 20.0, &"skid": 9.0}
const FOOT_PX: float = 7.0

## [at px, drift px, born tick, radius px]
var _puffs: Array[Array] = []
## [from px, to px, born tick, life ticks, width px]
var _scuffs: Array[Array] = []
var _now: int = 0
var _n: int = 0


## Takes KingMotion's marks of this step ([kind, where m, which way]) at sim tick `now`.
func take(marks: Array[Array], now: int) -> void:
	_now = now
	for m: Array in marks:
		var kind: StringName = m[0]
		var where: Vector2 = m[1]
		var at: Vector2 = BossView.ink_px(where)
		var dir: Vector2 = m[2]
		if kind == TYRE:
			_scuffs.append([BossView.ink_px(where - dir), at, now, TYRE_TICKS, TYRE_W])
			continue
		_throw(kind, at, dir)
		if SCUFFS.has(kind) and dir != Vector2.ZERO:
			for side: float in [-1.0, 1.0]:
				var foot: Vector2 = at + dir.orthogonal() * side * FOOT_PX
				var length: float = SCUFFS[kind]
				_scuffs.append([foot - dir * length, foot, now, SCUFF_TICKS, 2.5])
	marks.clear()
	while _puffs.size() > MAX_PUFFS:
		_puffs.pop_front()
	while _scuffs.size() > MAX_SCUFFS:
		_scuffs.pop_front()
	queue_redraw()


## The puffs of one mark: thrown against the way he goes (a landing: all round), scattered by
## the golden ratio so no two marks look alike and none needs a random number.
func _throw(kind: StringName, at: Vector2, dir: Vector2) -> void:
	var row: Array = KINDS.get(kind, [])
	if row.is_empty():
		return
	var count: int = row[0]
	var spread: float = row[1]
	var reach: float = row[2]
	var size: float = row[3]
	var back: float = (-dir).angle() if dir != Vector2.ZERO else 0.0
	back = dir.angle() if kind == &"stop" else back  # a stop throws it on ahead
	for i: int in count:
		_n += 1
		var u: float = fposmod(float(_n) * 0.618034, 1.0) - 0.5
		var far: float = 0.5 + fposmod(float(_n) * 0.381966, 1.0)
		var drift: Vector2 = Vector2.from_angle(back + u * spread) * reach * far
		_puffs.append([at + drift * 0.25, drift, _now, size * (0.7 + 0.6 * far)])


func puffs() -> int:
	return _puffs.size()


func scuffs() -> int:
	return _scuffs.size()


func _draw() -> void:
	for s: Array in _scuffs:
		var born: int = s[2]
		var life: int = s[3]
		var age: float = float(_now - born) / float(life)
		var from: Vector2 = s[0]
		var to: Vector2 = s[1]
		var wide: float = s[4]
		if age < 1.0:
			draw_line(from, to, Color(BossView.INK_INK, 0.55 * (1.0 - age * age)), wide)
	for p: Array in _puffs:
		var born: int = p[2]
		var life: float = float(_now - born) / float(PUFF_TICKS)
		if life >= 1.0 or life < 0.0:
			continue
		var out: float = 1.0 - (1.0 - life) * (1.0 - life)
		var at: Vector2 = p[0]
		var drift: Vector2 = p[1]
		var size: float = p[3]
		var c: Vector2 = at + drift * out + Vector2(0.0, -6.0) * life
		var r: float = size * (0.5 + 0.9 * out)
		var a: float = 1.0 - life
		draw_circle(c, r + 1.5, Color(BossView.INK_INK, a * 0.7))
		draw_circle(c, r, Color(DUST, a * 0.95))
