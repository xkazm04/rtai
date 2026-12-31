class_name RoundsSeen
extends RefCounted
## n45 (`--rounds-seen-n45`): one sees every round, and whose it is. A foe's round keeps its shape
## and colour and lies on an ink edge: amber on cream was gone on survival's floor, and on a dark
## street the edge is not there to be seen. Rivet's own are long and pale: his plasma bolt was the
## same amber comet as a policeman's slug and is a white-hot ball with three tongues of flame, a
## round he turned has a cream core, Gloria's grey nail pulls a streak. Off = the rounds as before.
## Render only: what hits, and how fast it flies, is the sim's.

const FLAG: String = "--rounds-seen-n45"
const PLASMA: StringName = &"plasma_rifle"
const NAIL: StringName = &"gloria"
## The page's inks and px a metre, boot's Ink to the letter (test_rounds_seen holds them to it: a
## feature may name no boot class it did not name before).
const INK: Color = Color("#17131b")
const CREAM: Color = Color("#f2e8d5")
const AMBER: Color = Color("#edab42")
const PX: float = 48.0
## Ink round a foe's round (view px; half of it on the screen at the fight's 32 px/m).
const EDGE_PX: float = 4.0
## The plasma ball's radius, how far it swells, and the ink round it (view px).
const BALL_PX: float = 11.0
const SWELL: float = 0.14
const BALL_EDGE_PX: float = 6.0
## Its wake (m): as long as the way it has come, between these two.
const WAKE_M: float = 2.4
const WAKE_LEAST_M: float = 0.3
## A turned round is drawn this many times as long as before.
const TURNED_K: float = 1.8
## The nail's streak runs out to a point from here to there behind the nail's own point (m); it
## begins under the drawn nail. Half its width at the nail (view px).
const STREAK_M: Vector2 = Vector2(0.3, 1.5)
const STREAK_PX: float = 3.5


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## The ink under a foe's round `p`, on the round-colour canvas `rid`.
static func edge(rid: RID, p: ShotDraw.Plan) -> void:
	var tail: Vector2 = p.tail * PX
	var head: Vector2 = p.head * PX
	var out: Vector2 = (head - tail).normalized() * EDGE_PX
	var wide: float = p.widths.x + EDGE_PX * 2.0
	RenderingServer.canvas_item_add_line(rid, tail - out, head + out, INK, wide)
	if p.dot:
		RenderingServer.canvas_item_add_circle(rid, head, p.dot_r + EDGE_PX, INK)


## A round of Rivet's with no gun of the table behind it, most often a foe's that he has turned: it
## was a short black dash, gone on a dark street. Cream in ink, running out to a
## point as the nail's streak does.
static func turned(ci: CanvasItem, tail: Vector2, head: Vector2) -> void:
	var tip: Vector2 = (head + (tail - head) * TURNED_K) * PX
	var out: Vector2 = (tail - head).normalized() * EDGE_PX
	ci.draw_colored_polygon(drop(head * PX, tip + out, STREAK_PX + EDGE_PX), INK)
	ci.draw_colored_polygon(drop(head * PX, tip, STREAK_PX), CREAM)


## Rivet's plasma bolt with its head at `at` (m), `went` metres out of the gun: the ink of the whole
## shape first, then its light, so the tongues join without a seam.
static func plasma(ci: CanvasItem, at: Vector2, dir: Vector2, went: float) -> void:
	var r: float = BALL_PX * (1.0 + SWELL * sin(went * 5.0))
	var back: Vector2 = -dir * clampf(went, WAKE_LEAST_M, WAKE_M) * PX
	var beat: float = sin(went * 4.0)
	_flame(ci, at * PX, back, beat, Vector2(r, BALL_EDGE_PX), INK)
	_flame(ci, at * PX, back, beat, Vector2(r, 0.0), CREAM)
	var heart: Vector2 = at * PX - dir * r * 1.6
	ci.draw_colored_polygon(drop(heart, heart + back * 0.62, r * 0.34), AMBER)


## One of Rivet's bullets with its head at `at` (m), `went` metres clear of the gun. True: it is
## drawn; false: its cell is still to be drawn, over what is laid here.
static func bullet(ci: CanvasItem, s: Shot, at: Vector2, dir: Vector2, went: float) -> bool:
	if not on():
		return false
	if s.spec.id == PLASMA:
		plasma(ci, at, dir, went)
		return true
	if s.spec.id == NAIL and went > STREAK_M.x:
		var root: Vector2 = (at - dir * STREAK_M.x) * PX
		var tip: Vector2 = (at - dir * minf(STREAK_M.y, went)) * PX
		ci.draw_colored_polygon(drop(root, tip - dir * EDGE_PX, STREAK_PX + EDGE_PX), INK)
		ci.draw_colored_polygon(drop(root, tip, STREAK_PX), CREAM)
	return false


## The bolt's shape in one ink: a ball of radius `size.x` with its foremost point at `head`, a long
## tongue behind it and a short one on each side that lick with `beat`; `size.y` wider all round.
static func _flame(
	ci: CanvasItem, head: Vector2, back: Vector2, beat: float, size: Vector2, c: Color
) -> void:
	var r: float = size.x
	var side: Vector2 = back.normalized().orthogonal() * r
	var ball: Vector2 = head + back.normalized() * r
	ci.draw_colored_polygon(drop(ball, ball + back + side * 0.6 * beat, r * 0.6 + size.y * 0.8), c)
	for k: float in [-1.0, 1.0]:
		var root: Vector2 = ball + side * 0.55 * k
		var tip: Vector2 = root + back * (0.42 + 0.08 * beat * k) + side * 0.95 * k
		ci.draw_colored_polygon(drop(root, tip, r * 0.42 + size.y * 0.8), c)
	ci.draw_circle(ball, r + size.y, c)


## A ball of radius `r` at `head`, drawn out to a point at `tip`.
static func drop(head: Vector2, tip: Vector2, r: float) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var away: float = (head - tip).angle()
	for i: int in 13:
		var a: float = away - PI * 0.5 + PI * float(i) / 12.0
		@warning_ignore("return_value_discarded")
		pts.append(head + Vector2.from_angle(a) * r)
	@warning_ignore("return_value_discarded")
	pts.append(tip)
	return pts
