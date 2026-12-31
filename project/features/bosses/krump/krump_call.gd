class_name KrumpCall
extends RefCounted
## n45 krump-call (render only, `--krump-call-n45`): how he calls the shells in. Before, he pointed
## at Rivet for the whole wind-up, and from the front, where he mostly stands, that is a fist before
## his belly. Now he straightens up and holds a burning signal flare over his head, its smoke
## climbing, until the first shell is down; then the arm comes down and points at the spot. The
## cross has the same raised fist, bare and for a third of the time.

const FLAG: String = "--krump-call-n45"
const RAISED: Vector2i = Vector2i(KrumpSuitSheet.Sheet.TELLS, KrumpSuitSheet.Tell.HAMMER)
const POINT: Vector2i = Vector2i(KrumpSuitSheet.Sheet.ACTS, KrumpSuitSheet.Act.POINT)
## The raised fist among the marks of the suit's sheets (PoseMarks).
const HAND: int = 4
## The arm is up after so many ticks: then the flare burns.
const LIT_AT: int = 5
const FLASH_TICKS: int = 8
## Taller by this share of himself while he calls.
const STRETCH: float = 0.05
## The stick out of his fist (m), the flame's radius (m).
const STICK_M: float = 1.0
const FLAME_M: float = 0.7
const SPIKES: int = 7
## A puff every so many ticks; it lives, climbs, drifts and swells.
const PUFF_EVERY: int = 5
const PUFF_TICKS: float = 46.0
const CLIMB_M: float = 3.4
const DRIFT_M: float = 1.1
const PUFF_M: Vector2 = Vector2(0.2, 0.62)

## Tests force it (-1 = read the launch flags).
static var forced: int = -1

## Each puff: where it left the flare (px) and the tick it did.
var puffs: Array[Vector3] = []


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


## Is he calling the shells in now?
static func calling(f: BossFight) -> bool:
	return (
		f.state == BossFight.State.WINDUP
		and f.attack != null
		and f.attack.id == KrumpMoves.AIRSTRIKE
		and on()
	)


## The airstrike's drawing in this beat of it.
static func cell(f: BossFight) -> Vector2i:
	return RAISED if calling(f) else POINT


## The drawing his limbs set out for at the end of the call (NO_CELL: he is not calling).
static func goal(f: BossFight) -> Vector2i:
	return POINT if calling(f) else KrumpSuitSheet.NO_CELL


## The raised fist where the suit's last draw really had it (px), n43's springs included.
static func hand(suit: KrumpSuitSheet, at: Vector2, facing: Vector2, of: Vector2i) -> Vector2:
	var sprung: Vector2 = suit.weight.off(HAND) if suit.weight != null else Vector2.ZERO
	return suit.mark(at, facing, of, HAND) + sprung


## Over his body: the smoke, then the stick and its flame. `fist` = his raised fist (px).
func draw(ci: CanvasItem, f: BossFight, fist: Vector2) -> void:
	if not on():
		return
	var now: int = f.now()
	var lit: bool = calling(f) and f.t >= LIT_AT
	var tip: Vector2 = fist + Vector2(0.12, -1.0).normalized() * STICK_M * KrumpDraw.PX
	if lit and (puffs.is_empty() or now - int(puffs[-1].z) >= PUFF_EVERY):
		puffs.append(Vector3(tip.x, tip.y, now))
	while not puffs.is_empty() and now - puffs[0].z >= PUFF_TICKS:
		puffs.pop_front()
	_smoke(ci, now)
	if lit:
		_flare(ci, fist, tip, f.t - LIT_AT)


func _smoke(ci: CanvasItem, now: int) -> void:
	var drawn: Array[Vector4] = []
	for p: Vector3 in puffs:
		var k: float = (now - p.z) / PUFF_TICKS
		var sway: float = sin(p.z * 1.7) * 0.18
		var up: Vector2 = Vector2(DRIFT_M * k * k + sway * k, -CLIMB_M * k) * KrumpDraw.PX
		var r: float = lerpf(PUFF_M.x, PUFF_M.y, k) * (1.0 - smoothstep(0.6, 1.0, k))
		if r < PUFF_M.x:
			continue  # gone: no bare ink dot is left
		drawn.append(Vector4(p.x + up.x, p.y + up.y, r * KrumpDraw.PX, k))
	for d: Vector4 in drawn:  # one ink edge round the whole trail
		ci.draw_circle(Vector2(d.x, d.y), d.z + 3.0, KrumpDraw.INK)
	for d: Vector4 in drawn:
		var fill: Color = KrumpFloor.DUST.lerp(KrumpFloor.DUST.darkened(0.35), d.w)
		ci.draw_circle(Vector2(d.x, d.y), d.z, fill)


func _flare(ci: CanvasItem, fist: Vector2, tip: Vector2, age: int) -> void:
	ci.draw_line(fist, tip, KrumpDraw.INK, 13.0)
	ci.draw_line(fist, tip, KrumpDraw.RIBBON, 7.0)
	var burst: float = 1.0 + 0.7 * clampf(1.0 - float(age) / FLASH_TICKS, 0.0, 1.0)
	var r: float = FLAME_M * KrumpDraw.PX * burst * (1.0 if age % 6 < 3 else 0.86)
	var turn: float = float(age / 3) * 0.9
	ci.draw_colored_polygon(_star(tip, r + 4.0, turn), KrumpDraw.INK)
	ci.draw_colored_polygon(_star(tip, r, turn), KrumpFloor.AMBER)
	ci.draw_circle(tip, r * 0.42, KrumpDraw.CREAM)


static func _star(c: Vector2, r: float, turn: float) -> PackedVector2Array:
	var out: PackedVector2Array = []
	for i: int in SPIKES * 2:
		var far: float = r if i % 2 == 0 else r * 0.56
		@warning_ignore("return_value_discarded")
		out.append(c + Vector2.from_angle(turn + PI * float(i) / SPIKES) * far)
	return out
