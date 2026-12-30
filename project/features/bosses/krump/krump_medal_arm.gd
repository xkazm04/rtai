class_name KrumpMedalArm
extends RefCounted
## The suit's medal shield as it is drawn (render only). Under `--krump-look-n45` it is strapped
## to his left forearm, wherever that drawing (and n43's springs) has it: raised it is pushed
## out ahead of the arm, dropped it hangs turned away and dark, and it takes RAISE_TICKS from one
## to the other. Off, the shipped place: a disc 0.55 m before his skin at one height, which on the
## screen hangs between his boots when he faces the camera, and changes size in one frame.

const RAISE_TICKS: float = 7.0
## Raised: this far ahead of the arm and up (m). Dropped: this far down, and turned this narrow.
## On his far side it is held further out, or his own chest hides it.
const AHEAD_M: float = 0.2
const FAR_AHEAD_M: float = 0.55
const UP_M: float = 0.15
const HANG_M: float = 0.6
const TURNED: float = 0.72
## The arm it is strapped to: the shoulder and the fist, marks of the suit's sheets (PoseMarks), and
## how far down it; and the column from which that arm is on the far side of him.
const SHOULDER: int = 3
const FIST: int = 5
const DOWN_ARM: float = 0.8
const FAR_COLUMN: int = 2

## 0 dropped .. 1 raised.
var raised: float = 1.0
var _tick: int = -1
var _body: Fighter = null
var _facing: Vector2 = Vector2.DOWN
var _up: bool = true
var _flash: bool = false
var _middle: Vector2 = Vector2.ZERO


## Once a frame, before the body is drawn: `up` = the shield turns rounds back now, `flash` = it
## has just turned one.
func hold(b: Fighter, facing: Vector2, tick: int, up: bool, flash: bool) -> void:
	_body = b
	_facing = facing
	_up = up
	_flash = flash
	var ticks: int = clampi(tick - _tick, 0, 8) if _tick >= 0 else 8
	_tick = tick
	raised = move_toward(raised, float(up), float(ticks) / RAISE_TICKS)


## Where it is strapped on in cell `of` of his sheets (px).
static func strap(on: KrumpSuitSheet, at: Vector2, facing: Vector2, of: Vector2i) -> Vector2:
	return on.mark(at, facing, of, SHOULDER).lerp(on.mark(at, facing, of, FIST), DOWN_ARM)


## The body draws itself: this is called before it and after it (`over`).
func lay(ci: CanvasItem, fist: Vector2, over: bool) -> void:
	if over != under(_facing):
		_draw(ci, fist)


## Where the round that met the shield at `at` (m) sparks (px).
func met(at: Vector2) -> Vector2:
	if KrumpLook.on():
		return _middle
	return KrumpDraw.px(at) - Vector2(0.0, _carried())


static func _carried() -> float:
	return KrumpDraw.SHIELD_UP_K * KrumpSuitSheet.CELL_M * KrumpDraw.PX


## Is it drawn before his body is?
static func under(facing: Vector2) -> bool:
	return KrumpBodyView.column(facing) >= FAR_COLUMN if KrumpLook.on() else facing.y < 0.0


## Its middle (px) and its radius. `fist`: where his left fist is drawn (px).
func disc(b: Fighter, up: bool, fist: Vector2) -> Vector3:
	var full: float = KrumpDraw.SHIELD_R_K * KrumpSuitSheet.CELL_M * KrumpDraw.PX
	if KrumpLook.on():
		var ahead: Vector2 = Vector2(_facing.x, _facing.y * KrumpFloor.FLAT)
		ahead *= FAR_AHEAD_M if under(_facing) else AHEAD_M
		var held: Vector2 = Vector2(0.0, HANG_M).lerp(ahead - Vector2(0.0, UP_M), raised)
		var on_fist: Vector2 = fist + held * KrumpDraw.PX
		return Vector3(on_fist.x, on_fist.y, full)
	# on his shield arm, clear of the legs (n37: the disc hid his feet); dropped, at his side
	var side: Vector2 = _facing.orthogonal() * b.radius_m * (0.5 if up else 0.9)
	var out: float = b.radius_m + KrumpDraw.SHIELD_OUT_M if up else b.radius_m * 0.2
	var at: Vector2 = KrumpDraw.px(b.pos + _facing * out + side)
	return Vector3(at.x, at.y - _carried(), full * (1.0 if up else 0.7))


func _draw(ci: CanvasItem, fist: Vector2) -> void:
	var d: Vector3 = disc(_body, _up, fist)
	_middle = Vector2(d.x, d.y)
	var bright: float = raised if KrumpLook.on() else float(_up)
	var squash: float = lerpf(0.45, 1.0, absf(_facing.y))  # edge-on when he faces sideways
	if KrumpLook.on():
		squash *= lerpf(TURNED, 1.0, raised)
	ci.draw_set_transform(_middle, 0.0, Vector2(squash, 1.0))
	_paint(ci, d.z, bright)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _paint(ci: CanvasItem, r: float, bright: float) -> void:
	var ribbon: Color = KrumpDraw.RIBBON.darkened(0.4 * (1.0 - bright))
	for k: int in [-1, 1]:  # the ribbon tails
		var tail: PackedVector2Array = PackedVector2Array(
			[
				Vector2(k * r * 0.15, r * 0.5),
				Vector2(k * r * 0.6, r * 1.7),
				Vector2(k * r * 0.05, r * 1.4)
			]
		)
		ci.draw_colored_polygon(tail, ribbon)
	var rays: Array[Vector2] = []
	for i: int in KrumpDraw.RAYS * 2:
		var length: float = r * (1.0 if i % 2 == 0 else 0.78)
		rays.append(Vector2.from_angle(TAU * float(i) / float(KrumpDraw.RAYS * 2)) * length)
	ci.draw_colored_polygon(PackedVector2Array(rays), KrumpDraw.INK)
	var brass: Color = KrumpDraw.BRASS_DARK.lerp(KrumpDraw.BRASS, bright)
	ci.draw_circle(Vector2.ZERO, r * 0.74, KrumpDraw.CREAM if _flash else brass)
	ci.draw_arc(Vector2.ZERO, r * 0.45, 0.0, TAU, 24, KrumpDraw.INK, 3.0)
	ci.draw_circle(Vector2.ZERO, r * 0.2, KrumpDraw.BRASS_DARK)
