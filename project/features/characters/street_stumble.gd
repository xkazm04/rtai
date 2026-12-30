class_name StreetStumble
extends RefCounted
## n45 (--stumble-n45), view only: a man who is shouldered aside or met by a thrown body loses his
## footing. Four drawings: the jolt on one heel, a step back, the wide catch, the way up. Each boot
## that comes down stays on its spot of the ground until the next drawing; the body leans after the
## man's true place in between. Nothing here moves him or delays him.

enum Beat { JOLT, STEP, CATCH, RISE }

## Ticks each drawing is held: longest with a leg in the air, short in the wide catch, which reads
## as a man who ducks when it stands.
const HOLD: Array[int] = [6, 8, 7, 6]
## He leaves the jolt this late at the latest, however long the shove lasts.
const JOLT_MAX: int = 9
## The body may be this far (m) from where the man really is before the next boot comes down.
const REACH_M: float = 0.3
## A boot already on the ground this near (m) to its place in the next drawing stays there.
const KEEP_M: float = 0.24
## The most a drawing is sheared over its boot (share of its scale: across, along).
const LEAN: Vector2 = Vector2(0.24, 0.12)
## In the catch the shove still carries his shoulders on (m) and they swing back, ever less
## (radians and share a tick), while the knees give by DIP of his height. A shove up or down the
## screen tips them to one side as well: seen from there the catch is as even as a squat.
const SWAY_M: float = 0.2
const SWING: float = 0.42
const CALM: float = 0.9
const DIP: float = 0.13
## He turns no further than this from the way he faced to meet the shove.
const TURN: float = PI * 0.5
const PPM: float = SimConst.PX_PER_M

var beat: Beat = Beat.JOLT
var over: bool = false
## The drawing's column and whether it is mirrored (RigHeadCard.frame_of).
var face: Vector2i
## The way he looks now: he comes up facing it, whatever the shove turned him to.
var looks: Vector2
## The boot that carries him: on the ground (world px), and in the drawing (texels, mirrored).
var shoe: Vector2 = Vector2.INF
var _way: Vector2
var _caught: int
var _mark: Vector2
var _former: Vector2 = Vector2.INF
var _born: int
var _since: int
var _pushed: int


## `way`: the way he is shoved; `facing`: the way he looked.
static func start(way: Vector2, facing: Vector2, tick: int) -> StreetStumble:
	var s: StreetStumble = StreetStumble.new()
	s.looks = facing
	s._way = way.normalized()
	s.face = RigHeadCard.frame_of(turned(way, facing).angle())
	s._born = tick
	s._since = tick
	s._pushed = tick
	return s


## He goes over backwards, so he is drawn facing whoever shoved him, as near to that as TURN allows.
static func turned(way: Vector2, facing: Vector2) -> Vector2:
	var to: float = facing.angle_to(-way)
	return facing.rotated(clampf(to, -TURN, TURN))


## The same shove goes on.
func push(tick: int) -> void:
	_pushed = tick
	if beat > Beat.STEP and not over:
		_enter(Beat.STEP, tick)


func age(tick: int) -> int:
	return tick - _born


## The card's transform this frame. `at`: the man's true place (world px), `size`: px a texel.
func place(at: Vector2, size: Vector2, tick: int) -> Transform2D:
	if shoe.is_finite():
		_advance(at, size, tick)
	if not shoe.is_finite():
		shoe = _land(at, size)
	var root: Vector2 = shoe - _mark * size
	var up: float = StreetStumbleMarks.CROWN[index()].y - _mark.y
	var most: Vector2 = LEAN * size
	var lean: Vector2 = ((at + _sway(tick) - root) / up).clamp(-most, most)
	var axis_y: Vector2 = Vector2(0.0, size.y * _bend(tick)) + lean
	var axis_x: Vector2 = Vector2(size.x, 0.0)
	return Transform2D(axis_x, axis_y, shoe - axis_x * _mark.x - axis_y * _mark.y)


## Where his shoulders are carried past his feet (world px).
func _sway(tick: int) -> Vector2:
	if beat < Beat.CATCH or MotionPolicy.reduced():
		return Vector2.ZERO
	var t: float = tick - _caught
	var tip: Vector2 = Vector2(absf(_way.y) * (1.0 if _way.x >= 0.0 else -1.0), 0.0)
	return (_way + tip) * SWAY_M * PPM * cos(SWING * t) * pow(CALM, t)


## His height in the catch: the knees take the weight and push it up again.
func _bend(tick: int) -> float:
	if beat != Beat.CATCH or MotionPolicy.reduced():
		return 1.0
	return 1.0 - DIP * sin(PI * clampf(float(tick - _caught) / HOLD[Beat.CATCH], 0.0, 1.0))


func index() -> int:
	return beat * RigHeadCard.FRAMES + face.x


func _advance(at: Vector2, size: Vector2, tick: int) -> void:
	var held: int = tick - _since
	var off: float = (shoe - _mark * size).distance_to(at) / PPM
	var due: bool = held >= HOLD[beat] or off > REACH_M
	if beat == Beat.JOLT and off <= REACH_M:
		due = held >= JOLT_MAX or (held >= HOLD[beat] and tick - _pushed > 1)
	if not due or held == 0:
		return
	if beat == Beat.RISE:
		over = true
	elif beat == Beat.STEP and off > REACH_M and tick - _pushed <= 1:
		_enter(Beat.JOLT, tick)  # still going: the other boot
	else:
		_enter((beat + 1) as Beat, tick)


func _enter(next: Beat, tick: int) -> void:
	beat = next
	_since = tick
	_former = shoe
	shoe = Vector2.INF
	if next == Beat.CATCH:
		_caught = tick
	if next == Beat.RISE:
		face = RigHeadCard.frame_of(looks.angle())


## Where this drawing stands: on the boot that is down already when that fits, else on the nearer
## one, put down where it falls with the body over the man.
func _land(at: Vector2, size: Vector2) -> Vector2:
	_mark = _boot(0)
	if not _former.is_finite():
		return at + _mark * size
	var other: Vector2 = _boot(1)
	if _former.distance_to(at + other * size) < _former.distance_to(at + _mark * size):
		_mark = other
	var lands: Vector2 = at + _mark * size
	return _former if _former.distance_to(lands) <= KEEP_M * PPM else lands


func _boot(i: int) -> Vector2:
	var both: Vector4 = StreetStumbleMarks.BOOTS[index()]
	var boot: Vector2 = Vector2(both.x, both.y) if i == 0 else Vector2(both.z, both.w)
	return Vector2(-boot.x, boot.y) if face.y == 1 else boot
