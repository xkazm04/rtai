class_name KrumpDraw
extends RefCounted
## Krump's own paint (KrumpBodyView's helper; render only): the medal shield, the cockpit glass,
## the megaphone's rings, the sabre, the airstrike shells' rings. Colours: parade
## olive and medal brass are his own (decisions.md 2026-12-05); every danger mark is vermilion.

const PX: float = BossView.INK_PX_PER_M
const INK: Color = BossView.INK_INK
const CREAM: Color = BossView.INK_CREAM
const DANGER: Color = BossView.INK_VERMILION
const OLIVE: Color = Color("#aeb86a")
const DOWN: Color = Color("#6f7650")
const WRECK: Color = Color("#8c8c78")
const BRASS: Color = Color("#d2a63c")
const BRASS_DARK: Color = Color("#8a6a22")
const RIBBON: Color = Color("#b5482e")
const GLASS: Color = Color(0.85, 0.93, 0.95, 0.38)
## The shield's disc and the height it is carried at (shares of the suit's cell), and how far in
## front of his skin it stands (m).
const SHIELD_R_K: float = 0.115
const SHIELD_UP_K: float = 0.3
const SHIELD_OUT_M: float = 0.55
const RAYS: int = 12
## Frames the suit's arm takes across a cone blow.
const SWING_FRAMES: int = 6


## Metres to the view's px (through BossView, so Krump's paint never names Ink).
static func px(m: Vector2) -> Vector2:
	return BossView.ink_px(m)


func shield(ci: CanvasItem, b: Fighter, cell_m: float, up: bool, flash: bool) -> void:
	# on his shield arm, clear of the legs (n37: the disc hid his feet); dropped, at his side
	var side: Vector2 = b.facing.orthogonal() * b.radius_m * (0.5 if up else 0.9)
	var out: float = b.radius_m + SHIELD_OUT_M if up else b.radius_m * 0.2
	var at: Vector2 = px(b.pos + b.facing * out + side) + Vector2(0.0, -SHIELD_UP_K * cell_m * PX)
	var r: float = SHIELD_R_K * cell_m * PX * (1.0 if up else 0.7)
	var squash: float = lerpf(0.45, 1.0, absf(b.facing.y))  # edge-on when he faces sideways
	ci.draw_set_transform(at, 0.0, Vector2(squash, 1.0))
	for k: int in [-1, 1]:  # the ribbon tails
		var tail: PackedVector2Array = PackedVector2Array(
			[
				Vector2(k * r * 0.15, r * 0.5),
				Vector2(k * r * 0.6, r * 1.7),
				Vector2(k * r * 0.05, r * 1.4)
			]
		)
		ci.draw_colored_polygon(tail, RIBBON if up else RIBBON.darkened(0.4))
	var rays: Array[Vector2] = []
	for i: int in RAYS * 2:
		var len: float = r * (1.0 if i % 2 == 0 else 0.78)
		rays.append(Vector2.from_angle(TAU * float(i) / float(RAYS * 2)) * len)
	ci.draw_colored_polygon(PackedVector2Array(rays), INK)
	var face: Color = CREAM if flash else (BRASS if up else BRASS_DARK)
	ci.draw_circle(Vector2.ZERO, r * 0.74, face)
	ci.draw_arc(Vector2.ZERO, r * 0.45, 0.0, TAU, 24, INK, 3.0)
	ci.draw_circle(Vector2.ZERO, r * 0.2, BRASS_DARK)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A round turned back: a brass burst where it met the medal.
func spark(ci: CanvasItem, at: Vector2, cell_m: float) -> void:
	var c: Vector2 = px(at) + Vector2(0.0, -SHIELD_UP_K * cell_m * PX)
	for i: int in 6:
		var d: Vector2 = Vector2.from_angle(TAU * float(i) / 6.0 + 0.3)
		ci.draw_line(c + d * 10.0, c + d * 34.0, CREAM, 4.0)


## The glass dome on the suit's shoulders, the general's cap inside (gone from the wreck).
func cockpit(ci: CanvasItem, at: Vector2, cell_m: float, empty: bool) -> void:
	var top: Vector2 = px(at) + Vector2(0.0, -cell_m * PX * 0.6)
	var r: float = cell_m * PX * 0.105
	if not empty:
		ci.draw_circle(top + Vector2(0.0, r * 0.25), r * 0.55, OLIVE.darkened(0.35))
		ci.draw_rect(Rect2(top + Vector2(-r * 0.75, r * 0.05), Vector2(r * 1.5, r * 0.22)), INK)
		ci.draw_circle(top, r, GLASS)
	ci.draw_arc(top, r, PI, TAU if not empty else PI * 1.4, 20, INK, 3.0)


## A breath (KrumpTempo): the suit vents, cream steam rising off its shoulders: his guard is
## down in his head, it is Rivet's turn. A gloat: he crows, cream arcs pulsing off the dome.
func breath(ci: CanvasItem, at: Vector2, cell_m: float, tick: int, gloat: bool) -> void:
	var top: Vector2 = px(at) + Vector2(0.0, -cell_m * PX * 0.6)
	var r: float = cell_m * PX * 0.105
	if gloat:
		for i: int in 3:
			var k: float = fposmod(float(tick) / 18.0 + float(i) / 3.0, 1.0)
			var col: Color = Color(CREAM, 0.9 * (1.0 - k))
			ci.draw_arc(top, r * (1.3 + 1.6 * k), PI * 1.15, PI * 1.85, 12, col, 4.0)
		return
	for side: int in [-1, 1]:
		for i: int in 3:
			var k: float = fposmod(float(tick) / 30.0 + float(i) / 3.0, 1.0)
			var puff: Vector2 = top + Vector2(float(side) * r * 2.2, r * 0.6 - r * 3.0 * k)
			ci.draw_circle(puff, r * (0.25 + 0.45 * k), Color(CREAM, 0.55 * (1.0 - k)))


## The suit's arm through a cone blow (fists, backhand): the sheet has no arm to throw, so the
## blow is a thick olive sweep with a cream edge crossing the cone in its first frames, at chest
## height: the strike the tell promised, seen.
func swing(ci: CanvasItem, f: BossFight, cell_m: float) -> void:
	var a: BossAttack = f.attack
	if (f.moves as KrumpMoves).fence.beat.left > 0:  # a held punch: the cocked fist glints
		glint(ci, px(f.body.pos + f.aim * 1.6) + Vector2(0.0, -cell_m * PX * 0.35), f.now())
	if a == null or f.state != BossFight.State.ACTIVE or a.shape != BossAttack.Shape.CONE:
		return
	if a.id == &"megaphone" or f.t > SWING_FRAMES:
		return
	var k: float = float(f.t) / float(SWING_FRAMES)
	var half: float = deg_to_rad(a.arc_deg) * 0.5
	var from: float = f.aim.angle() - half
	var to: float = lerpf(from, f.aim.angle() + half, k)
	var c: Vector2 = px(f.origin) + Vector2(0.0, -cell_m * PX * 0.3)
	var r: float = a.range_m * PX * 0.8
	ci.draw_set_transform(c, 0.0, Vector2(1.0, 0.7))
	ci.draw_arc(Vector2.ZERO, r, from, to, 14, Color(OLIVE.darkened(0.45), 0.9), 26.0)
	ci.draw_arc(Vector2.ZERO, r + 13.0, lerpf(from, to, 0.5), to, 10, CREAM, 5.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A held beat's glint at `at` (px): a cream star that twinkles until the blow falls.
static func glint(ci: CanvasItem, at: Vector2, now: int) -> void:
	var r: float = 12.0 + 2.0 * float(now % 5)
	ci.draw_line(at - Vector2(r, 0.0), at + Vector2(r, 0.0), CREAM, 3.0)
	ci.draw_line(at - Vector2(0.0, r * 1.5), at + Vector2(0.0, r * 1.5), CREAM, 3.0)


## The megaphone's tell: rings marching down the cone while he draws breath, brighter as it ends.
func megaphone(ci: CanvasItem, f: BossFight) -> void:
	if f.attack == null or f.attack.id != &"megaphone":
		return
	if f.state != BossFight.State.WINDUP and f.state != BossFight.State.ACTIVE:
		return
	var a: BossAttack = f.attack
	var k: float = (
		1.0 if f.state == BossFight.State.ACTIVE else 1.0 - float(f.tell_left()) / float(a.windup)
	)
	var half: float = deg_to_rad(a.arc_deg) * 0.5
	var mid: float = f.aim.angle()
	for i: int in 5:
		var r: float = a.range_m * PX * (float(i) + k) / 5.0
		var col: Color = Color(DANGER, 0.25 + 0.6 * k)
		ci.draw_arc(px(f.origin), r, mid - half, mid + half, 16, col, 3.0 + 3.0 * k)


## Round the general's drawn sabre: the cream sweep of a cut, the sparks of a parry, the
## pistol's lane flash (the blade itself is in his sheets now).
func sabre(ci: CanvasItem, f: BossFight, fence: KrumpFence) -> void:
	var b: Fighter = f.body
	var hand: Vector2 = px(b.pos) + Vector2(0.0, -1.5 * PX)
	if fence.covered():  # the parry: sparks where Rivet's swing met his blade
		var guard: Vector2 = hand + b.facing * 0.7 * PX
		if f.now() - fence.clash_tick <= 6:
			for i: int in 7:
				var d: Vector2 = Vector2.from_angle(TAU * float(i) / 7.0 + 0.2)
				ci.draw_line(guard + d * 8.0, guard + d * 30.0, CREAM, 4.0)
		return
	if fence.beat.left > 0:  # the held beat: the cocked blade glints until he cuts
		glint(ci, hand + b.facing * PX + Vector2(0.0, -0.4 * PX), f.now())
	if f.attack == null or f.state not in [BossFight.State.WINDUP, BossFight.State.ACTIVE]:
		return
	if f.attack.id == &"sidearm":
		var len: float = 0.7 if f.state == BossFight.State.WINDUP else f.attack.range_m
		ci.draw_line(hand, hand + f.aim * len * PX, CREAM, 3.0)
	elif f.state == BossFight.State.ACTIVE and f.attack.shape == BossAttack.Shape.CONE:
		var reach: float = maxf(f.attack.range_m, 2.0) * 0.6 * PX
		var mid: float = f.aim.angle()
		ci.draw_arc(hand, reach, mid - 0.9, mid + 0.9, 12, Color(CREAM, 0.8), 5.0)


## The general down at the end: his cap on the ground.
func fallen(ci: CanvasItem, at: Vector2) -> void:
	ci.draw_circle(px(at), 0.4 * PX, OLIVE.darkened(0.4))
	ci.draw_arc(px(at), 0.4 * PX, 0.0, TAU, 16, INK, 3.0)


## Each told shell: a vermilion ring that fills as it comes in; a cream burst the frame it lands.
func strikes(ci: CanvasItem, s: KrumpStrikes) -> void:
	var r: float = s.table.strike_radius_m * PX
	for shell: KrumpStrikes.Shell in s.shells:
		if shell.wait > 0:
			continue
		var k: float = s.progress(shell)
		ci.draw_circle(px(shell.at), r * k, Color(DANGER, 0.22))
		ci.draw_arc(px(shell.at), r, 0.0, TAU, 32, Color(DANGER, 0.4 + 0.6 * k), 5.0)
	for at: Vector2 in s.burst:
		ci.draw_circle(px(at), r, Color(CREAM, 0.7))


## The backhand's second beat: the wider cone outlined from the tell's first frame (one blow, two
## beats), filled for a few frames when the arm whips back through it.
func echo(ci: CanvasItem, f: BossFight, e: KrumpEcho) -> void:
	if not e.live(f):
		return
	var pts: PackedVector2Array = BossTellView.outline(e.zone(f.attack), f.origin, f.aim)
	if f.now() - e.last_tick <= 5:
		ci.draw_colored_polygon(pts, Color(DANGER, 0.45))
	ci.draw_polyline(pts + PackedVector2Array([pts[0]]), Color(DANGER, 0.8), 2.0, true)
