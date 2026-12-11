class_name KrumpEject
extends RefCounted
## The eject between Krump's two fights, as the view shows it (render only): through the
## transition the suit shudders harder and harder and its joints spit amber sparks; the dome
## bursts and the general flies out over its back, trailing lines, and lands in dust; the empty
## suit sags and smokes for the rest of the fight (smoke is paint: nothing of it is on the floor).

## Frames the general flies from the cockpit to the floor, and the arc's height (m).
const FRAMES: int = 26
const UP_M: float = 4.5
## The shudder's reach at the transition's start and end (m), and frames the dome's burst shows.
const SHAKE_M: Vector2 = Vector2(0.05, 0.28)
const BURST_FRAMES: int = 10
const AMBER: Color = Color("#edab42")
const SMOKE: Color = Color("#8d8678")


## The transition into the last stand is running.
static func running(f: BossFight) -> bool:
	return f.state == BossFight.State.TRANSITION and f.phase == f.spec.phases.size() - 2


## The suit's body, shaken sideways for the frame (a copy: the view never moves the sim's body).
static func shaken(f: BossFight) -> Fighter:
	var b: Fighter = f.body
	var copy: Fighter = Fighter.make(Fighter.Kind.BOSS, b.id, b.pos, b.hp)
	copy.radius_m = b.radius_m
	copy.facing = b.facing
	copy.pos.x += lerpf(SHAKE_M.x, SHAKE_M.y, progress(f)) * (1.0 if f.now() % 6 < 3 else -1.0)
	return copy


## 0..1 through the transition into the last stand.
static func progress(f: BossFight) -> float:
	var whole: int = f.spec.phases[f.spec.phases.size() - 1].transition
	return clampf(float(f.t) / float(maxi(whole, 1)), 0.0, 1.0)


## The joints spitting sparks while it shudders: more of them as the transition runs.
static func sparks(ci: CanvasItem, f: BossFight, cell_m: float) -> void:
	var px: float = BossView.INK_PX_PER_M
	var k: float = progress(f)
	for i: int in 1 + int(k * 5.0):
		var seed: int = (f.now() / 3) * 7 + i * 13
		var at: Vector2 = BossView.ink_px(f.body.pos)
		at += Vector2(float(seed % 9 - 4) * 0.3, -float(seed % 7) * 0.09 * cell_m - 0.6) * px
		var dir: Vector2 = Vector2.from_angle(float(seed % 12) * TAU / 12.0)
		ci.draw_line(at, at + dir * (10.0 + 22.0 * k), AMBER, 3.0)
		ci.draw_line(at, at + dir * 8.0, BossView.INK_CREAM, 3.0)


## `frames` after the eject: the dome's burst, and the lines he trails while he flies.
static func burst(ci: CanvasItem, f: BossFight, m: KrumpMoves, frames: int, cell_m: float) -> void:
	var px: float = BossView.INK_PX_PER_M
	var dome: Vector2 = BossView.ink_px(m.wreck_at) + Vector2(0.0, -cell_m * px * 0.6)
	if frames < BURST_FRAMES:
		var k: float = float(frames) / float(BURST_FRAMES)
		for i: int in 9:
			var d: Vector2 = Vector2.from_angle(TAU * float(i) / 9.0 + 0.2)
			var col: Color = Color(BossView.INK_CREAM, 1.0 - k)
			ci.draw_line(dome + d * 30.0 * k, dome + d * (50.0 + 90.0 * k), col, 5.0)
	if frames < FRAMES:
		var here: Vector2 = (
			BossView.ink_px(f.body.pos + lift(f, m, frames)) + Vector2(0.0, -1.2 * px)
		)
		var was: Vector2 = BossView.ink_px(f.body.pos + lift(f, m, maxi(frames - 5, 0)))
		was += Vector2(0.0, -1.2 * px)
		for off: float in [-14.0, 0.0, 14.0]:
			var side: Vector2 = Vector2(off, 0.0)
			ci.draw_line(was + side, here + side, Color(BossView.INK_CREAM, 0.6), 3.0)


## The empty suit smokes: grey puffs rising off the open dome.
static func smoke(ci: CanvasItem, at: Vector2, cell_m: float, tick: int) -> void:
	var px: float = BossView.INK_PX_PER_M
	var dome: Vector2 = BossView.ink_px(at) + Vector2(0.0, -cell_m * px * 0.56)
	for i: int in 4:
		var k: float = fposmod(float(tick) / 70.0 + float(i) / 4.0, 1.0)
		var puff: Vector2 = dome + Vector2(sin(k * 5.0 + float(i)) * 14.0, -k * cell_m * px * 0.3)
		ci.draw_circle(puff, cell_m * px * (0.025 + 0.05 * k), Color(SMOKE, 0.5 * (1.0 - k)))


## `frames` after he ejected: where he is drawn against where he will land (m; zero once down).
static func lift(f: BossFight, m: KrumpMoves, frames: int) -> Vector2:
	if frames < 0 or frames >= FRAMES:
		return Vector2.ZERO
	var k: float = float(frames) / float(FRAMES)
	var back: Vector2 = (m.wreck_at - f.body.pos) * (1.0 - k)
	return back + Vector2(0.0, -UP_M * (1.0 - k * k))
